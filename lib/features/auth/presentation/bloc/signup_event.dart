part of 'signup_bloc.dart';

sealed class SignupEvent extends Equatable {
  const SignupEvent();

  @override
  List<Object?> get props => [];
}

class SignupRequestEvent extends SignupEvent {
  final String fullname;
  final String email;
  final String password;
  final String phoneNumber;
  final String? profileImage;

  const SignupRequestEvent({
    required this.fullname,
    required this.email,
    required this.password,
    required this.phoneNumber,
    this.profileImage,
  });

  @override
  List<Object?> get props => [fullname, email, password, phoneNumber, profileImage];
}

class SocialSignupRequestEvent extends SignupEvent {
  final String authProvider;
  const SocialSignupRequestEvent({required this.authProvider});

  @override
  List<Object?> get props => [authProvider];
}
