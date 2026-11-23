import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spenza/core/enums/request_state.dart';
import 'package:spenza/features/account/domain/entities/wholesale_request_entity.dart';
import 'package:spenza/features/account/domain/usecases/get_wholesale_request_use_case.dart';
import 'package:spenza/features/account/domain/usecases/submit_wholesale_request_use_case.dart';
import 'package:spenza/features/account/presentation/blocs/wholesale_bloc/wholesale_event.dart';
import 'package:spenza/features/account/presentation/blocs/wholesale_bloc/wholesale_state.dart';

class WholesaleBloc extends Bloc<WholesaleEvent, WholesaleState> {
  final GetWholesaleRequestUseCase getWholesaleRequestUseCase;
  final SubmitWholesaleRequestUseCase submitWholesaleRequestUseCase;

  WholesaleBloc({
    required this.getWholesaleRequestUseCase,
    required this.submitWholesaleRequestUseCase,
  }) : super(const WholesaleState()) {
    on<GetWholesaleRequestEvent>(_onGetWholesaleRequest);
    on<SubmitWholesaleRequestEvent>(_onSubmitWholesaleRequest);
  }

  Future<void> _onGetWholesaleRequest(
    GetWholesaleRequestEvent event,
    Emitter<WholesaleState> emit,
  ) async {
    if (!event.isRefresh &&
        state.getStatus == RequestStatus.success &&
        state.wholesaleData != null) {
      return;
    }

    emit(state.copyWith(getStatus: RequestStatus.loading));

    final result = await getWholesaleRequestUseCase();

    result.fold(
      (failure) => emit(state.copyWith(
        getStatus: RequestStatus.error,
        getFailure: failure,
      )),
      (data) => emit(state.copyWith(
        getStatus: RequestStatus.success,
        wholesaleData: data,
      )),
    );
  }

  Future<void> _onSubmitWholesaleRequest(
    SubmitWholesaleRequestEvent event,
    Emitter<WholesaleState> emit,
  ) async {
    emit(state.copyWith(
      submitStatus: RequestStatus.loading,
      submitFailure: null,
    ));

    final result = await submitWholesaleRequestUseCase(event.params);

    result.fold(
      (failure) => emit(state.copyWith(
        submitStatus: RequestStatus.error,
        submitFailure: failure,
      )),
      (request) {
        final currentData = state.wholesaleData;
        final updatedData = WholesaleResponseDataEntity(
          canApply: false,
          priceTier: currentData?.priceTier,
          request: request,
          history: currentData?.history ?? [],
        );

        emit(state.copyWith(
          submitStatus: RequestStatus.success,
          submittedRequest: request,
          wholesaleData: updatedData,
        ));
      },
    );
  }
}
