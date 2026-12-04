import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/services/device_info_service.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../models/feedback_model.dart';
import '../../domain/repositories/feedback_repository.dart';
import 'feedback_event.dart';
import 'feedback_state.dart';

/// Manages bug description draft preservation, validation, and submission.
class FeedbackBloc extends Bloc<FeedbackEvent, FeedbackState> {
  FeedbackBloc({
    required FeedbackRepository feedbackRepository,
    required DeviceInfoService deviceInfoService,
    Uuid? uuid,
  })  : _feedbackRepository = feedbackRepository,
        _deviceInfoService = deviceInfoService,
        _uuid = uuid ?? const Uuid(),
        super(const FeedbackState()) {
    on<FeedbackInitialized>(_onInitialized);
    on<FeedbackDraftUpdated>(_onDraftUpdated);
    on<FeedbackValidatedForMedia>(_onValidatedForMedia);
    on<FeedbackSubmitted>(_onSubmitted);
    on<FeedbackResetRequested>(_onResetRequested);
  }

  final FeedbackRepository _feedbackRepository;
  final DeviceInfoService _deviceInfoService;
  final Uuid _uuid;

  Future<void> _onInitialized(
    FeedbackInitialized event,
    Emitter<FeedbackState> emit,
  ) async {
    if (state.deviceInfo != DeviceInfoModel.empty &&
        state.status != FeedbackStatus.initial) {
      return;
    }
    emit(state.copyWith(status: FeedbackStatus.loadingDeviceInfo));
    final info = await _deviceInfoService.getDeviceInfo();
    emit(state.copyWith(
      status: FeedbackStatus.editing,
      deviceInfo: info,
    ));
  }

  void _onDraftUpdated(
    FeedbackDraftUpdated event,
    Emitter<FeedbackState> emit,
  ) {
    final updatedDraft = state.draft.copyWith(
      category: event.category,
      title: event.title,
      description: event.description,
      severity: event.severity,
      reproducibility: event.reproducibility,
      expectedResult: event.expectedResult,
      actualResult: event.actualResult,
      reproductionSteps: event.reproductionSteps,
    );

    final updatedErrors = Map<String, String>.from(state.fieldErrors);
    if (event.title != null) updatedErrors.remove('title');
    if (event.description != null) updatedErrors.remove('description');

    emit(state.copyWith(
      status: FeedbackStatus.editing,
      draft: updatedDraft,
      fieldErrors: updatedErrors,
    ));
  }

  Map<String, String> _validateDraft(FeedbackDraft draft) {
    final errors = <String, String>{};
    final titleError = Validators.validateBugTitle(draft.title);
    if (titleError != null) errors['title'] = titleError;

    final descError = Validators.validateBugDescription(draft.description);
    if (descError != null) errors['description'] = descError;
    return errors;
  }

  void _onValidatedForMedia(
    FeedbackValidatedForMedia event,
    Emitter<FeedbackState> emit,
  ) {
    final errors = _validateDraft(state.draft);
    if (errors.isNotEmpty) {
      emit(state.copyWith(
        status: FeedbackStatus.validationError,
        fieldErrors: errors,
        errorMessage: 'Please complete the required bug report fields.',
      ));
      return;
    }
    emit(state.copyWith(
      status: FeedbackStatus.readyForMedia,
      fieldErrors: const {},
    ));
  }

  Future<void> _onSubmitted(
    FeedbackSubmitted event,
    Emitter<FeedbackState> emit,
  ) async {
    // Prevent duplicate submission if already in progress.
    if (state.status == FeedbackStatus.submitting) return;

    final userId = event.user.id;
    if (userId == null) {
      emit(state.copyWith(
        status: FeedbackStatus.failure,
        errorMessage: 'User details must be saved before submitting feedback.',
      ));
      return;
    }

    final errors = _validateDraft(state.draft);
    if (errors.isNotEmpty) {
      emit(state.copyWith(
        status: FeedbackStatus.validationError,
        fieldErrors: errors,
        errorMessage: 'Required bug details are incomplete.',
      ));
      return;
    }

    emit(state.copyWith(status: FeedbackStatus.submitting));

    try {
      final now = DateTime.now().toUtc();
      final uid = Formatters.buildFeedbackUid(_uuid.v4());
      final feedback = FeedbackModel(
        feedbackUid: uid,
        userId: userId,
        title: state.draft.title.trim(),
        category: state.draft.category,
        description: state.draft.description.trim(),
        severity: state.draft.severity,
        reproducibility: state.draft.reproducibility,
        expectedResult: state.draft.expectedResult.trim(),
        actualResult: state.draft.actualResult.trim(),
        reproductionSteps: state.draft.reproductionSteps.trim(),
        deviceModel: state.deviceInfo.deviceModel,
        operatingSystem: state.deviceInfo.operatingSystem,
        osVersion: state.deviceInfo.osVersion,
        appVersion: state.deviceInfo.appVersion,
        createdAt: now,
        updatedAt: now,
      );

      final bundle = await _feedbackRepository.submitFeedback(
        feedback: feedback,
        attachments: event.attachments,
      );

      emit(state.copyWith(
        status: FeedbackStatus.submitted,
        submittedBundle: bundle,
        fieldErrors: const {},
      ));
    } on DatabaseFailure catch (e) {
      emit(state.copyWith(
        status: FeedbackStatus.failure,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: FeedbackStatus.failure,
        errorMessage: 'Failed to submit feedback. Please try again.',
      ));
    }
  }

  Future<void> _onResetRequested(
    FeedbackResetRequested event,
    Emitter<FeedbackState> emit,
  ) async {
    final info = state.deviceInfo == DeviceInfoModel.empty
        ? await _deviceInfoService.getDeviceInfo()
        : state.deviceInfo;
    emit(FeedbackState(
      status: FeedbackStatus.editing,
      draft: const FeedbackDraft(),
      deviceInfo: info,
    ));
  }
}
