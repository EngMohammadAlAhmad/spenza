import 'package:dartz/dartz.dart';
import 'package:spenza/core/errors/failure.dart';
import 'package:spenza/features/cart/domain/entities/cart_item_entity.dart';
import 'package:spenza/features/cart/domain/repositories/cart_repository.dart';

class UpdateCartItemUseCase {
  final CartRepository repository;

  UpdateCartItemUseCase({required this.repository});

  Future<Either<Failure, List<CartItemEntity>>> call({
    required int oldProductId,
    required int oldUnitId,
    required CartItemEntity newItem,
  }) {
    return repository.updateCartItem(
      oldProductId: oldProductId,
      oldUnitId: oldUnitId,
      newItem: newItem,
    );
  }
}
