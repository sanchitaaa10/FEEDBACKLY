import 'package:equatable/equatable.dart';

/// User profile and contact metadata persisted in SQLite.
class UserModel extends Equatable {
  const UserModel({
    this.id,
    required this.googleUid,
    required this.name,
    required this.email,
    required this.phone,
    this.organization,
    this.designation,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String googleUid;
  final String name;
  final String email;
  final String phone;
  final String? organization;
  final String? designation;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel copyWith({
    int? id,
    String? googleUid,
    String? name,
    String? email,
    String? phone,
    String? organization,
    String? designation,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      googleUid: googleUid ?? this.googleUid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      organization: organization ?? this.organization,
      designation: designation ?? this.designation,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        googleUid,
        name,
        email,
        phone,
        organization,
        designation,
        createdAt,
        updatedAt,
      ];
}
