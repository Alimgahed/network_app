/// Application-wide constants.
class AppConstants {
  AppConstants._();

  static const String appName = 'Network Monitor';
  static const String appVersion = '1.0.0';

  static const int defaultPingIntervalSeconds = 30;
  static const int minPingIntervalSeconds = 5;
  static const int maxPingIntervalSeconds = 86400;
  static const int defaultHighLatencyThresholdMs = 150;
  static const int pingTimeoutSeconds = 15;

  static const double sidebarWidth = 260;
  static const double sidebarCollapsedWidth = 72;
  static const double contentMaxWidth = 1600;
  static const double tableRowHeight = 52;

  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration skeletonDuration = Duration(milliseconds: 1500);
}
