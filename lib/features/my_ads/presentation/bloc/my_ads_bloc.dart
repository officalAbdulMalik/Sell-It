import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'my_ads_event.dart';
import 'my_ads_state.dart';

class MyAdsBloc extends Bloc<MyAdsEvent, MyAdsState> {
  MyAdsBloc() : super(MyAdsInitial()) {
    on<GetMyAdsRequested>(_onGetMyAdsRequested);
  }

  Future<void> _onGetMyAdsRequested(
    GetMyAdsRequested event,
    Emitter<MyAdsState> emit,
  ) async {
    emit(MyAdsLoading());
    try {
      final token = TokenManager.instance.getToken() ?? '';
      final url = ApiUrl.getMyAssessments;

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      final jsonMap = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonMap['success'] == true) {
        final dataList = jsonMap['data'] as List<dynamic>? ?? [];
        final ads = dataList.map((e) => MyAdModel.fromJson(e)).toList();
        emit(MyAdsLoaded(ads: ads));
      } else {
        final errorMsg = jsonMap['message'] ?? 'Failed to fetch your ads';
        emit(MyAdsFailure(message: errorMsg));
      }
    } catch (e) {
      emit(MyAdsFailure(message: e.toString()));
    }
  }
}
