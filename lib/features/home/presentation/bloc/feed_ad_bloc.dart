import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/data/network/network_api_services.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_event.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class FeedAdBloc extends Bloc<FeedAdEvent, FeedAdState> {
  final _api = NetworkApiServices();

  FeedAdBloc() : super(const FeedAdInitial()) {
    on<FeedAdFetchRequested>(_onFetch);
  }

  Future<void> _onFetch(
    FeedAdFetchRequested event,
    Emitter<FeedAdState> emit,
  ) async {
    emit(const FeedAdLoading());
    try {
      final token = TokenManager.instance.getToken();
      final url = '${ApiUrl.baseUrl}/feed/${event.id}';
      final response = await _api.getApiOptionalAuth(url, token);

      final json = response as Map<String, dynamic>;
      if (json['success'] == true && json['data'] != null) {
        final data = json['data'] as Map<String, dynamic>;
        final adData = data['ad'] != null
            ? data['ad'] as Map<String, dynamic>
            : data;
        final ad = FeedItemModel.fromJson(adData);
        final sellerData = data['seller'] ?? adData['seller'];
        final seller = sellerData != null
            ? FeedAdSeller.fromJson(sellerData as Map<String, dynamic>)
            : FeedAdSeller(sellerId: '', name: AppLocale.tr.unknown, email: '');
        emit(FeedAdLoaded(ad: ad, seller: seller));
      } else {
        emit(FeedAdError(json['message']?.toString() ?? 'Failed to load ad'));
      }
    } catch (e) {
      emit(FeedAdError(e.toString()));
    }
  }
}
