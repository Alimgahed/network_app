import 'package:network_app/core/constants/app_constants.dart';
import 'package:network_app/core/utils/ip_validator.dart';
import 'package:network_app/features/links/domain/repositories/link_repository.dart';

/// Validates and creates a new monitored link.
class AddLinkUseCase {
  AddLinkUseCase(this._repository);

  final LinkRepository _repository;

  Future<int> call({
    required String name,
    required String ipAddress,
    required String site,
    required String type,
    required int interval,
    String notes = '',
    String branchName = '',
    String branchLlOrder = '',
    String stationName = '',
    String stationLlOrder = '',
  }) {
    _validate(name, ipAddress, interval);
    return _repository.addLink(
      name: name.trim(),
      ipAddress: ipAddress.trim(),
      site: site.trim(),
      type: type,
      interval: interval,
      notes: notes.trim(),
      branchName: branchName.trim(),
      branchLlOrder: branchLlOrder.trim(),
      stationName: stationName.trim(),
      stationLlOrder: stationLlOrder.trim(),
    );
  }

  void _validate(String name, String ip, int interval) {
    if (name.trim().isEmpty || ip.trim().isEmpty) {
      throw ArgumentError('Name and IP are required');
    }
    if (!IpValidator.isValid(ip)) {
      throw ArgumentError('Invalid IP address');
    }
    if (interval < AppConstants.minPingIntervalSeconds ||
        interval > AppConstants.maxPingIntervalSeconds) {
      throw ArgumentError('Interval must be between 5 and 86400 seconds');
    }
  }
}
