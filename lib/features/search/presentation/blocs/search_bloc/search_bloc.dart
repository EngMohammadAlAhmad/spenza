import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:spenza/core/enums/request_state.dart';
import 'package:spenza/core/utils/base_state.dart';
import 'package:spenza/features/search/domain/entities/search_params.dart';
import 'package:spenza/features/search/domain/entities/search_result_entity.dart';
import 'package:spenza/features/search/domain/usecases/search_products_use_case.dart';
import 'package:spenza/features/search/domain/usecases/get_recent_searches_use_case.dart';
import 'package:spenza/features/search/domain/usecases/add_recent_search_use_case.dart';
import 'package:spenza/features/search/domain/usecases/remove_recent_search_use_case.dart';
import 'package:spenza/features/search/domain/usecases/clear_recent_searches_use_case.dart';
import 'package:spenza/core/shared/entities/product_entity.dart';

part 'search_event.dart';

class SearchBloc extends Bloc<SearchEvent, BaseState<SearchResultEntity>> {
  final SearchProductsUseCase searchProductsUseCase;
  final GetRecentSearchesUseCase getRecentSearchesUseCase;
  final AddRecentSearchUseCase addRecentSearchUseCase;
  final RemoveRecentSearchUseCase removeRecentSearchUseCase;
  final ClearRecentSearchesUseCase clearRecentSearchesUseCase;

  String? _lastQuery;
  int? _lastCategoryId;
  int? _lastBrandId;
  String? _lastSort;
  double? _lastMinPrice;
  double? _lastMaxPrice;
  int? _lastInStock;

  SearchBloc({
    required this.searchProductsUseCase,
    required this.getRecentSearchesUseCase,
    required this.addRecentSearchUseCase,
    required this.removeRecentSearchUseCase,
    required this.clearRecentSearchesUseCase,
  }) : super(const BaseState<SearchResultEntity>()) {
    on<PerformSearchEvent>(
      _onPerformSearch,
      transformer: restartable(),
    );
    on<LoadMoreSearchEvent>(
      _onLoadMore,
      transformer: droppable(),
    );
    on<AddRecentSearchEvent>(_onAddRecentSearch);
    on<RemoveRecentSearchEvent>(_onRemoveRecentSearch);
    on<ClearRecentSearchesEvent>(_onClearRecentSearches);
  }

  List<String> getRecentSearches() {
    return getRecentSearchesUseCase.call();
  }

  Future<void> _onPerformSearch(
    PerformSearchEvent event,
    Emitter<BaseState<SearchResultEntity>> emit,
  ) async {
    if (event.q != null && event.q!.trim().isNotEmpty) {
      await addRecentSearchUseCase.call(event.q!);
    }

    _lastQuery = event.q;
    _lastCategoryId = event.categoryId;
    _lastBrandId = event.brandId;
    _lastSort = event.sort;
    _lastMinPrice = event.minPrice;
    _lastMaxPrice = event.maxPrice;
    _lastInStock = event.inStock;

    emit(const BaseState<SearchResultEntity>(requestStatus: RequestStatus.loading));

    final result = await searchProductsUseCase.call(SearchParams(
      q: event.q,
      categoryId: event.categoryId,
      brandId: event.brandId,
      sort: event.sort,
      minPrice: event.minPrice,
      maxPrice: event.maxPrice,
      inStock: event.inStock,
      page: 1,
      perPage: 20,
    ));

    result.fold(
      (failure) => emit(state.copyWith(
        requestStatus: RequestStatus.error,
        failure: failure,
      )),
      (searchResult) => emit(state.copyWith(
        requestStatus: RequestStatus.success,
        data: searchResult,
        currentPage: 2,
        hasReachedMax: 1 >= searchResult.lastPage,
      )),
    );
  }

  Future<void> _onLoadMore(
    LoadMoreSearchEvent event,
    Emitter<BaseState<SearchResultEntity>> emit,
  ) async {
    if (state.hasReachedMax == true ||
        state.requestStatus == RequestStatus.loading ||
        (_lastQuery == null &&
            _lastCategoryId == null &&
            _lastBrandId == null &&
            _lastMinPrice == null &&
            _lastMaxPrice == null &&
            _lastInStock == null)) return;

    emit(state.copyWith(requestStatus: RequestStatus.loading));

    final result = await searchProductsUseCase.call(SearchParams(
      q: _lastQuery,
      categoryId: _lastCategoryId,
      brandId: _lastBrandId,
      sort: _lastSort,
      minPrice: _lastMinPrice,
      maxPrice: _lastMaxPrice,
      inStock: _lastInStock,
      page: state.currentPage,
      perPage: 20,
    ));

    result.fold(
      (failure) => emit(state.copyWith(
        requestStatus: RequestStatus.error,
        failure: failure,
      )),
      (searchResult) {
        final List<ProductEntity> updatedProducts =
            List.of(state.data?.products ?? [])..addAll(searchResult.products);

        final updatedResult = SearchResultEntity(
          products: updatedProducts,
          currentPage: searchResult.currentPage,
          lastPage: searchResult.lastPage,
          total: searchResult.total,
        );

        emit(state.copyWith(
          requestStatus: RequestStatus.success,
          data: updatedResult,
          currentPage: state.currentPage + 1,
          hasReachedMax: state.currentPage >= searchResult.lastPage,
        ));
      },
    );
  }

  Future<void> _onAddRecentSearch(
    AddRecentSearchEvent event,
    Emitter<BaseState<SearchResultEntity>> emit,
  ) async {
    await addRecentSearchUseCase.call(event.query);
    emit(state.copyWith());
  }

  Future<void> _onRemoveRecentSearch(
    RemoveRecentSearchEvent event,
    Emitter<BaseState<SearchResultEntity>> emit,
  ) async {
    await removeRecentSearchUseCase.call(event.query);
    emit(state.copyWith());
  }

  Future<void> _onClearRecentSearches(
    ClearRecentSearchesEvent event,
    Emitter<BaseState<SearchResultEntity>> emit,
  ) async {
    await clearRecentSearchesUseCase.call();
    emit(state.copyWith());
  }
}
