abstract class MyAdsEvent {}

class GetMyAdsRequested extends MyAdsEvent {}

class DuplicateAdRequested extends MyAdsEvent {
  final String adId;
  DuplicateAdRequested({required this.adId});
}

class DeleteAdRequested extends MyAdsEvent {
  final String adId;
  DeleteAdRequested({required this.adId});
}

class RemoveAdLocally extends MyAdsEvent {
  final String adId;
  RemoveAdLocally({required this.adId});
}
