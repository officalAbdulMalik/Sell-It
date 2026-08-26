import 'dart:async';
import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'analyze_video_event.dart';
import 'analyze_video_state.dart';

class AnalyzeVideoBloc extends Bloc<AnalyzeVideoEvent, AnalyzeVideoState> {
  http.Client? _eventsClient;
  StreamSubscription<String>? _eventsSubscription;
  final Map<String, dynamic> _statusMatrix = {};
  int _currentPercent = 0;
  String _currentStepLabel = 'Starting analysis...';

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

      print(
        '=== LISTING_GENERATE_RESPONSE === Status: ${response.statusCode}',
      );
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
    } catch (e) {
      print('=== LISTING_GENERATE_EXCEPTION === $e');
      if (!isClosed) {
        add(AnalyzeVideoFailedEvent(message: e.toString()));
      }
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
            const AnalyzeVideoFailedEvent(
              message: 'Could not connect to the progress stream.',
            ),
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
              ? 'Finishing up...'
              : 'Analyzing...';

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
        if (event.thumbnailKey.isNotEmpty) 'thumbnail': event.thumbnailKey,
      };

      print('=== UPDATE_LISTING === URL: $updateUrl');
      print('=== UPDATE_LISTING === Body: ${jsonEncode(updateBody)}');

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
        String errorMsg = 'Failed to save your changes';
        try {
          final jsonMap = jsonDecode(updateResponse.body);
          errorMsg = jsonMap['message']?.toString() ?? errorMsg;
        } catch (_) {}
        emit(PublishListingFailure(message: errorMsg));
        return;
      }

      // ── 2. Publish ── (the thumbnail key already went out with the update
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

      if (publishResponse.statusCode >= 200 && publishResponse.statusCode < 300) {
        String message = 'Ad published successfully';
        try {
          final jsonMap = jsonDecode(publishResponse.body);
          message = jsonMap['message']?.toString() ?? message;
        } catch (_) {}
        emit(PublishListingSuccess(message: message));
      } else {
        String errorMsg = 'Failed to publish the listing';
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
}
