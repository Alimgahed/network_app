// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Network Monitor';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get links => 'Links';

  @override
  String get events => 'Events';

  @override
  String get settings => 'Settings';

  @override
  String get totalLinks => 'Total Links';

  @override
  String get onlineLinks => 'Online Links';

  @override
  String get offlineLinks => 'Offline Links';

  @override
  String get availability => 'Currently reachable';

  @override
  String get lastUpdate => 'Last Update';

  @override
  String get status => 'Status';

  @override
  String get linkName => 'Link Name';

  @override
  String get ipAddress => 'IP Address';

  @override
  String get site => 'Site';

  @override
  String get latency => 'Latency';

  @override
  String get lastCheck => 'Last check';

  @override
  String get uptime => 'Probe success (last 500)';

  @override
  String get search => 'Search...';

  @override
  String get filter => 'Filter';

  @override
  String get all => 'All';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get highLatency => 'High Latency';

  @override
  String get addLink => 'Add Link';

  @override
  String get editLink => 'Edit Link';

  @override
  String get deleteLink => 'Delete Link';

  @override
  String get siteName => 'Site Name';

  @override
  String get linkType => 'Link Type';

  @override
  String get pingInterval => 'Ping Interval (seconds)';

  @override
  String get notes => 'Notes';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get confirmDelete => 'Are you sure you want to delete this link?';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get invalidIp => 'Invalid IP address';

  @override
  String get invalidInterval => 'Enter an interval from 5 to 86400 seconds';

  @override
  String get linkDetails => 'Link Details';

  @override
  String get lastPing => 'Last Ping';

  @override
  String get averageLatency => 'Average Latency';

  @override
  String get numberOfOutages => 'Outages';

  @override
  String get currentDowntime => 'Current Downtime';

  @override
  String get lastOnlineTime => 'Last Online Time';

  @override
  String get eventLogs => 'Event Logs';

  @override
  String get timestamp => 'Timestamp';

  @override
  String get eventType => 'Event Type';

  @override
  String get details => 'Details';

  @override
  String get linkDown => 'Link Down';

  @override
  String get linkUp => 'Link Up';

  @override
  String get noLinks => 'No links configured';

  @override
  String get noLinksDescription =>
      'Add your first network link to start monitoring.';

  @override
  String get noEvents => 'No events recorded';

  @override
  String get noEventsDescription =>
      'Events will appear when link status changes.';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'Something went wrong';

  @override
  String get retry => 'Retry';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get arabic => 'Arabic';

  @override
  String get highLatencyThreshold => 'High Latency Threshold (ms)';

  @override
  String get monitoringStatus => 'Monitoring Status';

  @override
  String get monitoringActive => 'Active';

  @override
  String get monitoringInactive => 'Inactive';

  @override
  String get about => 'About';

  @override
  String get version => 'Version';

  @override
  String get actions => 'Actions';

  @override
  String get edit => 'Edit';

  @override
  String get sortBy => 'Sort by';

  @override
  String get ascending => 'Ascending';

  @override
  String get descending => 'Descending';

  @override
  String get never => 'Never';

  @override
  String get ms => 'ms';

  @override
  String get seconds => 'seconds';

  @override
  String get minutes => 'minutes';

  @override
  String get hours => 'hours';

  @override
  String get days => 'days';

  @override
  String get linkRestored => 'Link Restored';

  @override
  String get linkDownNotification => 'Link is down';

  @override
  String get linkUpNotification => 'Link is back online';

  @override
  String get overview => 'Overview';

  @override
  String get recentEvents => 'Recent Events';

  @override
  String get viewAll => 'View All';

  @override
  String get filterByType => 'Filter by type';

  @override
  String get filterByStatus => 'Filter by status';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get noResults => 'No results found';

  @override
  String get fiber => 'Fiber';

  @override
  String get wireless => 'Wireless';

  @override
  String get microwave => 'Microwave';

  @override
  String get satellite => 'Satellite';

  @override
  String get other => 'Other';

  @override
  String get currentStatus => 'Current Status';

  @override
  String get monitoringEngine => 'Monitoring Engine';

  @override
  String get database => 'Database';

  @override
  String get notifications => 'Notifications';

  @override
  String get enableNotifications => 'Enable Desktop Notifications';

  @override
  String get trace => 'Trace';

  @override
  String get viewDetails => 'View details';

  @override
  String get checkNow => 'Check Now';

  @override
  String get checking => 'Checking...';

  @override
  String get backupDatabase => 'Backup Database';

  @override
  String get restoreDatabase => 'Restore Database';

  @override
  String get backupSuccess => 'Backup created successfully';

  @override
  String get backupFailed => 'Failed to create backup';

  @override
  String get restoreSuccess =>
      'Database restored. Monitoring can continue without restarting.';

  @override
  String get restoreFailed => 'Failed to restore database';

  @override
  String get ping => 'Ping';

  @override
  String get disableNotification => 'Disable Notifications';

  @override
  String get enableNotification => 'Enable Notifications';

  @override
  String get clearDatabase => 'Clear Database';

  @override
  String get confirmClearDatabase =>
      'Are you sure you want to delete all data from the database?';

  @override
  String get clearSuccess => 'Database cleared successfully';

  @override
  String get clearFailed => 'Failed to clear database';

  @override
  String get stale => 'Stale result';

  @override
  String get monitorHealth => 'Monitoring health';

  @override
  String get activeProbes => 'Active probes';

  @override
  String get queuedProbes => 'Waiting probes';

  @override
  String get completedProbes => 'Completed checks';

  @override
  String get probeErrors => 'Execution errors';

  @override
  String get lastError => 'Last execution error';

  @override
  String get failureThreshold => 'Failed checks before outage alert';

  @override
  String get recoveryThreshold => 'Successful checks before recovery alert';

  @override
  String get maxConcurrentPings => 'Maximum concurrent probes';

  @override
  String get keepPingSamples => 'Recent samples retained per link';

  @override
  String get retentionHelp =>
      'Older raw ping samples are removed hourly. Events and outages are preserved.';

  @override
  String get alertConfirmationHelp =>
      'Live status shows the latest probe. Alerts and outages require the consecutive checks selected below.';

  @override
  String get confirmRestore =>
      'Replace current data with this backup? A recovery backup is saved first. Invalid backups leave current data unchanged.';

  @override
  String get previousPage => 'Previous page';

  @override
  String get nextPage => 'Next page';

  @override
  String get page => 'Page';

  @override
  String get exportCsv => 'Export links CSV';

  @override
  String get exportSuccess => 'Export saved';

  @override
  String get exportDiagnostics => 'Export diagnostics';

  @override
  String get diagnosticsHelp =>
      'Exports engine counters and app version only; no passwords, IP addresses, link names, or raw error messages.';

  @override
  String get rawSamples => 'Last 500 probes';

  @override
  String get pingOutputLimit =>
      'Last 500 lines · stops automatically after 10 minutes';

  @override
  String get paused => 'Paused';

  @override
  String get pauseLink => 'Pause monitoring';

  @override
  String get resumeLink => 'Resume monitoring';

  @override
  String get recentProbes => 'Recent probes (up to 120)';

  @override
  String get packetLoss => 'Probe failure rate';

  @override
  String get jitter => 'Latency variation (jitter)';

  @override
  String get latencyRange => 'Latency range';

  @override
  String get reportDetails => 'Outage email details';

  @override
  String get reportDetailsHelp =>
      'The name and location come from this link. LL Order is extracted from notes when available. Select another existing link in the email preview.';

  @override
  String get branchName => 'Branch name';

  @override
  String get branchLlOrder => 'This link’s LL Order';

  @override
  String get stationName => 'Station name';

  @override
  String get stationLlOrder => 'Station LL Order';

  @override
  String get previewReport => 'Preview outage email';

  @override
  String get emailFrom => 'From';

  @override
  String get emailTo => 'To';

  @override
  String get emailSubject => 'Subject';

  @override
  String get sendEmail => 'Send email';

  @override
  String get emailSending => 'Sending email…';

  @override
  String get emailSent => 'Email sent successfully';

  @override
  String get emailFailed => 'Could not send email. Please try again.';

  @override
  String get emailMissingDetails =>
      'Complete the following link details before sending:';

  @override
  String get reportOutage => 'Report an outage by email';

  @override
  String get networkWorkspace => 'Network operations workspace';

  @override
  String get desktopMonitoring => 'Link monitoring & incident response';

  @override
  String get notChecked => 'Not checked';

  @override
  String get linksSubtitle =>
      'Find a link, check its health, or start a diagnostic.';

  @override
  String get eventsSubtitle =>
      'A searchable history of outages and recoveries.';

  @override
  String get settingsSubtitle =>
      'Control monitoring, alerts and data retention.';

  @override
  String get needsAttention => 'Needs attention';

  @override
  String get noAttention => 'No links need attention right now.';

  @override
  String get networkOverview => 'Network overview';

  @override
  String get connectionDetails => 'Connection details';

  @override
  String get emailCc => 'CC';

  @override
  String get emailDelivery => 'Email delivery';

  @override
  String get emailDeliveryHelp =>
      'Outage reports are sent to these recipients after preview.';

  @override
  String get copyOutput => 'Copy output';

  @override
  String get copied => 'Copied to clipboard';

  @override
  String get connectionHelp =>
      'Name, network address and location of this link.';

  @override
  String get filterResults => 'Matching links';

  @override
  String get operations => 'Operations';

  @override
  String get stopDiagnostics => 'Stop';

  @override
  String get closeDialog => 'Close';

  @override
  String get llOrderHelp =>
      'The telecom provider’s leased-line service order. This is not an IP address or a 3G order. Use the identifier supplied by the provider.';

  @override
  String get relatedReportLink => 'Include another link / station (optional)';

  @override
  String get selectedLinkOnly => 'Selected link only';

  @override
  String get gridView => 'Card view';

  @override
  String get listView => 'Table view';
}
