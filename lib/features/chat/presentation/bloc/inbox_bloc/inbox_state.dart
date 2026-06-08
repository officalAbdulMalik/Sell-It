import 'package:cell_it/features/chat/data/models/chat_inbox_model.dart';

abstract class InboxState {}

class InboxInitial extends InboxState {}

class InboxLoading extends InboxState {}

class InboxLoaded extends InboxState {
  final List<ChatInboxModel> inboxList;

  InboxLoaded({required this.inboxList});
}

class InboxFailure extends InboxState {
  final String message;

  InboxFailure({required this.message});
}
