import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/support/data/repository/contact_support_repository.dart';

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
      await _repository.submitSupportRequest(
        subject: event.subject,
        message: event.message,
        attachmentUrl: event.attachmentUrl,
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw Exception('Request timed out due to slow internet connection.');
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
