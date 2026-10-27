import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/core/services/image_upload_service.dart';
import 'package:cell_it/features/support/data/repository/contact_support_repository.dart';
import 'package:cell_it/core/localization/app_locale.dart';

part 'contact_support_event.dart';
part 'contact_support_state.dart';

class ContactSupportBloc
    extends Bloc<ContactSupportEvent, ContactSupportState> {
  final ContactSupportRepository _repository;

  ContactSupportBloc({required ContactSupportRepository repository})
    : _repository = repository,
      super(const ContactSupportState()) {
    on<SubmitSupportRequest>(_onSubmit);
    on<ResetSupportState>(_onReset);
  }

  Future<void> _onSubmit(
    SubmitSupportRequest event,
    Emitter<ContactSupportState> emit,
  ) async {
    emit(state.copyWith(status: ContactSupportStatus.loading));
    try {
      String? attachmentUrl = event.attachmentUrl;
      if (attachmentUrl != null &&
          attachmentUrl.isNotEmpty &&
          !attachmentUrl.startsWith('http')) {
        try {
          final file = File(attachmentUrl);
          if (await file.exists()) {
            attachmentUrl = await ImageUploadService.upload(file);
          }
        } catch (_) {}
      }

      await _repository
          .submitSupportRequest(
            subject: event.subject,
            message: event.message,
            attachmentUrl: attachmentUrl,
          )
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw Exception(AppLocale.tr.supportRequestTimeout);
            },
          );
      emit(state.copyWith(status: ContactSupportStatus.success));
    } catch (e) {
      emit(
        state.copyWith(
          status: ContactSupportStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onReset(ResetSupportState event, Emitter<ContactSupportState> emit) {
    emit(const ContactSupportState());
  }
}
