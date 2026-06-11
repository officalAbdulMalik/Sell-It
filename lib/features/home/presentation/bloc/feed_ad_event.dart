import 'package:equatable/equatable.dart';

abstract class FeedAdEvent extends Equatable {
  const FeedAdEvent();
  @override
  List<Object?> get props => [];
}

class FeedAdFetchRequested extends FeedAdEvent {
  final String id;
  const FeedAdFetchRequested(this.id);
  @override
  List<Object?> get props => [id];
}
