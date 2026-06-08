import 'package:local_notifier/local_notifier.dart';
import 'package:network_app/core/constants/app_constants.dart';

/// Sends native desktop notifications for link status changes.
class NotificationService {
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    await localNotifier.setup(
      appName: AppConstants.appName,
    );
    _initialized = true;
  }

  Future<void> showLinkDown({
    required String linkName,
    required String ipAddress,
  }) async {
    if (!_initialized) return;
    final notification = LocalNotification(
      title: 'Link Down — $linkName',
      body: '$ipAddress is unreachable',
    );
    await notification.show();
  }

  Future<void> showLinkUp({
    required String linkName,
    required String ipAddress,
  }) async {
    if (!_initialized) return;
    final notification = LocalNotification(
      title: 'Link Restored — $linkName',
      body: '$ipAddress is back online',
    );
    await notification.show();
  }
}
