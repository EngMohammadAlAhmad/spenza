import 'package:spenza/features/account/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    super.email,
    required super.phoneNumber,
    super.phoneVerified,
    required super.roleLabel,
    required super.priceTierLabel,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> userMap = json;
    if (json['data'] is Map<String, dynamic>) {
      final dataMap = json['data'] as Map<String, dynamic>;
      if (dataMap['user'] is Map<String, dynamic>) {
        userMap = dataMap['user'] as Map<String, dynamic>;
      } else {
        userMap = dataMap;
      }
    } else if (json['user'] is Map<String, dynamic>) {
      userMap = json['user'] as Map<String, dynamic>;
    }

    final rawPhone = userMap['phone_number'] ??
        userMap['phoneNumber'] ??
        userMap['phone'] ??
        userMap['mobile'] ??
        userMap['mobile_number'] ??
        userMap['contact_number'] ??
        '';

    final rawVerified = userMap['phone_verified'] ??
        userMap['phoneVerified'] ??
        userMap['is_phone_verified'] ??
        userMap['is_verified'] ??
        userMap['verified'] ??
        false;

    return UserModel(
      id: userMap['id'] is int
          ? userMap['id'] as int
          : int.tryParse(userMap['id']?.toString() ?? '') ?? 0,
      name: userMap['name'] as String? ?? userMap['full_name'] as String? ?? '',
      email: userMap['email'] as String?,
      phoneNumber: rawPhone.toString(),
      phoneVerified: rawVerified == true ||
          rawVerified == 1 ||
          rawVerified.toString() == 'true',
      roleLabel: userMap['role'] is Map
          ? (userMap['role']['label'] as String? ?? '')
          : (userMap['role'] as String? ?? ''),
      priceTierLabel: userMap['price_tier'] is Map
          ? (userMap['price_tier']['label'] as String? ?? '')
          : (userMap['price_tier'] as String? ?? ''),
    );
  }
}
