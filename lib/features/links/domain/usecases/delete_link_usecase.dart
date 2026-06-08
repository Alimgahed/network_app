import 'package:network_app/features/links/domain/repositories/link_repository.dart';

/// Deletes a monitored link by ID.
class DeleteLinkUseCase {
  DeleteLinkUseCase(this._repository);

  final LinkRepository _repository;

  Future<void> call(int id) => _repository.deleteLink(id);
}
