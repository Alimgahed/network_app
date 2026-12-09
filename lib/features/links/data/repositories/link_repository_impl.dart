import 'package:network_app/features/links/data/datasources/link_local_datasource.dart';
import 'package:network_app/features/links/domain/entities/link_details_entity.dart';
import 'package:network_app/features/links/domain/entities/link_entity.dart';
import 'package:network_app/features/links/domain/repositories/link_repository.dart';

/// Implementation of [LinkRepository] using local Drift storage.
class LinkRepositoryImpl implements LinkRepository {
  LinkRepositoryImpl(this._dataSource);

  final LinkLocalDataSource _dataSource;

  @override
  Stream<List<LinkEntity>> watchLinks() => _dataSource.watchLinks();

  @override
  Future<List<LinkEntity>> getLinks() => _dataSource.getLinks();

  @override
  Future<LinkEntity?> getLinkById(int id) => _dataSource.getLinkById(id);

  @override
  Future<LinkDetailsEntity?> getLinkDetails(int id) =>
      _dataSource.getLinkDetails(id);

  @override
  Stream<LinkDetailsEntity?> watchLinkDetails(int id) =>
      _dataSource.watchLinkDetails(id);

  @override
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
  }) => _dataSource.insertLink(
    name: name,
    ipAddress: ipAddress,
    site: site,
    type: type,
    interval: interval,
    notes: notes,
    branchName: branchName.trim(),
    branchLlOrder: branchLlOrder.trim(),
    stationName: stationName.trim(),
    stationLlOrder: stationLlOrder.trim(),

    notificationsEnabled: notificationsEnabled,
  );

  @override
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
  }) => _dataSource.updateLink(
    id: id,
    name: name,
    ipAddress: ipAddress,
    site: site,
    type: type,
    interval: interval,
    notes: notes,
    branchName: branchName?.trim(),
    branchLlOrder: branchLlOrder?.trim(),
    stationName: stationName?.trim(),
    stationLlOrder: stationLlOrder?.trim(),

    notificationsEnabled: notificationsEnabled,
    monitoringEnabled: monitoringEnabled,
  );

  @override
  Future<void> deleteLink(int id) => _dataSource.deleteLink(id);
}
