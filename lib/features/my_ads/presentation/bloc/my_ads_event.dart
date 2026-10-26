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

class MarkAdSoldLocally extends MyAdsEvent {
  final String adId;
  MarkAdSoldLocally({required this.adId});
}

class UpdateAdStatusLocally extends MyAdsEvent {
  final String adId;
  final String status;
  UpdateAdStatusLocally({required this.adId, required this.status});
}

class MarkAdSoldRequested extends MyAdsEvent {
  final String adId;
  MarkAdSoldRequested({required this.adId});
}
