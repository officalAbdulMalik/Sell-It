import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'dart:developer';
import 'package:cell_it/features/auth/data/models/login_model.dart';
import 'package:cell_it/features/auth/data/models/forgot_password_model.dart';
import 'package:cell_it/features/auth/data/models/verify_email_model.dart';
import 'package:cell_it/features/auth/data/repositories/login_repository.dart';
import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/features/auth/presentation/services/social_auth_service.dart';
import 'package:cell_it/core/utils/auth_error_mapper.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final LoginRepository loginRepository;

  LoginBloc({required this.loginRepository}) : super(LoginInitial()) {
    on<LoginRequestEvent>(_onLoginRequest);
    on<ForgotPasswordRequestEvent>(_onForgotPassword);
    on<VerifyEmailRequestEvent>(_onVerifyEmail);
    on<VerifyResetOtpRequestEvent>(_onVerifyResetOtp);
    on<LogoutRequestEvent>(_onLogout);
    on<ResetPasswordRequestEvent>(_onResetPassword);
    on<SocialLoginRequestEvent>(_onSocialLogin);
    on<DeleteAccountRequestEvent>(_onDeleteAccount);
  }

  Future<void> _onLoginRequest(
    LoginRequestEvent event,
    Emitter<LoginState> emit,
  ) async {
    emit(LoginLoading());
    final LoginResponseModel response = await loginRepository.login(
      data: event.data,
    );
    if (response.status == true) {
      emit(LoginLoaded(loginResponseModel: response));
    } else {
      emit(
        LoginError(
          error: AuthErrorMapper.mapError(
            response.msg ?? 'Login failed. Please try again.',
          ),
        ),
      );
    }
  }

  Future<void> _onForgotPassword(
    ForgotPasswordRequestEvent event,
    Emitter<LoginState> emit,
  ) async {
    emit(LoginLoading());
    final ForgotPasswordResponseModel response = await loginRepository
        .forgotPassword(data: event.data);
    if (response.status == true) {
      emit(ForgotPasswordLoaded(forgotPasswordResponseModel: response));
    } else {
      emit(
        LoginError(
          error: AuthErrorMapper.mapError(
            response.msg ?? 'Request failed. Please try again.',
          ),
        ),
      );
    }
  }

  Future<void> _onVerifyEmail(
    VerifyEmailRequestEvent event,
    Emitter<LoginState> emit,
  ) async {
    emit(LoginLoading());
    final VerifyEmailResponseModel response = await loginRepository.verifyEmail(
      data: event.data,
    );
    if (response.success == true) {
      emit(VerifyEmailLoaded(verifyEmailResponseModel: response));
    } else {
      emit(
        LoginError(
          error: AuthErrorMapper.mapError(
            response.message ?? 'Verification failed. Please try again.',
          ),
        ),
      );
    }
  }

  Future<void> _onVerifyResetOtp(
    VerifyResetOtpRequestEvent event,
    Emitter<LoginState> emit,
  ) async {
    emit(LoginLoading());
    final ForgotPasswordResponseModel response = await loginRepository
        .verifyResetOtp(data: event.data);
    if (response.status == true) {
      emit(VerifyResetOtpLoaded(responseModel: response));
    } else {
      emit(
        LoginError(
          error: AuthErrorMapper.mapError(
            response.msg ?? 'Invalid or expired password reset OTP',
          ),
        ),
      );
    }
  }

  Future<void> _onResetPassword(
    ResetPasswordRequestEvent event,
    Emitter<LoginState> emit,
  ) async {
    emit(LoginLoading());
    final ForgotPasswordResponseModel response = await loginRepository
        .resetPassword(data: event.data);
    if (response.status == true) {
      emit(ResetPasswordLoaded(responseModel: response));
    } else {
      emit(
        LoginError(
          error: AuthErrorMapper.mapError(
            response.msg ?? 'Reset failed. Please try again.',
          ),
        ),
      );
    }
  }

  Future<void> _onLogout(
    LogoutRequestEvent event,
    Emitter<LoginState> emit,
  ) async {
    await SharedPref.instance.clearAuth();
    emit(LoggedOut());
  }

  Future<void> _onSocialLogin(
    SocialLoginRequestEvent event,
    Emitter<LoginState> emit,
  ) async {
    emit(LoginLoading(provider: event.authProvider));
    try {
      final socialAuthService = SocialAuthService();
      Map<String, String>? socialData;
      if (event.authProvider == 'google') {
        await socialAuthService.signInWithGoogle();
        final user = socialAuthService.currentUser;
        if (user != null) {
          final idToken = await user.getIdToken(true) ?? '';
          log(
            "🚀 FIREBASE ID TOKEN (LoginBloc): \n$idToken",
            name: 'LoginBloc',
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
          emit(LoginLoaded(loginResponseModel: response));
        } else {
          emit(
            LoginError(
              error: AuthErrorMapper.mapError(
                response.msg ?? 'Social login failed. Please try again.',
              ),
            ),
          );
        }
      } else {
        emit(const LoginError(error: 'Social login cancelled or failed.'));
      }
    } catch (e) {
      emit(LoginError(error: AuthErrorMapper.mapError(e.toString())));
    }
  }

  Future<void> _onDeleteAccount(
    DeleteAccountRequestEvent event,
    Emitter<LoginState> emit,
  ) async {
    emit(LoginLoading());
    final LoginResponseModel response = await loginRepository.deleteAccount();
    if (response.status == true) {
      await SharedPref.instance.clearAuth();
      emit(LoggedOut());
    } else {
      emit(
        LoginError(
          error: AuthErrorMapper.mapError(
            response.msg ?? 'Failed to delete account. Please try again.',
          ),
        ),
      );
    }
  }
}
