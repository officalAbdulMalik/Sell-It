import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'dart:developer';
import 'package:cell_it/features/auth/data/models/login_model.dart';
import 'package:cell_it/features/auth/data/repositories/login_repository.dart';
import 'package:cell_it/features/auth/presentation/services/social_auth_service.dart';
import 'package:cell_it/core/utils/auth_error_mapper.dart';
import 'package:cell_it/features/auth/data/models/signup_response_model.dart';

part 'signup_event.dart';
part 'signup_state.dart';

class SignupBloc extends Bloc<SignupEvent, SignupState> {
  final LoginRepository loginRepository;

  SignupBloc({required this.loginRepository}) : super(SignupInitial()) {
    on<SignupRequestEvent>(_onSignupRequest);
    on<SocialSignupRequestEvent>(_onSocialSignup);
  }

  Future<void> _onSignupRequest(
    SignupRequestEvent event,
    Emitter<SignupState> emit,
  ) async {
    emit(SignupLoading());

    // Validation
    if (event.fullname.trim().isEmpty ||
        event.email.trim().isEmpty ||
        event.password.trim().isEmpty ||
        event.phoneNumber.trim().isEmpty) {
      emit(const SignupError(error: 'Please fill in all required fields'));
      return;
    }

    // Comprehensive email regex (matching ValidationHelper)
    final emailRegex = RegExp(
      r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$",
    );
    if (!emailRegex.hasMatch(event.email.trim())) {
      emit(const SignupError(error: 'Please enter a valid email address'));
      return;
    }

    if (event.password.trim().length < 6) {
      emit(
        const SignupError(error: 'Password must be at least 6 characters long'),
      );
      return;
    }

    final data = <String, String>{
      'fullname': event.fullname.trim(),
      'email': event.email.trim(),
      'password': event.password.trim(),
      'phoneNumber': event.phoneNumber.trim(),
      // profileImage is optional — only include if non-empty
      if (event.profileImage != null && event.profileImage!.trim().isNotEmpty)
        'profileImage': event.profileImage!.trim(),
    };

    final response = await loginRepository.register(data: data);

    if (response.success == true) {
      emit(SignupSuccess(responseModel: response));
    } else {
      emit(
        SignupError(
          error: AuthErrorMapper.mapError(
            response.message ?? 'Signup failed. Please try again.',
          ),
        ),
      );
    }
  }

  Future<void> _onSocialSignup(
    SocialSignupRequestEvent event,
    Emitter<SignupState> emit,
  ) async {
    emit(SignupLoading(provider: event.authProvider));
    try {
      final socialAuthService = SocialAuthService();
      Map<String, String>? socialData;
      if (event.authProvider == 'google') {
        await socialAuthService.signInWithGoogle();
        final user = socialAuthService.currentUser;
        if (user != null) {
          final idToken = await user.getIdToken(true) ?? '';
          log(
            "🚀 FIREBASE ID TOKEN (SignupBloc): \n$idToken",
            name: 'SignupBloc',
          );
          socialData = {
            'provider': 'google',
            'idToken': idToken,
            'uid': user.uid,
            'email': user.email ?? '',
            'fullname': user.displayName ?? '',
            'profileImage': user.photoURL ?? '',
          };
        }
      } else if (event.authProvider == 'apple') {
        final map = await socialAuthService.signInWithApple();
        if (map != null) {
          socialData = map.map((k, v) => MapEntry(k, v.toString()));
        }
      }

      if (socialData != null) {
        final LoginResponseModel response = await loginRepository.socialLogin(
          socialData: socialData,
          authProvider: event.authProvider,
        );
        if (response.status == true) {
          emit(SignupLoaded(responseModel: response));
        } else {
          emit(
            SignupError(
              error: AuthErrorMapper.mapError(
                response.msg ?? 'Social login failed. Please try again.',
              ),
            ),
          );
        }
      } else {
        emit(const SignupError(error: 'Social login cancelled or failed.'));
      }
    } catch (e) {
      emit(SignupError(error: AuthErrorMapper.mapError(e.toString())));
    }
  }
}
