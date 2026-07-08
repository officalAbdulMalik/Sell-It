import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'analyze_video_event.dart';
import 'analyze_video_state.dart';

class AnalyzeVideoBloc extends Bloc<AnalyzeVideoEvent, AnalyzeVideoState> {
  io.Socket? _socket;

  AnalyzeVideoBloc() : super(AnalyzeVideoInitial()) {
    on<AnalyzeVideoRequested>(_onAnalyzeVideoRequested);
    on<AnalyzeVideoProgressUpdated>(_onAnalyzeVideoProgressUpdated);
    on<UpdateAssessmentRequested>(_onUpdateAssessmentRequested);
  }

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
        // Assume baseUrl root is socket url (remove /api)
        final socketUrl = ApiUrl.baseUrl.replaceAll('/api', '');
        _socket = io.io(socketUrl, <String, dynamic>{
          'transports': ['websocket'],
          'autoConnect': false,
        });

        _socket?.connect();
        _socket?.onConnect((_) {
          _socket?.emit('join_room', 'upload_session_$userId');
        });

        _socket?.on('ai_progress_update', (data) {
          print('=== AI_PROGRESS_SOCKET_UPDATE === Data Received: $data');
          if (data != null && data is Map) {
            final percent = data['percent'] is int
                ? data['percent']
                : int.tryParse(data['percent'].toString()) ?? 0;
            final currentStep =
                data['currentStep']?.toString() ?? 'Analyzing...';
            final statusMatrix = data['statusMatrix'] is Map
                ? Map<String, dynamic>.from(data['statusMatrix'])
                : <String, dynamic>{};

            add(
              AnalyzeVideoProgressUpdated(
                percent: percent,
                currentStep: currentStep,
                statusMatrix: statusMatrix,
              ),
            );
          }
        });
      }

      // ── Start HTTP Upload ──
      final token = TokenManager.instance.getToken() ?? '';
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(ApiUrl.analyzeVideo),
      );
      request.headers['Authorization'] = 'Bearer $token';
      request.files.add(
        await http.MultipartFile.fromPath(
          'video',
          event.videoPath,
          contentType: MediaType('video', 'mp4'),
        ),
      );

      final response = await request.send().timeout(
        const Duration(seconds: 120),
        onTimeout: () {
          throw Exception('Connection to AI extraction server lost. Please check your internet and try again.');
        },
      );
      final responseData = await response.stream.bytesToString();
      final jsonMap = jsonDecode(responseData);

      if (jsonMap['success'] == true && jsonMap['data'] != null) {
        print(
          '=== AI_API_RESPONSE_SUCCESS === Data Received: ${jsonMap['data']}',
        );
        final model = AnalyzeVideoResponseModel.fromJson(jsonMap['data']);
        emit(AnalyzeVideoSuccess(data: model, videoPath: event.videoPath));
      } else {
        final errorMsg = jsonMap['message'] ?? 'Unknown error';
        print('=== AI_API_RESPONSE_FAILED === Error: $errorMsg');
        emit(AnalyzeVideoFailure(message: errorMsg));
      }
    } catch (e) {
      emit(AnalyzeVideoFailure(message: e.toString()));
    } finally {
      _socket?.disconnect();
      _socket?.dispose();
      _socket = null;
    }
  }

  void _onAnalyzeVideoProgressUpdated(
    AnalyzeVideoProgressUpdated event,
    Emitter<AnalyzeVideoState> emit,
  ) {
    emit(
      AnalyzeVideoProgressState(
        percent: event.percent,
        currentStep: event.currentStep,
        statusMatrix: event.statusMatrix,
      ),
    );
  }

  Future<void> _onUpdateAssessmentRequested(
    UpdateAssessmentRequested event,
    Emitter<AnalyzeVideoState> emit,
  ) async {
    emit(UpdateAssessmentLoading());
    try {
      final token = TokenManager.instance.getToken() ?? '';
      final url = ApiUrl.updateBuybackAssessment(event.data.assessmentId);

      final body = {
        "suggestedTitle": event.data.suggestedTitle,
        "brand": event.data.brand,
        "model": event.data.model,
        "detectedCondition": event.data.detectedCondition,
        "estimatedMarketPrice": event.data.estimatedMarketPrice,
        "category": event.data.category,
        "description": event.data.description,
        "year": event.data.year,
        "processor": event.data.processor,
        "memory": event.data.memory,
        "storage": event.data.storage,
        "extractedImages": event.data.extractedImages,
        "images": event.data.extractedImages,
        "imageUrl": event.data.extractedImages.isNotEmpty ? event.data.extractedImages.first : "",
        "additionalFields": event.data.additionalFields
            .map((e) => {"label": e.label, "value": e.value})
            .toList(),
      };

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
