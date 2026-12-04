import 'package:feedbackly/core/utils/formatters.dart';
import 'package:feedbackly/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('validateName rejects empty and short names and accepts valid names', () {
      expect(Validators.validateName(''), isNotNull);
      expect(Validators.validateName(' '), isNotNull);
      expect(Validators.validateName('A'), isNotNull);
      expect(Validators.validateName('Alex Morgan'), isNull);
    });

    test('validateEmail validates format strictly', () {
      expect(Validators.validateEmail(''), isNotNull);
      expect(Validators.validateEmail('invalid-email'), isNotNull);
      expect(Validators.validateEmail('user@domain'), isNotNull);
      expect(Validators.validateEmail('alex@feedbackly.dev'), isNull);
    });

    test('validatePhone checks digit count and allowed characters', () {
      expect(Validators.validatePhone(''), isNotNull);
      expect(Validators.validatePhone('12345'), isNotNull);
      expect(Validators.validatePhone('abc-123-4567'), isNotNull);
      expect(Validators.validatePhone('+1 (555) 234-5678'), isNull);
    });

    test('validateBugTitle enforces min and max length', () {
      expect(Validators.validateBugTitle(''), isNotNull);
      expect(Validators.validateBugTitle('Bug'), isNotNull);
      expect(Validators.validateBugTitle('Crash when tapping export'), isNull);
    });

    test('validateBugDescription enforces min 20 characters', () {
      expect(Validators.validateBugDescription('Too short'), isNotNull);
      expect(
        Validators.validateBugDescription(
          'Tapping Export CSV after attaching a video causes a freeze.',
        ),
        isNull,
      );
    });
  });

  group('Formatters', () {
    test('formatFileSize formats bytes, KB, and MB cleanly', () {
      expect(Formatters.formatFileSize(0), '0 B');
      expect(Formatters.formatFileSize(512), '512 B');
      expect(Formatters.formatFileSize(2048), '2.0 KB');
      expect(Formatters.formatFileSize(3 * 1024 * 1024), '3.00 MB');
    });

    test('buildFeedbackUid formats deterministic FB-XXXXXX prefix', () {
      expect(Formatters.buildFeedbackUid('123e4567-e89b-12d3'), 'FB-123E45');
    });
  });
}
