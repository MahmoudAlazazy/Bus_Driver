import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.email,
    required super.name,
    super.phone,
    super.role,
    super.status,
    super.driverStatus,
    super.avatarUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] as String,
    email: (json['email'] as String?) ?? '',
    name: (json['full_name'] as String?) ?? (json['name'] as String?) ?? '',
    phone: (json['phone'] as String?) ?? '',
    role: (json['role'] as String?) ?? 'driver',
    status: (json['status'] as String?) ?? 'active',
    driverStatus: json['driver_status'] as String?,
    avatarUrl: json['avatar_url'] as String?,
  );
}
