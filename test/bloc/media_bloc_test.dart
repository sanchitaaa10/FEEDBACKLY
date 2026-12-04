import 'package:bloc_test/bloc_test.dart';
import 'package:feedbackly/core/errors/failures.dart';
import 'package:feedbackly/features/media/domain/repositories/media_repository.dart';
import 'package:feedbackly/features/media/presentation/bloc/media_bloc.dart';
import 'package:feedbackly/features/media/presentation/bloc/media_event.dart';
import 'package:feedbackly/features/media/presentation/bloc/media_state.dart';
import 'package:feedbackly/models/media_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';

class MockMediaRepository extends Mock implements MediaRepository {}

void main() {
  late MockMediaRepository repo;

  final sampleImg = MediaModel(
    fileName: 'bug.png',
    filePath: '/tmp/bug.png',
    mediaType: MediaType.image,
    fileSize: 1024,
    createdAt: DateTime.utc(2026, 12, 4),
  );

  setUp(() {
    repo = MockMediaRepository();
    when(() => repo.removeAttachmentFile(any())).thenAnswer((_) async {});
  });

  group('MediaBloc', () {
    blocTest<MediaBloc, MediaState>(
      'picks image and adds it to attachments list',
      build: () {
        when(() => repo.captureOrPickImage(ImageSource.gallery))
            .thenAnswer((_) async => sampleImg);
        return MediaBloc(mediaRepository: repo);
      },
      act: (bloc) => bloc.add(const MediaPickImageRequested(ImageSource.gallery)),
      expect: () => [
        const MediaState(status: MediaStatus.picking),
        MediaState(status: MediaStatus.ready, attachments: [sampleImg]),
      ],
    );

    blocTest<MediaBloc, MediaState>(
      'emits failure when media repository throws MediaFailure',
      build: () {
        when(() => repo.captureOrPickVideo(ImageSource.gallery))
            .thenThrow(const MediaFailure('File exceeds limit'));
        return MediaBloc(mediaRepository: repo);
      },
      act: (bloc) => bloc.add(const MediaPickVideoRequested(ImageSource.gallery)),
      expect: () => [
        const MediaState(status: MediaStatus.picking),
        const MediaState(
          status: MediaStatus.failure,
          errorMessage: 'File exceeds limit',
        ),
      ],
    );

    blocTest<MediaBloc, MediaState>(
      'removes attachment and deletes file cleanly',
      build: () => MediaBloc(mediaRepository: repo),
      seed: () => MediaState(
        status: MediaStatus.ready,
        attachments: [sampleImg],
      ),
      act: (bloc) => bloc.add(const MediaAttachmentRemoved(0)),
      expect: () => [
        const MediaState(status: MediaStatus.empty, attachments: []),
      ],
      verify: (_) {
        verify(() => repo.removeAttachmentFile('/tmp/bug.png')).called(1);
      },
    );
  });
}
