import 'package:spenza/features/search/domain/repositories/search_repository.dart';

class RemoveRecentSearchUseCase {
  final SearchRepository repository;

  RemoveRecentSearchUseCase({required this.repository});

  Future<void> call(String query) async {
    await repository.removeRecentSearch(query);
  }
}
