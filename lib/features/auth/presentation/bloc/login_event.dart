part of 'login_bloc.dart';

sealed class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object> get props => [];
}

class LoginRequestEvent extends LoginEvent {
  final Map<String, String> data;
  const LoginRequestEvent({required this.data});

  @override
  List<Object> get props => [data];
}

class ForgotPasswordRequestEvent extends LoginEvent {
  final Map<String, String> data;
  const ForgotPasswordRequestEvent({required this.data});

  @override
  List<Object> get props => [data];
}

class VerifyEmailRequestEvent extends LoginEvent {
  final Map<String, String> data;
  const VerifyEmailRequestEvent({required this.data});

  @override
  List<Object> get props => [data];
}

class LogoutRequestEvent extends LoginEvent {
  const LogoutRequestEvent();

  @override
  List<Object> get props => [];
}

class VerifyResetOtpRequestEvent extends LoginEvent {
  final Map<String, String> data;
  const VerifyResetOtpRequestEvent({required this.data});

  @override
  List<Object> get props => [data];
}

class ResetPasswordRequestEvent extends LoginEvent {
  final Map<String, String> data;
  const ResetPasswordRequestEvent({required this.data});

  @override
  List<Object> get props => [data];
}

class SocialLoginRequestEvent extends LoginEvent {
  final String authProvider;
  const SocialLoginRequestEvent({required this.authProvider});

  @override
  List<Object> get props => [authProvider];
}

class DeleteAccountRequestEvent extends LoginEvent {
  const DeleteAccountRequestEvent();

  @override
  List<Object> get props => [];
}
