abstract class MyAdsEvent {}

class GetMyAdsRequested extends MyAdsEvent {}

class DuplicateAdRequested extends MyAdsEvent {
  final String adId;
  DuplicateAdRequested({required this.adId});
}
