enum AccountRole { petani, penyuluh }

enum AccountStatus { active, pending, inactive }

class AccountProfile {
  const AccountProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.status,
    required this.region,
    this.institution,
    this.landArea,
  });

  final String uid;
  final String name;
  final String email;
  final String phone;
  final AccountRole role;
  final AccountStatus status;
  final String region;
  final String? institution;
  final String? landArea;

  factory AccountProfile.fromMap(String uid, Map<String, dynamic> map) {
    return AccountProfile(
      uid: uid,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      role: map['role'] == 'penyuluh'
          ? AccountRole.penyuluh
          : AccountRole.petani,
      status: switch (map['accountStatus']) {
        'pending' => AccountStatus.pending,
        'inactive' => AccountStatus.inactive,
        _ => AccountStatus.active,
      },
      region: map['region'] as String? ?? '',
      institution: map['institution'] as String?,
      landArea: map['landArea'] as String?,
    );
  }
}
