abstract class InboxEvent {}

class GetInboxRequested extends InboxEvent {
  final String filter;
  final String searchQuery;
  final bool isSilent;
  GetInboxRequested({this.filter = 'all', this.searchQuery = '', this.isSilent = false});
}

class DeleteInboxRoomRequested extends InboxEvent {
  final String roomId;
  DeleteInboxRoomRequested({required this.roomId});
}

/// Drops the loaded inbox, e.g. on logout.
class ClearInbox extends InboxEvent {}
