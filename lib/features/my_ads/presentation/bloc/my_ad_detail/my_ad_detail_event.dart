import 'package:equatable/equatable.dart';

abstract class MyAdDetailEvent extends Equatable {
  const MyAdDetailEvent();

  @override
  List<Object> get props => [];
}

class FetchMyAdDetail extends MyAdDetailEvent {
  final String adId;

  const FetchMyAdDetail(this.adId);

  @override
  List<Object> get props => [adId];
}

class MarkAdSoldEvent extends MyAdDetailEvent {
  final String adId;
  const MarkAdSoldEvent(this.adId);
  @override
  List<Object> get props => [adId];
}

class PauseAdEvent extends MyAdDetailEvent {
  final String adId;
  const PauseAdEvent(this.adId);
  @override
  List<Object> get props => [adId];
}

class ReactivateAdEvent extends MyAdDetailEvent {
  final String adId;
  const ReactivateAdEvent(this.adId);
  @override
  List<Object> get props => [adId];
}

class DeleteAdEvent extends MyAdDetailEvent {
  final String adId;
  const DeleteAdEvent(this.adId);
  @override
  List<Object> get props => [adId];
}

class ResetMyAdDetail extends MyAdDetailEvent {
  const ResetMyAdDetail();
}
