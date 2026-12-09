import 'package:network_app/features/links/domain/entities/link_details_entity.dart';
import 'package:network_app/features/links/domain/entities/link_entity.dart';

/// Contract for link data operations.
abstract class LinkRepository {
  Stream<List<LinkEntity>> watchLinks();

  Future<List<LinkEntity>> getLinks();

  Future<LinkEntity?> getLinkById(int id);

  Future<LinkDetailsEntity?> getLinkDetails(int id);

  Stream<LinkDetailsEntity?> watchLinkDetails(int id);

  Future<int> addLink({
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

    bool notificationsEnabled = true,
  });

  Future<void> updateLink({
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
  });

  Future<void> deleteLink(int id);
}
