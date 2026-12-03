import 'package:flutter/material.dart';

import '../core/services/notification_service.dart';
import '../models/app_notification_model.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _service = NotificationService();

  List<AppNotificationModel> notifications = [];

  bool isLoading = false;
  bool isUpdating = false;
  String? errorMessage;

  int _unreadCount = 0;

  int get unreadCount => _unreadCount;

  Future<void> loadNotifications(int instituteId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      notifications = await _service.getNotifications();
      _unreadCount = await _service.getUnreadCount();
    } catch (error) {
      errorMessage = 'Failed to load notifications.';
      debugPrint('Notification error: $error');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    if (isUpdating || _unreadCount == 0) return;

    isUpdating = true;
    notifyListeners();

    try {
      await _service.markAllAsRead();

      for (final notification in notifications) {
        notification.isRead = true;
      }

      _unreadCount = 0;
      errorMessage = null;
    } catch (error) {
      errorMessage = 'Failed to mark notifications as read.';
      debugPrint('Mark all notifications error: $error');
    } finally {
      isUpdating = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(String notificationId) async {
    final notification = notifications.firstWhere(
      (item) => item.id == notificationId,
      orElse: () => throw Exception('Notification not found.'),
    );

    if (notification.isRead) return;

    try {
      await _service.markAsRead(notificationId);

      notification.isRead = true;

      if (_unreadCount > 0) {
        _unreadCount--;
      }

      errorMessage = null;
      notifyListeners();
    } catch (error) {
      errorMessage = 'Failed to update notification.';
      debugPrint('Mark notification error: $error');
      notifyListeners();
    }
  }
}
