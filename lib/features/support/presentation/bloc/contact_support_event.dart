part of 'contact_support_bloc.dart';

abstract class ContactSupportEvent {
  const ContactSupportEvent();
}

class SubmitSupportRequest extends ContactSupportEvent {
  final String subject;
  final String message;
  final String? attachmentUrl;

  const SubmitSupportRequest({
    required this.subject,
    required this.message,
    this.attachmentUrl,
  });
}

class ResetSupportState extends ContactSupportEvent {
  const ResetSupportState();
}
