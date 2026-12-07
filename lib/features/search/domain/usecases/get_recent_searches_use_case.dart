import 'package:spenza/features/search/domain/repositories/search_repository.dart';

class GetRecentSearchesUseCase {
  final SearchRepository repository;

  GetRecentSearchesUseCase({required this.repository});

  List<String> call() {
    return repository.getRecentSearches();
  }
}
