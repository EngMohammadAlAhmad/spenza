import 'package:spenza/features/search/domain/repositories/search_repository.dart';

class ClearRecentSearchesUseCase {
  final SearchRepository repository;

  ClearRecentSearchesUseCase({required this.repository});

  Future<void> call() async {
    await repository.clearRecentSearches();
  }
}
