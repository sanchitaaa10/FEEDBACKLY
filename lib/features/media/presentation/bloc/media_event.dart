import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../models/media_model.dart';

sealed class MediaEvent extends Equatable {
  const MediaEvent();

  @override
  List<Object?> get props => [];
}

final class MediaPickImageRequested extends MediaEvent {
  const MediaPickImageRequested(this.source);

  final ImageSource source;

  @override
  List<Object?> get props => [source];
}

final class MediaPickVideoRequested extends MediaEvent {
  const MediaPickVideoRequested(this.source);

  final ImageSource source;

  @override
  List<Object?> get props => [source];
}

final class MediaPickDocumentRequested extends MediaEvent {
  const MediaPickDocumentRequested();
}

final class MediaAttachmentAdded extends MediaEvent {
  const MediaAttachmentAdded(this.attachment);

  final MediaModel attachment;

  @override
  List<Object?> get props => [attachment];
}

final class MediaAttachmentRemoved extends MediaEvent {
  const MediaAttachmentRemoved(this.index);

  final int index;

  @override
  List<Object?> get props => [index];
}

final class MediaCleared extends MediaEvent {
  const MediaCleared({this.deleteFiles = false});

  final bool deleteFiles;

  @override
  List<Object?> get props => [deleteFiles];
}
