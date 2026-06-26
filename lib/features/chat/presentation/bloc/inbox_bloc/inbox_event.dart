abstract class InboxEvent {}

class GetInboxRequested extends InboxEvent {
  final String filter;
  final String searchQuery;
  GetInboxRequested({this.filter = 'all', this.searchQuery = ''});
}
