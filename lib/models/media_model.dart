import 'package:equatable/equatable.dart';

enum MediaType {
  image('image'),
  video('video');

  const MediaType(this.value);

  final String value;

  static MediaType fromValue(String value) {
    return value.toLowerCase() == 'video' ? MediaType.video : MediaType.image;
  }
}

/// Media attachment metadata persisted in SQLite (binary stays in app storage).
class MediaModel extends Equatable {
  const MediaModel({
    this.id,
    this.feedbackId,
    required this.fileName,
    required this.filePath,
    required this.mediaType,
    required this.fileSize,
    required this.createdAt,
  });

  final int? id;
  final int? feedbackId;
  final String fileName;
  final String filePath;
  final MediaType mediaType;
  final int fileSize;
  final DateTime createdAt;

  bool get isImage => mediaType == MediaType.image;
  bool get isVideo => mediaType == MediaType.video;

  MediaModel copyWith({
    int? id,
    int? feedbackId,
    String? fileName,
    String? filePath,
    MediaType? mediaType,
    int? fileSize,
    DateTime? createdAt,
  }) {
    return MediaModel(
      id: id ?? this.id,
      feedbackId: feedbackId ?? this.feedbackId,
      fileName: fileName ?? this.fileName,
      filePath: filePath ?? this.filePath,
      mediaType: mediaType ?? this.mediaType,
      fileSize: fileSize ?? this.fileSize,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        feedbackId,
        fileName,
        filePath,
        mediaType,
        fileSize,
        createdAt,
      ];
}
