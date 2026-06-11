// import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
// import 'package:http_parser/http_parser.dart';
// import 'package:cell_it/core/constants/api_url.dart';
// import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'analyze_video_event.dart';
import 'analyze_video_state.dart';

class AnalyzeVideoBloc extends Bloc<AnalyzeVideoEvent, AnalyzeVideoState> {
  AnalyzeVideoBloc() : super(AnalyzeVideoInitial()) {
    on<AnalyzeVideoRequested>(_onAnalyzeVideoRequested);
    on<UpdateAssessmentRequested>(_onUpdateAssessmentRequested);
  }

  Future<void> _onAnalyzeVideoRequested(
    AnalyzeVideoRequested event,
    Emitter<AnalyzeVideoState> emit,
  ) async {
    emit(AnalyzeVideoLoading());
    try {
      // API call commented out for local UI testing
      /*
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

      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      final jsonMap = jsonDecode(responseData);

      if (jsonMap['success'] == true && jsonMap['data'] != null) {
        print('Analyze Video Success: ${jsonMap['data']}');
        final model = AnalyzeVideoResponseModel.fromJson(jsonMap['data']);
        emit(AnalyzeVideoSuccess(data: model, videoPath: event.videoPath));
      } else {
        final errorMsg = jsonMap['message'] ?? 'Unknown error';
        print('Analyze Video Failed: $errorMsg');
        emit(AnalyzeVideoFailure(message: errorMsg));
      }
      */

      // Mock Response for Local Testing
      await Future.delayed(const Duration(milliseconds: 1500));
      final model = AnalyzeVideoResponseModel(
        assessmentId: 'mock-assessment-123',
        suggestedTitle: 'MacBook Pro 14"',
        brand: 'Apple',
        model: 'M3 Pro',
        detectedCondition: 'Good',
        estimatedMarketPrice: 1500,
        category: 'Laptops',
        description:
            'MacBook Pro in excellent condition. Includes original charger and box. Minimal wear and tear on the body.',
        year: '2023',
        processor: 'M3 Pro (12-core)',
        memory: '18GB Unified',
        storage: '512GB SSD',
        additionalFields: [
          const AnalyzeVideoAdditionalField(
            label: 'Warranty',
            value: '1 Year Apple Care',
          ),
        ],
        extractedImages: [
          'https://picsum.photos/id/0/400/300',
          'https://picsum.photos/id/1/400/300',
          'https://picsum.photos/id/2/400/300',
        ],
        status: 'ANALYZED',
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      );
      emit(AnalyzeVideoSuccess(data: model, videoPath: event.videoPath));
    } catch (e) {
      emit(AnalyzeVideoFailure(message: e.toString()));
    }
  }

  Future<void> _onUpdateAssessmentRequested(
    UpdateAssessmentRequested event,
    Emitter<AnalyzeVideoState> emit,
  ) async {
    emit(UpdateAssessmentLoading());
    try {
      // API call commented out for local UI testing
      /*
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

      final jsonMap = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonMap['success'] == true) {
        emit(UpdateAssessmentSuccess(
            message: jsonMap['message'] ?? 'Assessment updated successfully'));
      } else {
        final errorMsg = jsonMap['message'] ?? 'Failed to update assessment';
        emit(UpdateAssessmentFailure(message: errorMsg));
      }
      */

      // Mock Response for Local Testing
      await Future.delayed(const Duration(milliseconds: 1500));
      emit(
        UpdateAssessmentSuccess(
          message: 'Assessment updated successfully (Mocked)',
        ),
      );
    } catch (e) {
      emit(UpdateAssessmentFailure(message: e.toString()));
    }
  }
}
