import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/validators.dart';
import '../../../../models/user_model.dart';
import '../../domain/repositories/user_repository.dart';
import 'user_details_event.dart';
import 'user_details_state.dart';

/// Manages user profile pre-filling, validation, and SQLite persistence.
class UserDetailsBloc extends Bloc<UserDetailsEvent, UserDetailsState> {
  UserDetailsBloc({required UserRepository userRepository})
      : _userRepository = userRepository,
        super(const UserDetailsState()) {
    on<UserDetailsLoaded>(_onLoaded);
    on<UserDetailsSubmitted>(_onSubmitted);
  }

  final UserRepository _userRepository;

  Future<void> _onLoaded(
    UserDetailsLoaded event,
    Emitter<UserDetailsState> emit,
  ) async {
    emit(state.copyWith(status: UserDetailsStatus.loading));
    try {
      final existing =
          await _userRepository.getByGoogleUid(event.authUser.uid);
      emit(
        state.copyWith(
          status: UserDetailsStatus.ready,
          user: existing,
          prefilledName: existing?.name ?? event.authUser.displayName ?? '',
          prefilledEmail: existing?.email ?? event.authUser.email,
          fieldErrors: const {},
        ),
      );
    } on DatabaseFailure catch (e) {
      emit(state.copyWith(
        status: UserDetailsStatus.failure,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: UserDetailsStatus.failure,
        errorMessage: 'Unable to load saved user details.',
      ));
    }
  }

  Future<void> _onSubmitted(
    UserDetailsSubmitted event,
    Emitter<UserDetailsState> emit,
  ) async {
    final errors = <String, String>{};

    final nameError = Validators.validateName(event.name);
    if (nameError != null) errors['name'] = nameError;

    final emailError = Validators.validateEmail(event.email);
    if (emailError != null) errors['email'] = emailError;

    final phoneError = Validators.validatePhone(event.phone);
    if (phoneError != null) errors['phone'] = phoneError;

    final orgError = Validators.validateOptionalText(
      event.organization,
      fieldLabel: 'Organization',
    );
    if (orgError != null) errors['organization'] = orgError;

    final roleError = Validators.validateOptionalText(
      event.designation,
      fieldLabel: 'Role / Designation',
    );
    if (roleError != null) errors['designation'] = roleError;

    if (errors.isNotEmpty) {
      emit(state.copyWith(
        status: UserDetailsStatus.validationError,
        fieldErrors: errors,
        errorMessage: 'Please correct the highlighted fields.',
      ));
      return;
    }

    emit(state.copyWith(
      status: UserDetailsStatus.saving,
      fieldErrors: const {},
    ));

    try {
      final now = DateTime.now().toUtc();
      final saved = await _userRepository.saveUserDetails(
        UserModel(
          id: state.user?.id,
          googleUid: event.googleUid,
          name: event.name.trim(),
          email: event.email.trim(),
          phone: event.phone.trim(),
          organization: event.organization?.trim(),
          designation: event.designation?.trim(),
          createdAt: state.user?.createdAt ?? now,
          updatedAt: now,
        ),
      );

      emit(state.copyWith(
        status: UserDetailsStatus.saved,
        user: saved,
        prefilledName: saved.name,
        prefilledEmail: saved.email,
        fieldErrors: const {},
      ));
    } on DatabaseFailure catch (e) {
      emit(state.copyWith(
        status: UserDetailsStatus.failure,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: UserDetailsStatus.failure,
        errorMessage: 'Could not save user profile.',
      ));
    }
  }
}
