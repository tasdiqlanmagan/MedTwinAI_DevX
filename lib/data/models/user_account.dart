// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'dart:convert';

class UserAccount {
  final String fullName;
  final String phoneOrEmail;
  final bool isDemo;
  final DateTime createdAt;

  const UserAccount({
    required this.fullName,
    required this.phoneOrEmail,
    required this.isDemo,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'phoneOrEmail': phoneOrEmail,
      'isDemo': isDemo,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      fullName: json['fullName'] as String? ?? '',
      phoneOrEmail: json['phoneOrEmail'] as String? ?? '',
      isDemo: json['isDemo'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory UserAccount.fromJsonString(String jsonString) {
    return UserAccount.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
  }
}
