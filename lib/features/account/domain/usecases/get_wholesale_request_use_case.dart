import 'package:dartz/dartz.dart';
import 'package:spenza/core/errors/failure.dart';
import 'package:spenza/features/account/domain/entities/wholesale_request_entity.dart';
import 'package:spenza/features/account/domain/repositories/account_repository.dart';

class GetWholesaleRequestUseCase {
  final AccountRepository repository;

  GetWholesaleRequestUseCase({required this.repository});

  Future<Either<Failure, WholesaleResponseDataEntity>> call() async {
    return await repository.getWholesaleRequest();
  }
}
