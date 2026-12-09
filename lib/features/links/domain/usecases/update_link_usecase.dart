import 'package:network_app/core/constants/app_constants.dart';
import 'package:network_app/core/utils/ip_validator.dart';
import 'package:network_app/features/links/domain/repositories/link_repository.dart';

/// Validates and updates an existing monitored link.
class UpdateLinkUseCase {
  UpdateLinkUseCase(this._repository);

  final LinkRepository _repository;

  Future<void> call({
    required int id,
    required String name,
    required String ipAddress,
    required String site,
    required String type,
    required int interval,
    String notes = '',
    String? branchName,
    String? branchLlOrder,
    String? stationName,
    String? stationLlOrder,

    bool? notificationsEnabled,
    bool? monitoringEnabled,
  }) {
    if (name.trim().isEmpty || ipAddress.trim().isEmpty) {
      throw ArgumentError('Name and IP are required');
    }
    if (!IpValidator.isValid(ipAddress)) {
      throw ArgumentError('Invalid IP address');
    }
    if (interval < AppConstants.minPingIntervalSeconds ||
        interval > AppConstants.maxPingIntervalSeconds) {
      throw ArgumentError('Interval must be between 5 and 86400 seconds');
    }
    return _repository.updateLink(
      id: id,
      name: name.trim(),
      ipAddress: ipAddress.trim(),
      site: site.trim(),
      type: type,
      interval: interval,
      notes: notes.trim(),
      branchName: branchName?.trim(),
      branchLlOrder: branchLlOrder?.trim(),
      stationName: stationName?.trim(),
      stationLlOrder: stationLlOrder?.trim(),

      notificationsEnabled: notificationsEnabled,
      monitoringEnabled: monitoringEnabled,
    );
  }
}
