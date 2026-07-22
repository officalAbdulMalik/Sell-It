import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/data/network/network_api_services.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'recommended_ads_event.dart';
import 'recommended_ads_state.dart';

class RecommendedAdsBloc
    extends Bloc<RecommendedAdsEvent, RecommendedAdsState> {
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

      print('===================my recommended api resposne');
      print('URL: $url');
      print('RESPONSE: $response');
      print('====================================');

      final json = response as Map<String, dynamic>;

      if (json['success'] == true) {
        final data =
            json['data'] ??
            json['ads'] ??
            json['recommendations'] ??
            json['recommendedAds'] ??
            json['recentlyViewed'];

        print('EXTRACTED DATA FIELD: $data');

        if (data != null && data is List) {
          final ads = data.map((e) {
            try {
              return FeedItemModel.fromJson(e as Map<String, dynamic>);
            } catch (parseError, stackTrace) {
              print('ERROR PARSING FEED ITEM: $e');
              print('PARSE ERROR: $parseError');
              print('STACK TRACE: $stackTrace');
              rethrow;
            }
          }).toList();
          print('SUCCESSFULLY PARSED ${ads.length} ITEMS');
          emit(RecommendedAdsLoaded(ads));
        } else {
          print('DATA IS NOT A LIST OR IS NULL');
          emit(const RecommendedAdsLoaded([]));
        }
      } else {
        print('API SUCCESS FLAG IS FALSE. Message: ${json['message']}');
        emit(
          RecommendedAdsError(
            json['message']?.toString() ?? 'Failed to load recommended ads',
          ),
        );
      }
    } catch (e, stackTrace) {
      print('=== RECOMMENDED ADS EXCEPTION ===');
      print('ERROR: $e');
      print('STACKTRACE: $stackTrace');
      print('=================================');
      emit(RecommendedAdsError(e.toString()));
    }
  }
}
