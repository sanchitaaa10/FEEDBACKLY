import 'package:image_picker/image_picker.dart';

import '../../../../models/media_model.dart';

/// Contract for picking, storing, and removing media attachments.
abstract class MediaRepository {
  Future<MediaModel?> captureOrPickImage(ImageSource source);
  Future<MediaModel?> captureOrPickVideo(ImageSource source);
  Future<MediaModel?> pickFromFiles();
  Future<void> removeAttachmentFile(String filePath);
}
