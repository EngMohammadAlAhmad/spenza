import 'package:spenza/features/search/domain/repositories/search_repository.dart';

class AddRecentSearchUseCase {
  final SearchRepository repository;

  AddRecentSearchUseCase({required this.repository});

  Future<void> call(String query) async {
    await repository.addRecentSearch(query);
  }
}
