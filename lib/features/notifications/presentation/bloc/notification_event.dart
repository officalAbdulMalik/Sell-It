import 'package:equatable/equatable.dart';

abstract class NotificationEvent extends Equatable {
  const NotificationEvent();

  @override
  List<Object?> get props => [];
}

class FetchNotifications extends NotificationEvent {}

/// Drops all loaded notifications, e.g. on logout.
class ClearNotifications extends NotificationEvent {}

class DeleteNotification extends NotificationEvent {
  final String id;
  const DeleteNotification(this.id);

  @override
  List<Object?> get props => [id];
}

class MarkAllAsRead extends NotificationEvent {}

class MarkAsRead extends NotificationEvent {
  final String id;
  const MarkAsRead(this.id);

  @override
  List<Object?> get props => [id];
}
