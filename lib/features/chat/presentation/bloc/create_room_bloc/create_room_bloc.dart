import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/data/network/network_api_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'create_room_event.dart';
import 'create_room_state.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class CreateRoomBloc extends Bloc<CreateRoomEvent, CreateRoomState> {
  CreateRoomBloc() : super(CreateRoomInitial()) {
    on<CreateRoomRequested>(_onCreateRoomRequested);
  }

  Future<void> _onCreateRoomRequested(
    CreateRoomRequested event,
    Emitter<CreateRoomState> emit,
  ) async {
    emit(CreateRoomLoading());
    try {
      final token = TokenManager.instance.getToken();
      if (token == null ||
          token.isEmpty ||
          TokenManager.instance.isTokenExpired()) {
        await TokenManager.instance.clearToken();
        emit(
          CreateRoomFailure(
            message: AppLocale.tr.signInToStartChat,
            isUnauthorized: true,
          ),
        );
        return;
      }

      final api = NetworkApiServices();
      final response = await api.postApiAuthorizedWithBody(
        ApiUrl.createRoom,
        token,
        {'adId': event.adId},
      );

      // response is already a decoded map (or dynamic) when using NetworkApiServices
      final jsonMap = response as Map<String, dynamic>;

      if (jsonMap['success'] == true && jsonMap['data'] != null) {
        final data = jsonMap['data'] as Map<String, dynamic>;
        final roomId = data['_id'] as String;
        final adId = data['adId'] as String;

        emit(CreateRoomSuccess(roomId: roomId, adId: adId));
      } else {
        final errorMsg =
            jsonMap['message']?.toString() ?? 'Failed to create room';
        final isAuthErr =
            errorMsg.toLowerCase().contains('not authorized') ||
            errorMsg.toLowerCase().contains('token failed');
        if (isAuthErr) {
          await TokenManager.instance.clearToken();
        }
        emit(CreateRoomFailure(message: errorMsg, isUnauthorized: isAuthErr));
      }
    } catch (e) {
      final errorMsg = e.toString();
      final isAuthErr =
          errorMsg.toLowerCase().contains('not authorized') ||
          errorMsg.toLowerCase().contains('token failed') ||
          errorMsg.toLowerCase().contains('unauthorized');
      if (isAuthErr) {
        await TokenManager.instance.clearToken();
        emit(
          CreateRoomFailure(
            message: AppLocale.tr.sessionExpiredSignInToChat,
            isUnauthorized: true,
          ),
        );
      } else {
        emit(CreateRoomFailure(message: errorMsg));
      }
    }
  }
}
