part of 'contact_support_bloc.dart';

enum ContactSupportStatus { initial, loading, success, failure }

class ContactSupportState {
  final ContactSupportStatus status;
  final String? errorMessage;

  const ContactSupportState({
    this.status = ContactSupportStatus.initial,
    this.errorMessage,
  });

  ContactSupportState copyWith({
    ContactSupportStatus? status,
    String? errorMessage,
  }) {
    return ContactSupportState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
