import 'package:equatable/equatable.dart';
import 'package:spenza/core/enums/request_state.dart';
import 'package:spenza/core/errors/failure.dart';
import 'package:spenza/features/account/domain/entities/wholesale_request_entity.dart';

class WholesaleState extends Equatable {
  final RequestStatus getStatus;
  final Failure? getFailure;
  final WholesaleResponseDataEntity? wholesaleData;

  final RequestStatus submitStatus;
  final Failure? submitFailure;
  final WholesaleRequestEntity? submittedRequest;

  const WholesaleState({
    this.getStatus = RequestStatus.init,
    this.getFailure,
    this.wholesaleData,
    this.submitStatus = RequestStatus.init,
    this.submitFailure,
    this.submittedRequest,
  });

  WholesaleState copyWith({
    RequestStatus? getStatus,
    Failure? getFailure,
    WholesaleResponseDataEntity? wholesaleData,
    RequestStatus? submitStatus,
    Failure? submitFailure,
    WholesaleRequestEntity? submittedRequest,
  }) {
    return WholesaleState(
      getStatus: getStatus ?? this.getStatus,
      getFailure: getFailure ?? this.getFailure,
      wholesaleData: wholesaleData ?? this.wholesaleData,
      submitStatus: submitStatus ?? this.submitStatus,
      submitFailure: submitFailure ?? this.submitFailure,
      submittedRequest: submittedRequest ?? this.submittedRequest,
    );
  }

  @override
  List<Object?> get props => [
        getStatus,
        getFailure,
        wholesaleData,
        submitStatus,
        submitFailure,
        submittedRequest,
      ];
}
