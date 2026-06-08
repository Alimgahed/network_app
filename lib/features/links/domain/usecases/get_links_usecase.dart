import 'package:network_app/features/links/domain/entities/link_entity.dart';
import 'package:network_app/features/links/domain/repositories/link_repository.dart';

/// Retrieves all monitored links.
class GetLinksUseCase {
  GetLinksUseCase(this._repository);

  final LinkRepository _repository;

  Future<List<LinkEntity>> call() => _repository.getLinks();
}
