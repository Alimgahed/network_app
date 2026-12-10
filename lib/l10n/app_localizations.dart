import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Network Monitor'**
  String get appTitle;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @links.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get links;

  /// No description provided for @events.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get events;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @totalLinks.
  ///
  /// In en, this message translates to:
  /// **'Total Links'**
  String get totalLinks;

  /// No description provided for @onlineLinks.
  ///
  /// In en, this message translates to:
  /// **'Online Links'**
  String get onlineLinks;

  /// No description provided for @offlineLinks.
  ///
  /// In en, this message translates to:
  /// **'Offline Links'**
  String get offlineLinks;

  /// No description provided for @availability.
  ///
  /// In en, this message translates to:
  /// **'Currently reachable'**
  String get availability;

  /// No description provided for @lastUpdate.
  ///
  /// In en, this message translates to:
  /// **'Last Update'**
  String get lastUpdate;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @linkName.
  ///
  /// In en, this message translates to:
  /// **'Link Name'**
  String get linkName;

  /// No description provided for @ipAddress.
  ///
  /// In en, this message translates to:
  /// **'IP Address'**
  String get ipAddress;

  /// No description provided for @site.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get site;

  /// No description provided for @latency.
  ///
  /// In en, this message translates to:
  /// **'Latency'**
  String get latency;

  /// No description provided for @lastCheck.
  ///
  /// In en, this message translates to:
  /// **'Last check'**
  String get lastCheck;

  /// No description provided for @uptime.
  ///
  /// In en, this message translates to:
  /// **'Probe success (last 500)'**
  String get uptime;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get search;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @highLatency.
  ///
  /// In en, this message translates to:
  /// **'High Latency'**
  String get highLatency;

  /// No description provided for @addLink.
  ///
  /// In en, this message translates to:
  /// **'Add Link'**
  String get addLink;

  /// No description provided for @editLink.
  ///
  /// In en, this message translates to:
  /// **'Edit Link'**
  String get editLink;

  /// No description provided for @deleteLink.
  ///
  /// In en, this message translates to:
  /// **'Delete Link'**
  String get deleteLink;

  /// No description provided for @siteName.
  ///
  /// In en, this message translates to:
  /// **'Site Name'**
  String get siteName;

  /// No description provided for @linkType.
  ///
  /// In en, this message translates to:
  /// **'Link Type'**
  String get linkType;

  /// No description provided for @pingInterval.
  ///
  /// In en, this message translates to:
  /// **'Ping Interval (seconds)'**
  String get pingInterval;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this link?'**
  String get confirmDelete;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @invalidIp.
  ///
  /// In en, this message translates to:
  /// **'Invalid IP address'**
  String get invalidIp;

  /// No description provided for @invalidInterval.
  ///
  /// In en, this message translates to:
  /// **'Enter an interval from 5 to 86400 seconds'**
  String get invalidInterval;

  /// No description provided for @linkDetails.
  ///
  /// In en, this message translates to:
  /// **'Link Details'**
  String get linkDetails;

  /// No description provided for @lastPing.
  ///
  /// In en, this message translates to:
  /// **'Last Ping'**
  String get lastPing;

  /// No description provided for @averageLatency.
  ///
  /// In en, this message translates to:
  /// **'Average Latency'**
  String get averageLatency;

  /// No description provided for @numberOfOutages.
  ///
  /// In en, this message translates to:
  /// **'Outages'**
  String get numberOfOutages;

  /// No description provided for @currentDowntime.
  ///
  /// In en, this message translates to:
  /// **'Current Downtime'**
  String get currentDowntime;

  /// No description provided for @lastOnlineTime.
  ///
  /// In en, this message translates to:
  /// **'Last Online Time'**
  String get lastOnlineTime;

  /// No description provided for @eventLogs.
  ///
  /// In en, this message translates to:
  /// **'Event Logs'**
  String get eventLogs;

  /// No description provided for @timestamp.
  ///
  /// In en, this message translates to:
  /// **'Timestamp'**
  String get timestamp;

  /// No description provided for @eventType.
  ///
  /// In en, this message translates to:
  /// **'Event Type'**
  String get eventType;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @linkDown.
  ///
  /// In en, this message translates to:
  /// **'Link Down'**
  String get linkDown;

  /// No description provided for @linkUp.
  ///
  /// In en, this message translates to:
  /// **'Link Up'**
  String get linkUp;

  /// No description provided for @noLinks.
  ///
  /// In en, this message translates to:
  /// **'No links configured'**
  String get noLinks;

  /// No description provided for @noLinksDescription.
  ///
  /// In en, this message translates to:
  /// **'Add your first network link to start monitoring.'**
  String get noLinksDescription;

  /// No description provided for @noEvents.
  ///
  /// In en, this message translates to:
  /// **'No events recorded'**
  String get noEvents;

  /// No description provided for @noEventsDescription.
  ///
  /// In en, this message translates to:
  /// **'Events will appear when link status changes.'**
  String get noEventsDescription;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get error;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @highLatencyThreshold.
  ///
  /// In en, this message translates to:
  /// **'High Latency Threshold (ms)'**
  String get highLatencyThreshold;

  /// No description provided for @monitoringStatus.
  ///
  /// In en, this message translates to:
  /// **'Monitoring Status'**
  String get monitoringStatus;

  /// No description provided for @monitoringActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get monitoringActive;

  /// No description provided for @monitoringInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get monitoringInactive;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actions;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @ascending.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get ascending;

  /// No description provided for @descending.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get descending;

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get never;

  /// No description provided for @ms.
  ///
  /// In en, this message translates to:
  /// **'ms'**
  String get ms;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'seconds'**
  String get seconds;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get minutes;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get hours;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get days;

  /// No description provided for @linkRestored.
  ///
  /// In en, this message translates to:
  /// **'Link Restored'**
  String get linkRestored;

  /// No description provided for @linkDownNotification.
  ///
  /// In en, this message translates to:
  /// **'Link is down'**
  String get linkDownNotification;

  /// No description provided for @linkUpNotification.
  ///
  /// In en, this message translates to:
  /// **'Link is back online'**
  String get linkUpNotification;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @recentEvents.
  ///
  /// In en, this message translates to:
  /// **'Recent Events'**
  String get recentEvents;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @filterByType.
  ///
  /// In en, this message translates to:
  /// **'Filter by type'**
  String get filterByType;

  /// No description provided for @filterByStatus.
  ///
  /// In en, this message translates to:
  /// **'Filter by status'**
  String get filterByStatus;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResults;

  /// No description provided for @fiber.
  ///
  /// In en, this message translates to:
  /// **'Fiber'**
  String get fiber;

  /// No description provided for @wireless.
  ///
  /// In en, this message translates to:
  /// **'Wireless'**
  String get wireless;

  /// No description provided for @microwave.
  ///
  /// In en, this message translates to:
  /// **'Microwave'**
  String get microwave;

  /// No description provided for @satellite.
  ///
  /// In en, this message translates to:
  /// **'Satellite'**
  String get satellite;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @currentStatus.
  ///
  /// In en, this message translates to:
  /// **'Current Status'**
  String get currentStatus;

  /// No description provided for @monitoringEngine.
  ///
  /// In en, this message translates to:
  /// **'Monitoring Engine'**
  String get monitoringEngine;

  /// No description provided for @database.
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get database;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable Desktop Notifications'**
  String get enableNotifications;

  /// No description provided for @trace.
  ///
  /// In en, this message translates to:
  /// **'Trace'**
  String get trace;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// No description provided for @checkNow.
  ///
  /// In en, this message translates to:
  /// **'Check Now'**
  String get checkNow;

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get checking;

  /// No description provided for @backupDatabase.
  ///
  /// In en, this message translates to:
  /// **'Backup Database'**
  String get backupDatabase;

  /// No description provided for @restoreDatabase.
  ///
  /// In en, this message translates to:
  /// **'Restore Database'**
  String get restoreDatabase;

  /// No description provided for @backupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup created successfully'**
  String get backupSuccess;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create backup'**
  String get backupFailed;

  /// No description provided for @restoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Database restored. Monitoring can continue without restarting.'**
  String get restoreSuccess;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to restore database'**
  String get restoreFailed;

  /// No description provided for @ping.
  ///
  /// In en, this message translates to:
  /// **'Ping'**
  String get ping;

  /// No description provided for @disableNotification.
  ///
  /// In en, this message translates to:
  /// **'Disable Notifications'**
  String get disableNotification;

  /// No description provided for @enableNotification.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get enableNotification;

  /// No description provided for @clearDatabase.
  ///
  /// In en, this message translates to:
  /// **'Clear Database'**
  String get clearDatabase;

  /// No description provided for @confirmClearDatabase.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete all data from the database?'**
  String get confirmClearDatabase;

  /// No description provided for @clearSuccess.
  ///
  /// In en, this message translates to:
  /// **'Database cleared successfully'**
  String get clearSuccess;

  /// No description provided for @clearFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to clear database'**
  String get clearFailed;

  /// No description provided for @stale.
  ///
  /// In en, this message translates to:
  /// **'Stale result'**
  String get stale;

  /// No description provided for @monitorHealth.
  ///
  /// In en, this message translates to:
  /// **'Monitoring health'**
  String get monitorHealth;

  /// No description provided for @activeProbes.
  ///
  /// In en, this message translates to:
  /// **'Active probes'**
  String get activeProbes;

  /// No description provided for @queuedProbes.
  ///
  /// In en, this message translates to:
  /// **'Waiting probes'**
  String get queuedProbes;

  /// No description provided for @completedProbes.
  ///
  /// In en, this message translates to:
  /// **'Completed checks'**
  String get completedProbes;

  /// No description provided for @probeErrors.
  ///
  /// In en, this message translates to:
  /// **'Execution errors'**
  String get probeErrors;

  /// No description provided for @lastError.
  ///
  /// In en, this message translates to:
  /// **'Last execution error'**
  String get lastError;

  /// No description provided for @failureThreshold.
  ///
  /// In en, this message translates to:
  /// **'Failed checks before outage alert'**
  String get failureThreshold;

  /// No description provided for @recoveryThreshold.
  ///
  /// In en, this message translates to:
  /// **'Successful checks before recovery alert'**
  String get recoveryThreshold;

  /// No description provided for @maxConcurrentPings.
  ///
  /// In en, this message translates to:
  /// **'Maximum concurrent probes'**
  String get maxConcurrentPings;

  /// No description provided for @keepPingSamples.
  ///
  /// In en, this message translates to:
  /// **'Recent samples retained per link'**
  String get keepPingSamples;

  /// No description provided for @retentionHelp.
  ///
  /// In en, this message translates to:
  /// **'Older raw ping samples are removed hourly. Events and outages are preserved.'**
  String get retentionHelp;

  /// No description provided for @alertConfirmationHelp.
  ///
  /// In en, this message translates to:
  /// **'Live status shows the latest probe. Alerts and outages require the consecutive checks selected below.'**
  String get alertConfirmationHelp;

  /// No description provided for @confirmRestore.
  ///
  /// In en, this message translates to:
  /// **'Replace current data with this backup? A recovery backup is saved first. Invalid backups leave current data unchanged.'**
  String get confirmRestore;

  /// No description provided for @previousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get previousPage;

  /// No description provided for @nextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get nextPage;

  /// No description provided for @page.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get page;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export links CSV'**
  String get exportCsv;

  /// No description provided for @exportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Export saved'**
  String get exportSuccess;

  /// No description provided for @exportDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Export diagnostics'**
  String get exportDiagnostics;

  /// No description provided for @diagnosticsHelp.
  ///
  /// In en, this message translates to:
  /// **'Exports engine counters and app version only; no passwords, IP addresses, link names, or raw error messages.'**
  String get diagnosticsHelp;

  /// No description provided for @rawSamples.
  ///
  /// In en, this message translates to:
  /// **'Last 500 probes'**
  String get rawSamples;

  /// No description provided for @pingOutputLimit.
  ///
  /// In en, this message translates to:
  /// **'Last 500 lines · stops automatically after 10 minutes'**
  String get pingOutputLimit;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @pauseLink.
  ///
  /// In en, this message translates to:
  /// **'Pause monitoring'**
  String get pauseLink;

  /// No description provided for @resumeLink.
  ///
  /// In en, this message translates to:
  /// **'Resume monitoring'**
  String get resumeLink;

  /// No description provided for @recentProbes.
  ///
  /// In en, this message translates to:
  /// **'Recent probes (up to 120)'**
  String get recentProbes;

  /// No description provided for @packetLoss.
  ///
  /// In en, this message translates to:
  /// **'Probe failure rate'**
  String get packetLoss;

  /// No description provided for @jitter.
  ///
  /// In en, this message translates to:
  /// **'Latency variation (jitter)'**
  String get jitter;

  /// No description provided for @latencyRange.
  ///
  /// In en, this message translates to:
  /// **'Latency range'**
  String get latencyRange;

  /// No description provided for @reportDetails.
  ///
  /// In en, this message translates to:
  /// **'Outage email details'**
  String get reportDetails;

  /// No description provided for @reportDetailsHelp.
  ///
  /// In en, this message translates to:
  /// **'The name and location come from this link. LL Order is extracted from notes when available. Select another existing link in the email preview.'**
  String get reportDetailsHelp;

  /// No description provided for @branchName.
  ///
  /// In en, this message translates to:
  /// **'Branch name'**
  String get branchName;

  /// No description provided for @branchLlOrder.
  ///
  /// In en, this message translates to:
  /// **'This link’s LL Order'**
  String get branchLlOrder;

  /// No description provided for @stationName.
  ///
  /// In en, this message translates to:
  /// **'Station name'**
  String get stationName;

  /// No description provided for @stationLlOrder.
  ///
  /// In en, this message translates to:
  /// **'Station LL Order'**
  String get stationLlOrder;

  /// No description provided for @previewReport.
  ///
  /// In en, this message translates to:
  /// **'Preview outage email'**
  String get previewReport;

  /// No description provided for @emailFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get emailFrom;

  /// No description provided for @emailTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get emailTo;

  /// No description provided for @emailSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get emailSubject;

  /// No description provided for @sendEmail.
  ///
  /// In en, this message translates to:
  /// **'Send email'**
  String get sendEmail;

  /// No description provided for @emailSending.
  ///
  /// In en, this message translates to:
  /// **'Sending email…'**
  String get emailSending;

  /// No description provided for @emailSent.
  ///
  /// In en, this message translates to:
  /// **'Email sent successfully'**
  String get emailSent;

  /// No description provided for @emailFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send email. Please try again.'**
  String get emailFailed;

  /// No description provided for @emailMissingDetails.
  ///
  /// In en, this message translates to:
  /// **'Complete the following link details before sending:'**
  String get emailMissingDetails;

  /// No description provided for @reportOutage.
  ///
  /// In en, this message translates to:
  /// **'Report an outage by email'**
  String get reportOutage;

  /// No description provided for @networkWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Network operations workspace'**
  String get networkWorkspace;

  /// No description provided for @desktopMonitoring.
  ///
  /// In en, this message translates to:
  /// **'Link monitoring & incident response'**
  String get desktopMonitoring;

  /// No description provided for @notChecked.
  ///
  /// In en, this message translates to:
  /// **'Not checked'**
  String get notChecked;

  /// No description provided for @linksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find a link, check its health, or start a diagnostic.'**
  String get linksSubtitle;

  /// No description provided for @eventsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A searchable history of outages and recoveries.'**
  String get eventsSubtitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Control monitoring, alerts and data retention.'**
  String get settingsSubtitle;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get needsAttention;

  /// No description provided for @noAttention.
  ///
  /// In en, this message translates to:
  /// **'No links need attention right now.'**
  String get noAttention;

  /// No description provided for @networkOverview.
  ///
  /// In en, this message translates to:
  /// **'Network overview'**
  String get networkOverview;

  /// No description provided for @connectionDetails.
  ///
  /// In en, this message translates to:
  /// **'Connection details'**
  String get connectionDetails;

  /// No description provided for @emailCc.
  ///
  /// In en, this message translates to:
  /// **'CC'**
  String get emailCc;

  /// No description provided for @emailDelivery.
  ///
  /// In en, this message translates to:
  /// **'Email delivery'**
  String get emailDelivery;

  /// No description provided for @emailDeliveryHelp.
  ///
  /// In en, this message translates to:
  /// **'Outage reports are sent to these recipients after preview.'**
  String get emailDeliveryHelp;

  /// No description provided for @copyOutput.
  ///
  /// In en, this message translates to:
  /// **'Copy output'**
  String get copyOutput;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copied;

  /// No description provided for @connectionHelp.
  ///
  /// In en, this message translates to:
  /// **'Name, network address and location of this link.'**
  String get connectionHelp;

  /// No description provided for @filterResults.
  ///
  /// In en, this message translates to:
  /// **'Matching links'**
  String get filterResults;

  /// No description provided for @operations.
  ///
  /// In en, this message translates to:
  /// **'Operations'**
  String get operations;

  /// No description provided for @stopDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopDiagnostics;

  /// No description provided for @closeDialog.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeDialog;

  /// No description provided for @llOrderHelp.
  ///
  /// In en, this message translates to:
  /// **'The telecom provider’s leased-line service order. This is not an IP address or a 3G order. Use the identifier supplied by the provider.'**
  String get llOrderHelp;

  /// No description provided for @relatedReportLink.
  ///
  /// In en, this message translates to:
  /// **'Include another link / station (optional)'**
  String get relatedReportLink;

  /// No description provided for @selectedLinkOnly.
  ///
  /// In en, this message translates to:
  /// **'Selected link only'**
  String get selectedLinkOnly;

  /// No description provided for @gridView.
  ///
  /// In en, this message translates to:
  /// **'Card view'**
  String get gridView;

  /// No description provided for @listView.
  ///
  /// In en, this message translates to:
  /// **'Table view'**
  String get listView;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
