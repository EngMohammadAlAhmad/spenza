import 'package:equatable/equatable.dart';
import 'package:spenza/features/account/data/models/wholesale_request_model.dart';

abstract class WholesaleEvent extends Equatable {
  const WholesaleEvent();

  @override
  List<Object?> get props => [];
}

class GetWholesaleRequestEvent extends WholesaleEvent {
  final bool isRefresh;

  const GetWholesaleRequestEvent({this.isRefresh = false});

  @override
  List<Object?> get props => [isRefresh];
}

class SubmitWholesaleRequestEvent extends WholesaleEvent {
  final SubmitWholesaleRequestParams params;

  const SubmitWholesaleRequestEvent({required this.params});

  @override
  List<Object?> get props => [params];
}
