import 'package:equatable/equatable.dart';

abstract class AdDetailsEvent extends Equatable {
  const AdDetailsEvent();

  @override
  List<Object?> get props => [];
}

class GetAdDetailsRequested extends AdDetailsEvent {
  final String assessmentId;

  const GetAdDetailsRequested({required this.assessmentId});

  @override
  List<Object?> get props => [assessmentId];
}
