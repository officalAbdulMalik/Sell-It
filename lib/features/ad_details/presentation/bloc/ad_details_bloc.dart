import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/ad_details/data/models/ad_details_model.dart';
import 'ad_details_event.dart';
import 'ad_details_state.dart';

class AdDetailsBloc extends Bloc<AdDetailsEvent, AdDetailsState> {
  AdDetailsBloc() : super(AdDetailsInitial()) {
    on<GetAdDetailsRequested>(_onGetAdDetailsRequested);
  }

  Future<void> _onGetAdDetailsRequested(
    GetAdDetailsRequested event,
    Emitter<AdDetailsState> emit,
  ) async {
    emit(AdDetailsLoading());
    try {
      final token = TokenManager.instance.getToken();
      final url = ApiUrl.getBuybackAssessment(event.assessmentId);

      final headers = <String, String>{
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty)
          'Authorization': 'Bearer $token',
      };

      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      print('=== GET AD API RESPONSE ===');
      print(response.body);
      print('===========================');

      final jsonMap = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          jsonMap['success'] == true &&
          jsonMap['data'] != null) {
        final model = AdDetailsModel.fromJson(jsonMap['data']);
        emit(AdDetailsLoaded(data: model));
      } else {
        final errorMsg = jsonMap['message'] ?? 'Failed to fetch ad details';
        emit(AdDetailsFailure(message: errorMsg));
      }
    } catch (e) {
      emit(AdDetailsFailure(message: e.toString()));
    }
  }
}
