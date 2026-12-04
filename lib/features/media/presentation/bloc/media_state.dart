import 'package:equatable/equatable.dart';

import '../../../../models/media_model.dart';

enum MediaStatus {
  initial,
  picking,
  ready,
  empty,
  failure,
}

class MediaState extends Equatable {
  const MediaState({
    this.status = MediaStatus.initial,
    this.attachments = const [],
    this.errorMessage,
  });

  final MediaStatus status;
  final List<MediaModel> attachments;
  final String? errorMessage;

  MediaState copyWith({
    MediaStatus? status,
    List<MediaModel>? attachments,
    String? errorMessage,
  }) {
    return MediaState(
      status: status ?? this.status,
      attachments: attachments ?? this.attachments,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, attachments, errorMessage];
}
