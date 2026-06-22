abstract class InboxEvent {}

class GetInboxRequested extends InboxEvent {
  final String filter;
  GetInboxRequested({this.filter = 'all'});
}
