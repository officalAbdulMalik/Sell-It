part of 'login_bloc.dart';

sealed class LoginState extends Equatable {
  const LoginState();

  @override
  List<Object> get props => [];
}

final class LoginInitial extends LoginState {}

final class LoginLoading extends LoginState {
  final String provider;
  const LoginLoading({this.provider = 'email'});
  @override
  List<Object> get props => [provider];
}

final class LoginLoaded extends LoginState {
  final LoginResponseModel loginResponseModel;
  const LoginLoaded({required this.loginResponseModel});

  @override
  List<Object> get props => [loginResponseModel];
}

final class LoginError extends LoginState {
  final String error;
  const LoginError({required this.error});

  @override
  List<Object> get props => [error];
}

final class ForgotPasswordLoaded extends LoginState {
  final ForgotPasswordResponseModel forgotPasswordResponseModel;
  const ForgotPasswordLoaded({required this.forgotPasswordResponseModel});

  @override
  List<Object> get props => [forgotPasswordResponseModel];
}

final class VerifyEmailLoaded extends LoginState {
  final VerifyEmailResponseModel verifyEmailResponseModel;
  const VerifyEmailLoaded({required this.verifyEmailResponseModel});

  @override
  List<Object> get props => [verifyEmailResponseModel];
}

final class VerifyResetOtpLoaded extends LoginState {
  final ForgotPasswordResponseModel responseModel;
  const VerifyResetOtpLoaded({required this.responseModel});

  @override
  List<Object> get props => [responseModel];
}

final class ResetPasswordLoaded extends LoginState {
  final ForgotPasswordResponseModel responseModel;
  const ResetPasswordLoaded({required this.responseModel});

  @override
  List<Object> get props => [responseModel];
}

final class LoggedOut extends LoginState {}
