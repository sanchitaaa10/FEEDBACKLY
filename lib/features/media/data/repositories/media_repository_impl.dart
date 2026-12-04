import 'package:image_picker/image_picker.dart';

import '../../../../core/services/media_service.dart';
import '../../../../models/media_model.dart';
import '../../domain/repositories/media_repository.dart';

class MediaRepositoryImpl implements MediaRepository {
  MediaRepositoryImpl({required MediaService mediaService})
      : _mediaService = mediaService;

  final MediaService _mediaService;

  @override
  Future<MediaModel?> captureOrPickImage(ImageSource source) {
    return _mediaService.pickImage(source: source);
  }

  @override
  Future<MediaModel?> captureOrPickVideo(ImageSource source) {
    return _mediaService.pickVideo(source: source);
  }

  @override
  Future<MediaModel?> pickFromFiles() {
    return _mediaService.pickMediaDocument();
  }

  @override
  Future<void> removeAttachmentFile(String filePath) {
    return _mediaService.deleteStoredFile(filePath);
  }
}
