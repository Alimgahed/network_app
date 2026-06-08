import 'package:network_app/features/links/domain/entities/link_details_entity.dart';
import 'package:network_app/features/links/domain/repositories/link_repository.dart';

/// Retrieves detailed information for a single link.
class GetLinkDetailsUseCase {
  GetLinkDetailsUseCase(this._repository);

  final LinkRepository _repository;

  Future<LinkDetailsEntity?> call(int id) => _repository.getLinkDetails(id);
}
