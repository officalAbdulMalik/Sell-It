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
