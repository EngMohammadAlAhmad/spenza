import 'package:dartz/dartz.dart';
import 'package:spenza/core/errors/failure.dart';
import 'package:spenza/core/services/recent_search_service.dart';
import 'package:spenza/core/utils/handle_repository_call.dart';
import 'package:spenza/features/search/data/datasource/search_datasource.dart';
import 'package:spenza/features/search/domain/entities/search_params.dart';
import 'package:spenza/features/search/domain/entities/search_result_entity.dart';
import 'package:spenza/features/search/domain/repositories/search_repository.dart';

class SearchRepositoryImpl implements SearchRepository {
  final SearchDatasource datasource;
  final RecentSearchService recentSearchService;

  SearchRepositoryImpl({
    required this.datasource,
    required this.recentSearchService,
  });

  @override
  Future<Either<Failure, SearchResultEntity>> searchProducts(SearchParams params) async {
    return await handleRepositoryCall(() => datasource.searchProducts(params));
  }

  @override
  List<String> getRecentSearches() {
    return recentSearchService.getRecentSearches();
  }

  @override
  Future<void> addRecentSearch(String query) async {
    await recentSearchService.addSearchQuery(query);
  }

  @override
  Future<void> removeRecentSearch(String query) async {
    await recentSearchService.removeSearchQuery(query);
  }

  @override
  Future<void> clearRecentSearches() async {
    await recentSearchService.clearRecentSearches();
  }
}
