import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/data/network/network_api_services.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'recommended_ads_event.dart';
import 'recommended_ads_state.dart';

class RecommendedAdsBloc extends Bloc<RecommendedAdsEvent, RecommendedAdsState> {
  final _api = NetworkApiServices();

  RecommendedAdsBloc() : super(RecommendedAdsInitial()) {
    on<FetchRecommendedAds>(_onFetchRecommendedAds);
  }

  Future<void> _onFetchRecommendedAds(
    FetchRecommendedAds event,
    Emitter<RecommendedAdsState> emit,
  ) async {
    emit(RecommendedAdsLoading());
    try {
      final token = TokenManager.instance.getToken();
      final url = ApiUrl.getRecommendedAds(event.adId);
      final response = await _api.getApiOptionalAuth(url, token);
      final json = response as Map<String, dynamic>;
      
      if (json['success'] == true && json['data'] != null) {
        final List<dynamic> data = json['data'];
        final ads = data.map((e) => FeedItemModel.fromJson(e as Map<String, dynamic>)).toList();
        emit(RecommendedAdsLoaded(ads));
      } else {
        emit(RecommendedAdsError(json['message']?.toString() ?? 'Failed to load recommended ads'));
      }
    } catch (e) {
      emit(RecommendedAdsError(e.toString()));
    }
  }
}
