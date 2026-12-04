import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/media_repository.dart';
import 'media_event.dart';
import 'media_state.dart';

/// Manages screenshot and video attachments with size/type validation and cleanup.
class MediaBloc extends Bloc<MediaEvent, MediaState> {
  MediaBloc({required MediaRepository mediaRepository})
      : _mediaRepository = mediaRepository,
        super(const MediaState()) {
    on<MediaPickImageRequested>(_onPickImage);
    on<MediaPickVideoRequested>(_onPickVideo);
    on<MediaPickDocumentRequested>(_onPickDocument);
    on<MediaAttachmentAdded>(_onAttachmentAdded);
    on<MediaAttachmentRemoved>(_onAttachmentRemoved);
    on<MediaCleared>(_onCleared);
  }

  final MediaRepository _mediaRepository;

  bool get _hasReachedLimit =>
      state.attachments.length >= AppConstants.maxMediaAttachments;

  Future<void> _onPickImage(
    MediaPickImageRequested event,
    Emitter<MediaState> emit,
  ) async {
    if (_hasReachedLimit) {
      emit(state.copyWith(
        status: MediaStatus.failure,
        errorMessage:
            'Maximum of ${AppConstants.maxMediaAttachments} attachments reached.',
      ));
      return;
    }

    emit(state.copyWith(status: MediaStatus.picking));
    try {
      final media = await _mediaRepository.captureOrPickImage(event.source);
      if (media == null) {
        emit(state.copyWith(
          status:
              state.attachments.isEmpty ? MediaStatus.empty : MediaStatus.ready,
        ));
        return;
      }
      final updated = [...state.attachments, media];
      emit(state.copyWith(
        status: MediaStatus.ready,
        attachments: updated,
      ));
    } on MediaFailure catch (e) {
      emit(state.copyWith(
        status: MediaStatus.failure,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: MediaStatus.failure,
        errorMessage: 'Unable to attach the selected image.',
      ));
    }
  }

  Future<void> _onPickVideo(
    MediaPickVideoRequested event,
    Emitter<MediaState> emit,
  ) async {
    if (_hasReachedLimit) {
      emit(state.copyWith(
        status: MediaStatus.failure,
        errorMessage:
            'Maximum of ${AppConstants.maxMediaAttachments} attachments reached.',
      ));
      return;
    }

    emit(state.copyWith(status: MediaStatus.picking));
    try {
      final media = await _mediaRepository.captureOrPickVideo(event.source);
      if (media == null) {
        emit(state.copyWith(
          status:
              state.attachments.isEmpty ? MediaStatus.empty : MediaStatus.ready,
        ));
        return;
      }
      final updated = [...state.attachments, media];
      emit(state.copyWith(
        status: MediaStatus.ready,
        attachments: updated,
      ));
    } on MediaFailure catch (e) {
      emit(state.copyWith(
        status: MediaStatus.failure,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: MediaStatus.failure,
        errorMessage: 'Unable to attach the selected video.',
      ));
    }
  }

  Future<void> _onPickDocument(
    MediaPickDocumentRequested event,
    Emitter<MediaState> emit,
  ) async {
    if (_hasReachedLimit) {
      emit(state.copyWith(
        status: MediaStatus.failure,
        errorMessage:
            'Maximum of ${AppConstants.maxMediaAttachments} attachments reached.',
      ));
      return;
    }

    emit(state.copyWith(status: MediaStatus.picking));
    try {
      final media = await _mediaRepository.pickFromFiles();
      if (media == null) {
        emit(state.copyWith(
          status:
              state.attachments.isEmpty ? MediaStatus.empty : MediaStatus.ready,
        ));
        return;
      }
      final updated = [...state.attachments, media];
      emit(state.copyWith(
        status: MediaStatus.ready,
        attachments: updated,
      ));
    } on MediaFailure catch (e) {
      emit(state.copyWith(
        status: MediaStatus.failure,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: MediaStatus.failure,
        errorMessage: 'Unable to attach the selected file.',
      ));
    }
  }

  void _onAttachmentAdded(
    MediaAttachmentAdded event,
    Emitter<MediaState> emit,
  ) {
    if (_hasReachedLimit) {
      emit(state.copyWith(
        status: MediaStatus.failure,
        errorMessage:
            'Maximum of ${AppConstants.maxMediaAttachments} attachments reached.',
      ));
      return;
    }
    emit(state.copyWith(
      status: MediaStatus.ready,
      attachments: [...state.attachments, event.attachment],
    ));
  }

  Future<void> _onAttachmentRemoved(
    MediaAttachmentRemoved event,
    Emitter<MediaState> emit,
  ) async {
    if (event.index < 0 || event.index >= state.attachments.length) return;
    final target = state.attachments[event.index];
    await _mediaRepository.removeAttachmentFile(target.filePath);
    final updated = List.of(state.attachments)..removeAt(event.index);
    emit(state.copyWith(
      status: updated.isEmpty ? MediaStatus.empty : MediaStatus.ready,
      attachments: updated,
    ));
  }

  Future<void> _onCleared(
    MediaCleared event,
    Emitter<MediaState> emit,
  ) async {
    if (event.deleteFiles) {
      for (final item in state.attachments) {
        await _mediaRepository.removeAttachmentFile(item.filePath);
      }
    }
    emit(const MediaState(status: MediaStatus.empty));
  }
}
