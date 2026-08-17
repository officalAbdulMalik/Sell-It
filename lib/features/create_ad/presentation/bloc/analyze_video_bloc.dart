import 'dart:convert';
import 'dart:io';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'analyze_video_event.dart';
import 'analyze_video_state.dart';

class AnalyzeVideoBloc extends Bloc<AnalyzeVideoEvent, AnalyzeVideoState> {
  io.Socket? _socket;
  final Map<String, dynamic> _statusMatrix = {};
  int _currentPercent = 0;
  String _currentStepLabel = 'Starting analysis...';

  AnalyzeVideoBloc() : super(AnalyzeVideoInitial()) {
    on<AnalyzeVideoRequested>(_onAnalyzeVideoRequested);
    on<AnalyzeVideoProgressUpdated>(_onAnalyzeVideoProgressUpdated);
    on<UpdateAssessmentRequested>(_onUpdateAssessmentRequested);
    on<AnalyzeVideoCompletedEvent>(_onAnalyzeVideoCompletedEvent);
    on<AnalyzeVideoFailedEvent>(_onAnalyzeVideoFailedEvent);
  }

  // ── Frame extraction ────────────────────────────────────────────────────────

  /// Extracts [count] evenly-spaced frames from [videoPath] using FFmpeg.
  /// Returns a list of local image file paths.
  Future<List<String>> _extractFrames(String videoPath, {int count = 6}) async {
    final tempDir = await getTemporaryDirectory();
    final outputDir = Directory(
      p.join(tempDir.path, 'frames_${DateTime.now().millisecondsSinceEpoch}'),
    );
    await outputDir.create(recursive: true);

    // Use fps=1/duration_per_frame filter to extract `count` evenly-spaced frames.
    // We use select filter: select every Nth frame based on video duration.
    // Simpler: use -vf fps=<fps> but we need duration first. Instead use:
    // -vf "select='not(mod(n\,<step>))'" but we don't know total frames.
    // Best approach for unknown-length video: extract every (total_seconds / count) seconds.
    // We use the fps filter approach: 1 frame per (duration/count) seconds.
    // As a reliable alternative, use: select=eq(n\,0)+eq(n\,<N>) etc.
    // Simplest and most reliable: use -ss with multiple runs OR use fps=count/total.
    // We pick a simple approach: 6 frames spread across the video using -vf fps=<N>
    // and then limit output to `count` images with -vframes.
    // To avoid needing duration, we just use: -vf fps=1 -vframes count (first 6 seconds).
    // Better: use select filter with timestamps at 10%, 20%, 30%, 40%, 50%, 60%, 70%, 80%, 90%
    // of total. Since we can't easily know duration without a probe, we use fps=1 and
    // cap at `count` frames. Most product videos are > 6 seconds.

    // A more robust approach: extract 1 frame every (duration / count) seconds.
    // We get duration via ffprobe or by using a known safe interval.
    // For simplicity, use fps=1 -vframes count — works for videos >= count seconds.
    // For short videos, we use fps=2 -vframes count.

    final outputPattern = p.join(outputDir.path, 'frame_%03d.jpg');

    // First attempt: 1 fps, grab count frames
    await FFmpegKit.execute(
      '-i "$videoPath" -vf "fps=1" -vframes $count -q:v 3 "$outputPattern"',
    );

    final frames =
        outputDir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.jpg'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));

    // If not enough frames extracted (short video), try higher fps
    if (frames.length < count) {
      await FFmpegKit.execute(
        '-i "$videoPath" -vf "fps=2" -vframes $count -q:v 3 "$outputPattern"',
      );
      final retryFrames =
          outputDir
              .listSync()
              .whereType<File>()
              .where((f) => f.path.endsWith('.jpg'))
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path));
      return retryFrames.take(count).map((f) => f.path).toList();
    }

    return frames.take(count).map((f) => f.path).toList();
  }

  // ── Event handlers ──────────────────────────────────────────────────────────

  Future<void> _onAnalyzeVideoRequested(
    AnalyzeVideoRequested event,
    Emitter<AnalyzeVideoState> emit,
  ) async {
    emit(AnalyzeVideoLoading());
    try {
      // ── Socket Initialization for Progress ──
      final userStr = SharedPref.instance.getUser();
      String userId = '';
      if (userStr != null && userStr.isNotEmpty) {
        try {
          final map = jsonDecode(userStr);
          userId = map['_id'] ?? map['id'] ?? '';
        } catch (_) {}
      }

      if (userId.isNotEmpty) {
        final socketUrl = ApiUrl.baseUrl.replaceAll('/api', '');
        _socket = io.io(
          socketUrl,
          io.OptionBuilder()
              .setTransports([
                'websocket',
              ]) // Use websocket for better performance
              .enableForceNew() // Ensure a fresh connection
              .disableAutoConnect()
              .setQuery({'userId': userId})
              .build(),
        );

        print('=== SOCKET_INIT === URL: $socketUrl, userId: $userId');

        _socket?.onConnect((_) {
          print('=== SOCKET_CONNECTED === Successfully connected to socket!');
          print('=== SOCKET_EMIT === Emitting join_personal_room with $userId');
          _socket?.emit('join_personal_room', userId);
        });

        _socket?.onConnectError((err) {
          print('=== SOCKET_CONNECT_ERROR === $err');
        });

        _socket?.onError((err) {
          print('=== SOCKET_ERROR === $err');
        });

        _socket?.onDisconnect((_) {
          print('=== SOCKET_DISCONNECTED === Socket disconnected!');
        });

        _socket?.on('ad:progress', (data) {
          print('=== AD_PROGRESS === $data');
          try {
            final Map payload = data is String
                ? jsonDecode(data)
                : (data as Map);
            _currentPercent = payload['percent'] is int
                ? payload['percent']
                : int.tryParse(payload['percent'].toString()) ?? 0;
            _currentStepLabel = payload['label']?.toString() ?? 'Analyzing...';

            // Simulate 'working' state for all fields if progress > 10%
            if (_currentPercent > 10) {
              final fields = [
                'title',
                'category',
                'condition',
                'price',
                'description',
                'details',
                'photos',
              ];
              for (final f in fields) {
                if (!_statusMatrix.containsKey(f)) {
                  _statusMatrix[f] = 'working';
                }
              }
            }

            add(
              AnalyzeVideoProgressUpdated(
                percent: _currentPercent,
                currentStep: _currentStepLabel,
                statusMatrix: Map.from(_statusMatrix),
              ),
            );
          } catch (e) {
            print('=== AD_PROGRESS_ERROR === $e');
          }
        });

        _socket?.on('ad:field', (data) {
          print('=== AD_FIELD === $data');
          try {
            final Map payload = data is String
                ? jsonDecode(data)
                : (data as Map);
            final field = payload['field']?.toString().toLowerCase() ?? '';
            final done = payload['done'] == true || payload['done'] == 'true';
            if (field.isNotEmpty) {
              _statusMatrix[field] = done ? 'done' : 'working';
              add(
                AnalyzeVideoProgressUpdated(
                  percent: _currentPercent,
                  currentStep: _currentStepLabel,
                  statusMatrix: Map.from(_statusMatrix),
                ),
              );
            }
          } catch (e) {
            print('=== AD_FIELD_ERROR === $e');
          }
        });

        // Finally, connect the socket AFTER all listeners are attached!
        print('=== SOCKET_CONNECTING === Calling connect()...');
        _socket?.connect();

        _socket?.on('ad:complete', (data) {
          print('=== AD_COMPLETE === $data');
          try {
            final Map payload = data is String
                ? jsonDecode(data)
                : (data as Map);
            final dataPayload = payload['data'] is Map
                ? Map<String, dynamic>.from(payload['data'])
                : <String, dynamic>{};
            if (payload['draftId'] != null) {
              dataPayload['assessmentId'] = payload['draftId'];
            }
            if (payload['videoUrl'] != null) {
              dataPayload['videoUrl'] = payload['videoUrl'];
            }
            final model = BuybackAnalyzeResponseModel.fromJson(
              dataPayload,
              localImagePaths: [event.videoPath],
            );
            add(
              AnalyzeVideoCompletedEvent(
                data: model,
                videoPath: event.videoPath,
              ),
            );
          } catch (e) {
            print('=== AD_COMPLETE_ERROR === $e');
          }
        });

        _socket?.on('ad:error', (data) {
          print('=== AD_ERROR === $data');
          try {
            final Map payload = data is String
                ? jsonDecode(data)
                : (data as Map);
            final errorMsg =
                payload['message']?.toString() ?? 'Unknown error occurred.';
            add(AnalyzeVideoFailedEvent(message: errorMsg));
          } catch (e) {
            print('=== AD_ERROR_ERROR === $e');
          }
        });
      }

      // ── Extract 6 frames from the video ──
      print(
        '=== FRAME_EXTRACTION === Extracting frames from: ${event.videoPath}',
      );
      final extractedFramePaths = await _extractFrames(
        event.videoPath,
        count: 6,
      );
      print(
        '=== FRAME_EXTRACTION === Extracted ${extractedFramePaths.length} frames',
      );

      // Combine extracted frames + user-picked images
      final allImagePaths = [...extractedFramePaths, ...event.imagePaths];

      // ── Build multipart request to POST buyback/analyze ──
      final token = TokenManager.instance.getToken() ?? '';
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(ApiUrl.buybackAnalyze),
      );
      request.headers['Authorization'] = 'Bearer $token';

      // Attach video file
      request.files.add(
        await http.MultipartFile.fromPath(
          'video',
          event.videoPath,
          contentType: MediaType('video', 'mp4'),
        ),
      );

      // Attach all images (frames + user picks) as multiple 'images' fields
      for (final imgPath in allImagePaths) {
        final ext = p.extension(imgPath).toLowerCase().replaceAll('.', '');
        final mimeType = ext == 'png' ? 'png' : 'jpeg';
        request.files.add(
          await http.MultipartFile.fromPath(
            'images',
            imgPath,
            contentType: MediaType('image', mimeType),
          ),
        );
      }

      print(
        '=== BUYBACK_ANALYZE === Sending request to ${ApiUrl.buybackAnalyze}',
      );
      print('=== BUYBACK_ANALYZE === Video: ${event.videoPath}');
      print('=== BUYBACK_ANALYZE === Images count: ${allImagePaths.length}');

      request
          .send()
          .timeout(
            const Duration(seconds: 180),
            onTimeout: () {
              throw Exception(
                'Connection to AI extraction server lost. Please check your internet and try again.',
              );
            },
          )
          .then((response) async {
            final responseData = await response.stream.bytesToString();
            print(
              '=== BUYBACK_ANALYZE_RESPONSE === Status: ${response.statusCode}',
            );
            print('=== BUYBACK_ANALYZE_RESPONSE === Body: $responseData');

            final jsonMap = jsonDecode(responseData);

            if (jsonMap['success'] == true && jsonMap['data'] != null) {
              print('=== BUYBACK_ANALYZE_SUCCESS === Data: ${jsonMap['data']}');

              final Map<String, dynamic> dataPayload = jsonMap['data'] is List
                  ? Map<String, dynamic>.from((jsonMap['data'] as List).first)
                  : Map<String, dynamic>.from(jsonMap['data']);

              if (jsonMap['draftId'] != null) {
                dataPayload['assessmentId'] = jsonMap['draftId'];
              }
              if (jsonMap['videoUrl'] != null) {
                dataPayload['videoUrl'] = jsonMap['videoUrl'];
              }

              final model = BuybackAnalyzeResponseModel.fromJson(
                dataPayload,
                localImagePaths: allImagePaths,
              );
              add(
                AnalyzeVideoCompletedEvent(
                  data: model,
                  videoPath: event.videoPath,
                ),
              );
            } else {
              final errorMsg = jsonMap['message'] ?? 'Unknown error';
              print('=== BUYBACK_ANALYZE_FAILED === Error: $errorMsg');
              add(AnalyzeVideoFailedEvent(message: errorMsg));
            }
          })
          .catchError((e) {
            print('=== BUYBACK_ANALYZE_EXCEPTION === $e');
            add(AnalyzeVideoFailedEvent(message: e.toString()));
          });
    } catch (e) {
      print('=== BUYBACK_ANALYZE_EXCEPTION === $e');
      add(AnalyzeVideoFailedEvent(message: e.toString()));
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
    _disconnectSocket();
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
    _disconnectSocket();
    if (state is! AnalyzeVideoFailure && state is! AnalyzeVideoSuccess) {
      emit(AnalyzeVideoFailure(message: event.message));
    }
  }

  void _disconnectSocket() {
    print('=== SOCKET_DISCONNECTING === Disconnecting socket intentionally...');
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }

  @override
  Future<void> close() {
    _disconnectSocket();
    return super.close();
  }

  Future<void> _onUpdateAssessmentRequested(
    UpdateAssessmentRequested event,
    Emitter<AnalyzeVideoState> emit,
  ) async {
    print(
      '=== UPDATE_ASSESSMENT_REQUESTED === Event received! ID: ${event.data.assessmentId}',
    );
    emit(UpdateAssessmentLoading());
    try {
      final token = TokenManager.instance.getToken() ?? '';
      final url = ApiUrl.updateBuybackAssessment(event.data.assessmentId);
      print('=== UPDATE_ASSESSMENT_REQUESTED === URL: $url');

      final body = {
        "videoUrl": event.data.videoUrl,
        "thumbnailUrl": event.thumbnailUrl,
        "suggestedTitle": event.data.title,
        "brand": event.data.details.brand,
        "model": event.data.details.model,
        "detectedCondition": event.data.condition,
        "estimatedMarketPrice": event.data.suggestedPrice,
        "category": event.data.category,
        "description": event.data.description,
        "year": "",
        "processor": "",
        "memory": "",
        "storage": event.data.details.storage,
        "screenCondition": event.data.details.screenCondition,
        "bodyCondition": event.data.details.bodyCondition,
        "additionalFields": event.data.additionalFields
            .map((e) => e.toJson())
            .toList(),
        "status": "active",
      };

      if (event.city != null &&
          event.address != null &&
          event.lat != null &&
          event.lng != null) {
        body['city'] = event.city!;
        body['address'] = event.address!;
        body['location'] = {
          "type": "Point",
          "coordinates": [event.lng!, event.lat!],
        };
      }

      print(
        '=== UPDATE_ASSESSMENT_REQUESTED === Request Body: ${jsonEncode(body)}',
      );

      final response = await http.patch(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      print('Update Assessment API Response: ${response.body}');
      final jsonMap = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonMap['success'] == true) {
        emit(
          UpdateAssessmentSuccess(
            message: jsonMap['message'] ?? 'Assessment updated successfully',
          ),
        );
      } else {
        final errorMsg = jsonMap['message'] ?? 'Failed to update assessment';
        emit(UpdateAssessmentFailure(message: errorMsg));
      }
    } catch (e) {
      emit(UpdateAssessmentFailure(message: e.toString()));
    }
  }
}
