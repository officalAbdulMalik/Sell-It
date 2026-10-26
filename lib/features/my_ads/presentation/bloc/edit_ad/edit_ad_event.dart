import 'package:equatable/equatable.dart';

abstract class EditAdEvent extends Equatable {
  const EditAdEvent();

  @override
  List<Object> get props => [];
}

class EditAdSubmitted extends EditAdEvent {
  final String adId;
  final Map<String, dynamic> data;

  const EditAdSubmitted({required this.adId, required this.data});

  @override
  List<Object> get props => [adId, data];
}

class ResetEditAdState extends EditAdEvent {
  const ResetEditAdState();

  @override
  List<Object> get props => [];
}

typedef ResetEditAdEvent = ResetEditAdState;
