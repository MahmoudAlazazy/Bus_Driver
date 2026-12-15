class UserEntity {
  const UserEntity({
    required this.id,
    required this.email,
    required this.name,
    this.phone = '',
    this.role = 'driver',
    this.status = 'active',
    this.driverStatus,
    this.avatarUrl,
  });

  final String id;
  final String email;
  final String name;
  final String phone;
  final String role;

  /// The account state the server reports: active or suspended.
  final String status;

  /// approved, pending or rejected for a driver account.
  final String? driverStatus;
  final String? avatarUrl;

  bool get isApprovedDriver => driverStatus == 'approved';
  bool get isSuspended => status == 'suspended';
}
