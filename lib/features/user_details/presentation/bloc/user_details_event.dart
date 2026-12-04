import 'package:equatable/equatable.dart';

import '../../../../models/auth_user.dart';

sealed class UserDetailsEvent extends Equatable {
  const UserDetailsEvent();

  @override
  List<Object?> get props => [];
}

final class UserDetailsLoaded extends UserDetailsEvent {
  const UserDetailsLoaded(this.authUser);

  final AuthUser authUser;

  @override
  List<Object?> get props => [authUser];
}

final class UserDetailsSubmitted extends UserDetailsEvent {
  const UserDetailsSubmitted({
    required this.googleUid,
    required this.name,
    required this.email,
    required this.phone,
    this.organization,
    this.designation,
  });

  final String googleUid;
  final String name;
  final String email;
  final String phone;
  final String? organization;
  final String? designation;

  @override
  List<Object?> get props => [
        googleUid,
        name,
        email,
        phone,
        organization,
        designation,
      ];
}
