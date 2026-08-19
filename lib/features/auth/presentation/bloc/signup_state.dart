part of 'signup_bloc.dart';

sealed class SignupState extends Equatable {
  const SignupState();

  @override
  List<Object?> get props => [];
}

final class SignupInitial extends SignupState {}

final class SignupLoading extends SignupState {
  final String provider;
  const SignupLoading({this.provider = 'email'});
  @override
  List<Object?> get props => [provider];
}

final class SignupLoaded extends SignupState {
  final LoginResponseModel responseModel;
  const SignupLoaded({required this.responseModel});

  @override
  List<Object?> get props => [responseModel];
}

final class SignupSuccess extends SignupState {
  final SignupResponseModel responseModel;
  const SignupSuccess({required this.responseModel});

  @override
  List<Object?> get props => [responseModel];
}

final class SignupError extends SignupState {
  final String error;
  const SignupError({required this.error});

  @override
  List<Object?> get props => [error];
}
