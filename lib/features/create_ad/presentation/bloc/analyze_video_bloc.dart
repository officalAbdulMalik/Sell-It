import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'analyze_video_event.dart';
import 'analyze_video_state.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class AnalyzeVideoBloc extends Bloc<AnalyzeVideoEvent, AnalyzeVideoState> {
  http.Client? _eventsClient;
  StreamSubscription<String>? _eventsSubscription;
  final Map<String, dynamic> _statusMatrix = {};
  int _currentPercent = 0;
  String _currentStepLabel = AppLocale.tr.startingAnalysis;

  AnalyzeVideoBloc() : super(AnalyzeVideoInitial()) {
    on<AnalyzeVideoRequested>(_onAnalyzeVideoRequested);
    on<AnalyzeVideoProgressUpdated>(_onAnalyzeVideoProgressUpdated);
    on<PublishListingRequested>(_onPublishListingRequested);
    on<AnalyzeVideoCompletedEvent>(_onAnalyzeVideoCompletedEvent);
    on<AnalyzeVideoFailedEvent>(_onAnalyzeVideoFailedEvent);
  }

  // ── Event handlers ──────────────────────────────────────────────────────────

  Future<void> _onAnalyzeVideoRequested(
    AnalyzeVideoRequested event,
    Emitter<AnalyzeVideoState> emit,
  ) async {
    emit(AnalyzeVideoLoading());

    // The video, frames, thumbnail and audio are already uploaded by the
    // time this fires (create_listing_screen ran the pipeline and pushed
    // them to storage via the pre-signed URLs).
    final String localVideoPath = event.localVideoPath;
    final List<String> allImagePaths = List<String>.from(event.imagePaths);
    final token = TokenManager.instance.getToken() ?? '';

    try {
      // ── Kick off generation on the server ──
      final body = {
        'adId': event.adId,
        'frameKeys': event.frameKeys,
        'thumbnailKey': event.thumbnailKey,
        'audioKey': event.audioKey,
        'videoKey': event.videoKey,
        if (event.location != null) 'location': event.location,
        if (event.deviceHints != null) 'deviceHints': event.deviceHints,
      };

      print(
        '=== LISTING_GENERATE === Sending request to ${ApiUrl.listingGenerate}',
      );
      print('=== LISTING_GENERATE === Body: ${jsonEncode(body)}');

      final response = await http.post(
        Uri.parse(ApiUrl.listingGenerate),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      print('=== LISTING_GENERATE_RESPONSE === Status: ${response.statusCode}');
      print('=== LISTING_GENERATE_RESPONSE === Body: ${response.body}');

      // 202 with {status: "processing", ...} is the expected happy path —
      // generation is asynchronous, so only a non-2xx here is a real failure.
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final jsonMap = jsonDecode(response.body);
        final errorMsg = jsonMap['message'] ?? 'Failed to generate the listing';
        print('=== LISTING_GENERATE_FAILED === Error: $errorMsg');
        if (!isClosed) {
          add(AnalyzeVideoFailedEvent(message: errorMsg));
        }
        return;
      }

      // ── Live progress ──
      // Not a socket: a plain GET whose response body is held open by the
      // server and streamed as server-sent events (one status/progress/
      // complete line at a time) until the job finishes.
      unawaited(
        _listenToListingEvents(
          adId: event.adId,
          token: token,
          imagePaths: allImagePaths,
          localVideoPath: localVideoPath,
        ),
      );

      // ── Video, in parallel, entirely in the background ──
      // The video was deliberately left out of the initial bulk sign/upload
      // (create_listing_screen) so the AI analysis above isn't blocked on a
      // big streamed upload. It's signed and pushed to storage here instead,
      // with nothing surfaced in the UI — the publish step is what actually
      // waits on it, via videoStatus on GET /listing/:adId.
      unawaited(
        _uploadVideoInBackground(
          adId: event.adId,
          localVideoPath: localVideoPath,
        ),
      );
    } catch (e) {
      print('=== LISTING_GENERATE_EXCEPTION === $e');
      if (!isClosed) {
        add(AnalyzeVideoFailedEvent(message: e.toString()));
      }
    }
  }

  /// Signs, uploads and kicks off server-side processing for the video —
  /// silently. Failures here are only logged; they don't touch bloc state,
  /// since this isn't shown anywhere. The publish flow is what actually
  /// blocks on the outcome, by polling `videoStatus`.
  Future<void> _uploadVideoInBackground({
    required String adId,
    required String localVideoPath,
  }) async {
    try {
      final token = TokenManager.instance.getToken() ?? '';
      final signUrl = ApiUrl.uploadSignFor(adId);
      print('=== VIDEO_BACKGROUND_UPLOAD === Sign URL: $signUrl');

      final signResponse = await http.post(
        Uri.parse(signUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'type': 'video'}),
      );

      print(
        '=== VIDEO_BACKGROUND_UPLOAD === Sign status: ${signResponse.statusCode}',
      );
      print('=== VIDEO_BACKGROUND_UPLOAD === Sign body: ${signResponse.body}');

      if (signResponse.statusCode < 200 || signResponse.statusCode >= 300) {
        print('=== VIDEO_BACKGROUND_UPLOAD === Aborting: sign call failed');
        return;
      }

      final decoded = jsonDecode(signResponse.body);
      final signJson = decoded is Map && decoded['data'] is Map
          ? Map<String, dynamic>.from(decoded['data'] as Map)
          : Map<String, dynamic>.from(decoded as Map);

      final uploadUrl = (signJson['url'] ?? signJson['uploadUrl'])?.toString();
      final videoKey = (signJson['key'] ?? signJson['videoKey'])?.toString();

      if (uploadUrl == null ||
          uploadUrl.isEmpty ||
          videoKey == null ||
          videoKey.isEmpty) {
        print(
          '=== VIDEO_BACKGROUND_UPLOAD === Aborting: sign response missing url/key',
        );
        return;
      }

      await _putFileStreamed(uploadUrl, localVideoPath, 'video/mp4');
      print('=== VIDEO_BACKGROUND_UPLOAD === Video uploaded (key: $videoKey)');

      final processUrl = ApiUrl.videoProcess(adId);
      print('=== VIDEO_BACKGROUND_UPLOAD === Process URL: $processUrl');

      final processResponse = await http.post(
        Uri.parse(processUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'videoKey': videoKey}),
      );

      print(
        '=== VIDEO_BACKGROUND_UPLOAD === Process status: ${processResponse.statusCode}',
      );
      print(
        '=== VIDEO_BACKGROUND_UPLOAD === Process body: ${processResponse.body}',
      );
    } catch (e) {
      print('=== VIDEO_BACKGROUND_UPLOAD_EXCEPTION === $e');
    }
  }

  /// Streams [localPath] to a presigned PUT [url] — the video is the one
  /// file large enough that loading it fully into memory first would matter.
  Future<void> _putFileStreamed(
    String url,
    String localPath,
    String contentType,
  ) async {
    final file = File(localPath);
    final length = await file.length();

    final request = http.StreamedRequest('PUT', Uri.parse(url));
    request.headers['Content-Type'] = contentType;
    request.contentLength = length;

    unawaited(
      file
          .openRead()
          .forEach(request.sink.add)
          .then((_) => request.sink.close())
          .catchError((Object error) {
            request.sink.addError(error);
          }),
    );

    final streamedResponse = await request.send();
    final body = await streamedResponse.stream.bytesToString();
    if (streamedResponse.statusCode < 200 ||
        streamedResponse.statusCode >= 300) {
      throw Exception(
        'Video upload failed (${streamedResponse.statusCode}): $body',
      );
    }
  }

  Future<void> _listenToListingEvents({
    required String adId,
    required String token,
    required List<String> imagePaths,
    required String localVideoPath,
  }) async {
    try {
      final url = ApiUrl.listingEvents(adId);
      print('=== LISTING_EVENTS === Connecting to $url');

      final client = http.Client();
      _eventsClient = client;

      final request = http.Request('GET', Uri.parse(url));
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'text/event-stream';

      final streamedResponse = await client.send(request);

      if (streamedResponse.statusCode < 200 ||
          streamedResponse.statusCode >= 300) {
        print(
          '=== LISTING_EVENTS_ERROR === Status: ${streamedResponse.statusCode}',
        );
        if (!isClosed) {
          add(
            AnalyzeVideoFailedEvent(message: AppLocale.tr.progressStreamFailed),
          );
        }
        return;
      }

      print('=== LISTING_EVENTS === Connected');

      String? currentEvent;
      final dataBuffer = StringBuffer();

      _eventsSubscription = streamedResponse.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen(
            (line) {
              // SSE frames are separated by a blank line; everything before
              // that accumulates into one event's `event:`/`data:` fields.
              if (line.isEmpty) {
                if (dataBuffer.isNotEmpty) {
                  _handleListingEvent(
                    currentEvent ?? 'message',
                    dataBuffer.toString(),
                    imagePaths: imagePaths,
                    localVideoPath: localVideoPath,
                  );
                }
                currentEvent = null;
                dataBuffer.clear();
                return;
              }
              if (line.startsWith('event:')) {
                currentEvent = line.substring(6).trim();
              } else if (line.startsWith('data:')) {
                if (dataBuffer.isNotEmpty) dataBuffer.writeln();
                dataBuffer.write(line.substring(5).trim());
              }
            },
            onError: (Object error) {
              print('=== LISTING_EVENTS_STREAM_ERROR === $error');
              if (!isClosed) {
                add(AnalyzeVideoFailedEvent(message: error.toString()));
              }
            },
            onDone: () {
              print('=== LISTING_EVENTS === Stream closed');
            },
            cancelOnError: true,
          );
    } catch (e) {
      print('=== LISTING_EVENTS_EXCEPTION === $e');
      if (!isClosed) {
        add(AnalyzeVideoFailedEvent(message: e.toString()));
      }
    }
  }

  /// Parses one `event: <type>` / `data: <json>` block from the stream.
  ///
  /// `processingSteps` in `status`/`progress` payloads is keyed exactly like
  /// [AiExtractionCard]'s status matrix (title/category/condition/price/
  /// description/details/photos → pending|working|done), so it is used
  /// as-is; overall percent is derived from how many of those are done.
  void _handleListingEvent(
    String eventType,
    String rawData, {
    required List<String> imagePaths,
    required String localVideoPath,
  }) {
    print('=== LISTING_EVENT[$eventType] === $rawData');
    if (rawData.isEmpty) return;

    try {
      final Map<String, dynamic> payload = Map<String, dynamic>.from(
        jsonDecode(rawData) as Map,
      );

      switch (eventType) {
        case 'status':
        case 'progress':
          final steps = payload['processingSteps'] is Map
              ? Map<String, dynamic>.from(payload['processingSteps'] as Map)
              : null;
          if (steps != null && steps.isNotEmpty) {
            _statusMatrix
              ..clear()
              ..addAll(steps);
          }

          final total = _statusMatrix.isEmpty ? 1 : _statusMatrix.length;
          final done = _statusMatrix.values
              .where((v) => v.toString().toLowerCase() == 'done')
              .length;
          _currentPercent = ((done / total) * 100).round();
          _currentStepLabel = payload['status']?.toString() == 'ready'
              ? AppLocale.tr.finishingUp
              : AppLocale.tr.analyzing;

          if (!isClosed) {
            add(
              AnalyzeVideoProgressUpdated(
                percent: _currentPercent,
                currentStep: _currentStepLabel,
                statusMatrix: Map.from(_statusMatrix),
              ),
            );
          }
          break;

        case 'complete':
          // The listing document itself arrives under `data`.
          final listingJson = payload['data'] is Map
              ? Map<String, dynamic>.from(payload['data'] as Map)
              : payload;
          final model = BuybackAnalyzeResponseModel.fromListingJson(
            listingJson,
            localImagePaths: imagePaths,
          );
          if (!isClosed) {
            add(
              AnalyzeVideoCompletedEvent(
                data: model,
                videoPath: localVideoPath,
              ),
            );
          }
          break;

        case 'error':
          final errorMsg =
              payload['message']?.toString() ?? 'Listing generation failed.';
          if (!isClosed) {
            add(AnalyzeVideoFailedEvent(message: errorMsg));
          }
          break;
      }
    } catch (e) {
      print('=== LISTING_EVENT_PARSE_ERROR === $e');
    }
  }

  void _onAnalyzeVideoProgressUpdated(
    AnalyzeVideoProgressUpdated event,
    Emitter<AnalyzeVideoState> emit,
  ) {
    if (state is! AnalyzeVideoSuccess && state is! AnalyzeVideoFailure) {
      emit(
        AnalyzeVideoProgressState(
          percent: event.percent,
          currentStep: event.currentStep,
          statusMatrix: event.statusMatrix,
        ),
      );
    }
  }

  Future<void> _onAnalyzeVideoCompletedEvent(
    AnalyzeVideoCompletedEvent event,
    Emitter<AnalyzeVideoState> emit,
  ) async {
    _stopListeningToEvents();
    if (state is! AnalyzeVideoSuccess) {
      // Delay navigation so the user can see the 100% completion and green checkmarks!
      await Future.delayed(const Duration(milliseconds: 1500));
      if (!isClosed) {
        emit(AnalyzeVideoSuccess(data: event.data, videoPath: event.videoPath));
      }
    }
  }

  void _onAnalyzeVideoFailedEvent(
    AnalyzeVideoFailedEvent event,
    Emitter<AnalyzeVideoState> emit,
  ) {
    _stopListeningToEvents();
    if (state is! AnalyzeVideoFailure && state is! AnalyzeVideoSuccess) {
      emit(AnalyzeVideoFailure(message: event.message));
    }
  }

  void _stopListeningToEvents() {
    print('=== LISTING_EVENTS === Closing stream intentionally...');
    _eventsSubscription?.cancel();
    _eventsSubscription = null;
    _eventsClient?.close();
    _eventsClient = null;
  }

  @override
  Future<void> close() async {
    _stopListeningToEvents();
    return super.close();
  }

  Future<void> _onPublishListingRequested(
    PublishListingRequested event,
    Emitter<AnalyzeVideoState> emit,
  ) async {
    final adId = event.data.assessmentId;
    print('=== PUBLISH_LISTING_REQUESTED === adId: $adId');
    emit(PublishListingLoading());
    try {
      final token = TokenManager.instance.getToken() ?? '';
      final headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

      // ── 1. Save whatever the user edited on review/preview — only the
      // fields the update schema actually accepts, in its nested shape.
      // Locale variants the app has no UI to edit (title.ur, description.ur/
      // ru) are passed through unchanged so they aren't wiped out.
      final updateUrl = ApiUrl.getListing(adId);
      final updateBody = <String, dynamic>{
        'title': {
          'en': event.data.title,
          if (event.data.titleUr.isNotEmpty) 'ur': event.data.titleUr,
        },
        'description': {
          'en': event.data.description,
          if (event.data.descriptionUr.isNotEmpty)
            'ur': event.data.descriptionUr,
          if (event.data.descriptionRu.isNotEmpty)
            'ru': event.data.descriptionRu,
        },
        'condition': event.data.condition,
        'price': {
          'amount': event.data.suggestedPrice,
          if (event.data.priceSource.isNotEmpty)
            'source': event.data.priceSource,
        },
        'category': {
          'id': event.data.categoryId.isNotEmpty
              ? event.data.categoryId
              : event.data.category,
        },
        if (event.city != null) 'city': event.city,
        if (event.address != null) 'address': event.address,
        if (event.thumbnailKey.isNotEmpty) 'thumbnailKey': event.thumbnailKey,
      };

      log('=== UPDATE_LISTING === URL: $updateUrl');
      log('=== UPDATE_LISTING === Body: ${jsonEncode(updateBody)}');

      final updateResponse = await http.patch(
        Uri.parse(updateUrl),
        headers: headers,
        body: jsonEncode(updateBody),
      );

      print(
        '=== UPDATE_LISTING_RESPONSE === Status: ${updateResponse.statusCode}',
      );
      print('=== UPDATE_LISTING_RESPONSE === Body: ${updateResponse.body}');

      if (updateResponse.statusCode < 200 || updateResponse.statusCode >= 300) {
        String errorMsg = AppLocale.tr.failedToSaveChanges;
        try {
          final jsonMap = jsonDecode(updateResponse.body);
          errorMsg = jsonMap['message']?.toString() ?? errorMsg;
        } catch (_) {}
        emit(PublishListingFailure(message: errorMsg));
        return;
      }

      // ── 2. Wait for the background video upload+process to finish ──
      // Publish is blocked until videoStatus comes back "ready" (or fails
      // fast on "failed") via GET /listing/:adId.
      final videoWait = await _waitForVideoReady(adId, headers: headers);
      if (videoWait != _VideoWaitResult.ready) {
        emit(
          PublishListingFailure(
            message: videoWait == _VideoWaitResult.failed
                ? AppLocale.tr.videoProcessingFailed
                : AppLocale.tr.videoStillProcessing,
          ),
        );
        return;
      }

      // ── 3. Publish ── (the thumbnail key already went out with the update
      // above, so this call needs nothing but the adId in the URL)
      final publishUrl = ApiUrl.publishListing(adId);
      final publishBody = <String, dynamic>{};

      print('=== PUBLISH_LISTING === URL: $publishUrl');
      print('=== PUBLISH_LISTING === Body: ${jsonEncode(publishBody)}');

      final publishResponse = await http.post(
        Uri.parse(publishUrl),
        headers: headers,
        body: jsonEncode(publishBody),
      );

      print(
        '=== PUBLISH_LISTING_RESPONSE === Status: ${publishResponse.statusCode}',
      );
      print('=== PUBLISH_LISTING_RESPONSE === Body: ${publishResponse.body}');

      if (publishResponse.statusCode >= 200 &&
          publishResponse.statusCode < 300) {
        String message = AppLocale.tr.adPublishedSuccess;
        try {
          final jsonMap = jsonDecode(publishResponse.body);
          message = jsonMap['message']?.toString() ?? message;
        } catch (_) {}
        emit(PublishListingSuccess(message: message));
      } else {
        String errorMsg = AppLocale.tr.failedToPublishListing;
        try {
          final jsonMap = jsonDecode(publishResponse.body);
          errorMsg = jsonMap['message']?.toString() ?? errorMsg;
        } catch (_) {}
        emit(PublishListingFailure(message: errorMsg));
      }
    } catch (e) {
      emit(PublishListingFailure(message: e.toString()));
    }
  }

  /// Polls `GET /listing/:adId` for `videoStatus` until it's `"ready"` (or
  /// gives up after [_videoReadyMaxAttempts] tries). `"failed"` is a
  /// terminal state — it stops immediately rather than burning through the
  /// rest of the retries waiting for a status that will never arrive.
  static const int _videoReadyMaxAttempts = 30;
  static const Duration _videoReadyPollInterval = Duration(seconds: 3);

  Future<_VideoWaitResult> _waitForVideoReady(
    String adId, {
    required Map<String, String> headers,
  }) async {
    final url = ApiUrl.getListing(adId);

    for (var attempt = 1; attempt <= _videoReadyMaxAttempts; attempt++) {
      try {
        final response = await http.get(Uri.parse(url), headers: headers);

        print(
          '=== GET_LISTING_RESPONSE === Attempt $attempt/$_videoReadyMaxAttempts, '
          'Status: ${response.statusCode}',
        );
        log('=== GET_LISTING_RESPONSE === Body: ${response.body}');

        if (response.statusCode >= 200 && response.statusCode < 300) {
          final decoded = jsonDecode(response.body);
          final listingJson = decoded is Map && decoded['data'] is Map
              ? Map<String, dynamic>.from(decoded['data'] as Map)
              : Map<String, dynamic>.from(decoded as Map);
          final videoStatus = listingJson['videoStatus']?.toString();

          print(
            '=== VIDEO_STATUS_CHECK === Attempt $attempt/$_videoReadyMaxAttempts: '
            '$videoStatus',
          );

          if (videoStatus == 'ready') return _VideoWaitResult.ready;
          if (videoStatus == 'failed') {
            print('=== VIDEO_STATUS_CHECK === videoStatus=failed, giving up');
            return _VideoWaitResult.failed;
          }
        } else {
          print(
            '=== VIDEO_STATUS_CHECK === Attempt $attempt/$_videoReadyMaxAttempts: '
            'HTTP ${response.statusCode}',
          );
        }
      } catch (e) {
        print('=== VIDEO_STATUS_CHECK_EXCEPTION === $e');
      }

      if (attempt < _videoReadyMaxAttempts) {
        await Future.delayed(_videoReadyPollInterval);
      }
    }

    print('=== VIDEO_STATUS_CHECK === Gave up waiting for videoStatus=ready');
    return _VideoWaitResult.timedOut;
  }
}

enum _VideoWaitResult { ready, failed, timedOut }
