class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.address = '',
    this.isPhoneVerified = true,
  });

  final String id;
  final String name;
  final String phoneNumber;
  final String address;
  final bool isPhoneVerified;
}
