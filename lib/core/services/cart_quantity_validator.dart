import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:spenza/core/widgets/snackbar_service.dart';
import 'package:spenza/features/cart/domain/entities/cart_item_entity.dart';

enum CartQuantityValidationStatus {
  allowed,
  reachedMax,
  exceedsMax,
}

class CartQuantityValidationResult {
  final CartQuantityValidationStatus status;
  final int existingInCartQuantity;
  final int requestedQuantity;
  final int maxAllowedQuantity;
  final String unitTitle;

  const CartQuantityValidationResult({
    required this.status,
    required this.existingInCartQuantity,
    required this.requestedQuantity,
    required this.maxAllowedQuantity,
    this.unitTitle = '',
  });

  bool get isAllowed => status == CartQuantityValidationStatus.allowed;
  bool get isNotAllowed => !isAllowed;

  int get allowedQuantityToAdd {
    final remaining = maxAllowedQuantity - existingInCartQuantity;
    return remaining > 0 ? remaining : 0;
  }

  /// Returns the localized error message describing the limit error.
  String getLocalizedMessage([String? customUnitTitle]) {
    final effectiveUnitTitle = (customUnitTitle != null && customUnitTitle.isNotEmpty)
        ? customUnitTitle
        : (unitTitle.isNotEmpty ? unitTitle : 'piece_unit'.tr());

    if (status == CartQuantityValidationStatus.reachedMax) {
      if (existingInCartQuantity > 0) {
        return 'max_qty_reached_in_cart_with_qty'.tr(
          args: ['$existingInCartQuantity', effectiveUnitTitle],
        );
      } else {
        return 'max_qty_reached_in_cart'.tr();
      }
    }

    if (status == CartQuantityValidationStatus.exceedsMax) {
      if (existingInCartQuantity > 0) {
        return 'max_qty_exceeded_in_cart'.tr(
          args: [
            '$existingInCartQuantity',
            effectiveUnitTitle,
            '$requestedQuantity',
            '$maxAllowedQuantity',
          ],
        );
      } else {
        return 'max_qty_exceeded_single'.tr(
          args: [
            '$requestedQuantity',
            effectiveUnitTitle,
            '$maxAllowedQuantity',
          ],
        );
      }
    }

    return '';
  }

  /// Helper method to show warning snackbar if validation failed.
  bool showWarningIfNeeded(BuildContext context, {String? customUnitTitle}) {
    if (isNotAllowed) {
      SnackbarService.showWarning(
        context,
        message: getLocalizedMessage(customUnitTitle),
      );
      return true;
    }
    return false;
  }
}

class CartQuantityValidator {
  CartQuantityValidator._();

  /// Validates whether adding [quantityToAdd] of a product to [cartItems]
  /// respects the [maxAllowedQuantity].
  static CartQuantityValidationResult validate({
    required List<CartItemEntity> cartItems,
    required int productId,
    required int unitId,
    int? variantId,
    required int quantityToAdd,
    required int? maxAllowedQuantity,
    String unitTitle = '',
  }) {
    if (maxAllowedQuantity == null || maxAllowedQuantity <= 0) {
      return CartQuantityValidationResult(
        status: CartQuantityValidationStatus.allowed,
        existingInCartQuantity: 0,
        requestedQuantity: quantityToAdd,
        maxAllowedQuantity: 0,
        unitTitle: unitTitle,
      );
    }

    int existingQty = 0;
    for (final item in cartItems) {
      if (item.productId == productId &&
          item.unitId == unitId &&
          (variantId == null || item.variantId == variantId)) {
        existingQty += item.quantity;
      }
    }

    final totalQty = existingQty + quantityToAdd;

    if (existingQty >= maxAllowedQuantity) {
      return CartQuantityValidationResult(
        status: CartQuantityValidationStatus.reachedMax,
        existingInCartQuantity: existingQty,
        requestedQuantity: quantityToAdd,
        maxAllowedQuantity: maxAllowedQuantity,
        unitTitle: unitTitle,
      );
    }

    if (totalQty > maxAllowedQuantity) {
      return CartQuantityValidationResult(
        status: CartQuantityValidationStatus.exceedsMax,
        existingInCartQuantity: existingQty,
        requestedQuantity: quantityToAdd,
        maxAllowedQuantity: maxAllowedQuantity,
        unitTitle: unitTitle,
      );
    }

    return CartQuantityValidationResult(
      status: CartQuantityValidationStatus.allowed,
      existingInCartQuantity: existingQty,
      requestedQuantity: quantityToAdd,
      maxAllowedQuantity: maxAllowedQuantity,
      unitTitle: unitTitle,
    );
  }
}
