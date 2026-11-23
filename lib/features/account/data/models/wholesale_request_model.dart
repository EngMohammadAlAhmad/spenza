import 'dart:io';
import 'package:spenza/features/account/domain/entities/wholesale_request_entity.dart';

class WholesaleRequestModel extends WholesaleRequestEntity {
  const WholesaleRequestModel({
    required super.id,
    required super.companyName,
    super.storeName,
    required super.industry,
    required super.city,
    required super.contactNumber,
    super.notes,
    required super.document,
    required super.status,
    required super.statusLabel,
    required super.isPending,
    super.grantedTier,
    super.grantedTierLabel,
    super.rejectionReason,
    super.reviewedAt,
    super.reviewedBy,
    required super.createdAt,
  });

  factory WholesaleRequestModel.fromJson(Map<String, dynamic> json) {
    int parsedId = 0;
    if (json['id'] != null) {
      if (json['id'] is int) {
        parsedId = json['id'];
      } else {
        parsedId = int.tryParse(json['id'].toString()) ?? 0;
      }
    }

    return WholesaleRequestModel(
      id: parsedId,
      companyName: json['company_name'] ?? '',
      storeName: json['store_name'],
      industry: json['industry'] ?? '',
      city: json['city'] ?? '',
      contactNumber: json['contact_number'] ?? '',
      notes: json['notes'],
      document: json['document'] ?? '',
      status: json['status'] ?? 'pending',
      statusLabel: json['status_label'] ?? 'بانتظار المراجعة',
      isPending: json['is_pending'] ?? true,
      grantedTier: json['granted_tier'],
      grantedTierLabel: json['granted_tier_label'],
      rejectionReason: json['rejection_reason'],
      reviewedAt: json['reviewed_at'],
      reviewedBy: json['reviewed_by'],
      createdAt: json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_name': companyName,
      'store_name': storeName,
      'industry': industry,
      'city': city,
      'contact_number': contactNumber,
      'notes': notes,
      'document': document,
      'status': status,
      'status_label': statusLabel,
      'is_pending': isPending,
      'granted_tier': grantedTier,
      'granted_tier_label': grantedTierLabel,
      'rejection_reason': rejectionReason,
      'reviewed_at': reviewedAt,
      'reviewed_by': reviewedBy,
      'created_at': createdAt,
    };
  }
}

class PriceTierModel extends PriceTierEntity {
  const PriceTierModel({
    required super.value,
    required super.label,
  });

  factory PriceTierModel.fromJson(Map<String, dynamic> json) {
    return PriceTierModel(
      value: json['value'] ?? '',
      label: json['label'] ?? '',
    );
  }
}

class WholesaleResponseDataModel extends WholesaleResponseDataEntity {
  const WholesaleResponseDataModel({
    super.priceTier,
    required super.canApply,
    super.request,
    super.history = const [],
  });

  factory WholesaleResponseDataModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> dataMap = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;

    PriceTierModel? priceTier;
    if (dataMap['price_tier'] is Map<String, dynamic>) {
      priceTier = PriceTierModel.fromJson(
          dataMap['price_tier'] as Map<String, dynamic>);
    }

    WholesaleRequestModel? requestModel;
    if (dataMap['request'] is Map<String, dynamic>) {
      requestModel = WholesaleRequestModel.fromJson(
          dataMap['request'] as Map<String, dynamic>);
    }

    List<WholesaleRequestModel> historyList = [];
    if (dataMap['history'] is List) {
      historyList = (dataMap['history'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => WholesaleRequestModel.fromJson(e))
          .toList();
    }

    return WholesaleResponseDataModel(
      priceTier: priceTier,
      canApply: dataMap['can_apply'] ?? true,
      request: requestModel,
      history: historyList,
    );
  }
}

class SubmitWholesaleRequestParams {
  final String companyName;
  final String industry;
  final String city;
  final String contactNumber;
  final String? notes;
  final File document;

  SubmitWholesaleRequestParams({
    required this.companyName,
    required this.industry,
    required this.city,
    required this.contactNumber,
    this.notes,
    required this.document,
  });
}
