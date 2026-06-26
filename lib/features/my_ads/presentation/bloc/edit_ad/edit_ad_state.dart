import 'package:equatable/equatable.dart';

abstract class EditAdState extends Equatable {
  const EditAdState();

  @override
  List<Object?> get props => [];
}

class EditAdInitial extends EditAdState {}

class EditAdLoading extends EditAdState {}

class EditAdSuccess extends EditAdState {
  final String message;

  const EditAdSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class EditAdFailure extends EditAdState {
  final String error;

  const EditAdFailure(this.error);

  @override
  List<Object?> get props => [error];
}
