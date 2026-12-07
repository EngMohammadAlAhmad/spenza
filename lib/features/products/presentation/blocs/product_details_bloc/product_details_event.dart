part of 'product_details_bloc.dart';

sealed class ProductDetailsEvent extends Equatable {
  const ProductDetailsEvent();

  @override
  List<Object?> get props => [];
}

class GetProductDetailsEvent extends ProductDetailsEvent {
  final int productId;
  final int? initialUnitId;
  final int? initialVariantId;
  final int? initialQuantity;

  const GetProductDetailsEvent({
    required this.productId,
    this.initialUnitId,
    this.initialVariantId,
    this.initialQuantity,
  });

  @override
  List<Object?> get props => [
        productId,
        initialUnitId,
        initialVariantId,
        initialQuantity,
      ];
}

class SelectUnitEvent extends ProductDetailsEvent {
  final int unitId;
  const SelectUnitEvent(this.unitId);

  @override
  List<Object?> get props => [unitId];
}

class SelectVariantOptionEvent extends ProductDetailsEvent {
  final int attributeId;
  final int valueId;
  const SelectVariantOptionEvent({required this.attributeId, required this.valueId});

  @override
  List<Object?> get props => [attributeId, valueId];
}

class UpdateQuantityEvent extends ProductDetailsEvent {
  final int delta;
  final int? maxQuantity;

  const UpdateQuantityEvent(this.delta, {this.maxQuantity});

  @override
  List<Object?> get props => [delta, maxQuantity];
}
