import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/notifications/data/models/notification_model.dart';
import 'package:cell_it/features/notifications/presentation/bloc/notification_event.dart';
import 'package:cell_it/features/notifications/presentation/bloc/notification_state.dart';
import 'package:cell_it/features/notifications/data/repository/notification_repository.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  Timer? _pollingTimer;

  NotificationBloc() : super(const NotificationState()) {
    on<FetchNotifications>(_onFetchNotifications);
    on<MarkAllAsRead>(_onMarkAllAsRead);
    on<MarkAsRead>(_onMarkAsRead);
    on<DeleteNotification>(_onDeleteNotification);
    on<ClearNotifications>((_, emit) => emit(const NotificationState()));

    _startPolling();
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      add(FetchNotifications());
    });
  }

  @override
  Future<void> close() {
    _pollingTimer?.cancel();
    return super.close();
  }

  Future<void> _onFetchNotifications(
    FetchNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    // Guests have no notifications; skip the request (polling still runs so
    // they appear once the user logs in).
    if (!TokenManager.instance.hasToken()) {
      if (state.notifications.isNotEmpty) emit(const NotificationState());
      return;
    }

    if (state.notifications.isEmpty) {
      emit(state.copyWith(status: NotificationStatus.loading));
    }

    try {
      final repository = NotificationRepository();
      final fetchedData = await repository.fetchNotifications();

      // Sort chronologically (newest first)
      fetchedData.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      emit(
        state.copyWith(
          status: NotificationStatus.success,
          notifications: fetchedData,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: NotificationStatus.failure));
    }
  }

  Future<void> _onMarkAllAsRead(
    MarkAllAsRead event,
    Emitter<NotificationState> emit,
  ) async {
    // Optimistic UI update
    final previousState = state.notifications;
    final updated = state.notifications.map((n) {
      return n.copyWith(isUnread: false);
    }).toList();
    emit(state.copyWith(notifications: updated));

    // Call API
    try {
      final repository = NotificationRepository();
      await repository.markAllAsRead();
    } catch (e) {
      // Revert if failed
      emit(state.copyWith(notifications: previousState));
    }
  }

  Future<void> _onMarkAsRead(
    MarkAsRead event,
    Emitter<NotificationState> emit,
  ) async {
    // Optimistic UI update
    final updated = state.notifications.map((n) {
      if (n.id == event.id) {
        return n.copyWith(isUnread: false);
      }
      return n;
    }).toList();
    emit(state.copyWith(notifications: updated));

    // Call API
    try {
      final repository = NotificationRepository();
      await repository.markAsRead(event.id);
    } catch (e) {
      // Revert if failed
      final reverted = state.notifications.map((n) {
        if (n.id == event.id) {
          return n.copyWith(isUnread: true); // Assuming it was unread before
        }
        return n;
      }).toList();
      emit(state.copyWith(notifications: reverted));
    }
  }

  void _onDeleteNotification(
    DeleteNotification event,
    Emitter<NotificationState> emit,
  ) {
    final updated = state.notifications.where((n) => n.id != event.id).toList();
    emit(state.copyWith(notifications: updated));
  }
}
