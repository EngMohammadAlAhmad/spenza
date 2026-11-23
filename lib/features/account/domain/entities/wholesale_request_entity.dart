import 'package:equatable/equatable.dart';

class WholesaleRequestEntity extends Equatable {
  final int id;
  final String companyName;
  final String? storeName;
  final String industry;
  final String city;
  final String contactNumber;
  final String? notes;
  final String document;
  final String status;
  final String statusLabel;
  final bool isPending;
  final String? grantedTier;
  final String? grantedTierLabel;
  final String? rejectionReason;
  final String? reviewedAt;
  final String? reviewedBy;
  final String createdAt;

  const WholesaleRequestEntity({
    required this.id,
    required this.companyName,
    this.storeName,
    required this.industry,
    required this.city,
    required this.contactNumber,
    this.notes,
    required this.document,
    required this.status,
    required this.statusLabel,
    required this.isPending,
    this.grantedTier,
    this.grantedTierLabel,
    this.rejectionReason,
    this.reviewedAt,
    this.reviewedBy,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        companyName,
        storeName,
        industry,
        city,
        contactNumber,
        notes,
        document,
        status,
        statusLabel,
        isPending,
        grantedTier,
        grantedTierLabel,
        rejectionReason,
        reviewedAt,
        reviewedBy,
        createdAt,
      ];
}

class PriceTierEntity extends Equatable {
  final String value;
  final String label;

  const PriceTierEntity({
    required this.value,
    required this.label,
  });

  @override
  List<Object?> get props => [value, label];
}

class WholesaleResponseDataEntity extends Equatable {
  final PriceTierEntity? priceTier;
  final bool canApply;
  final WholesaleRequestEntity? request;
  final List<WholesaleRequestEntity> history;

  const WholesaleResponseDataEntity({
    this.priceTier,
    required this.canApply,
    this.request,
    this.history = const [],
  });

  @override
  List<Object?> get props => [priceTier, canApply, request, history];
}
