import 'package:equatable/equatable.dart';

import '../../../../models/user_model.dart';

enum UserDetailsStatus {
  initial,
  loading,
  ready,
  validationError,
  saving,
  saved,
  failure,
}

class UserDetailsState extends Equatable {
  const UserDetailsState({
    this.status = UserDetailsStatus.initial,
    this.user,
    this.prefilledName = '',
    this.prefilledEmail = '',
    this.fieldErrors = const {},
    this.errorMessage,
  });

  final UserDetailsStatus status;
  final UserModel? user;
  final String prefilledName;
  final String prefilledEmail;
  final Map<String, String> fieldErrors;
  final String? errorMessage;

  UserDetailsState copyWith({
    UserDetailsStatus? status,
    UserModel? user,
    String? prefilledName,
    String? prefilledEmail,
    Map<String, String>? fieldErrors,
    String? errorMessage,
  }) {
    return UserDetailsState(
      status: status ?? this.status,
      user: user ?? this.user,
      prefilledName: prefilledName ?? this.prefilledName,
      prefilledEmail: prefilledEmail ?? this.prefilledEmail,
      fieldErrors: fieldErrors ?? this.fieldErrors,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        user,
        prefilledName,
        prefilledEmail,
        fieldErrors,
        errorMessage,
      ];
}
