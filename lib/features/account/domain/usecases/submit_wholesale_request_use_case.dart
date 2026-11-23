import 'package:dartz/dartz.dart';
import 'package:spenza/core/errors/failure.dart';
import 'package:spenza/features/account/data/models/wholesale_request_model.dart';
import 'package:spenza/features/account/domain/entities/wholesale_request_entity.dart';
import 'package:spenza/features/account/domain/repositories/account_repository.dart';

class SubmitWholesaleRequestUseCase {
  final AccountRepository repository;

  SubmitWholesaleRequestUseCase({required this.repository});

  Future<Either<Failure, WholesaleRequestEntity>> call(
    SubmitWholesaleRequestParams params,
  ) async {
    return await repository.submitWholesaleRequest(params);
  }
}
