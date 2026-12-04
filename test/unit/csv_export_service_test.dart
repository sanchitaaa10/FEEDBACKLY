import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:feedbackly/core/services/csv_export_service.dart';
import 'package:feedbackly/models/feedback_bundle.dart';
import 'package:feedbackly/models/feedback_model.dart';
import 'package:feedbackly/models/media_model.dart';
import 'package:feedbackly/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;
  late LocalCsvExportService service;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('feedbackly_csv_test_');
    service = LocalCsvExportService(
      customExportDirectoryProvider: () async => tempDir,
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('buildCsvContent escapes commas, quotes, and newlines with required columns', () {
    final now = DateTime.utc(2026, 12, 4, 10, 30, 0);
    final bundle = FeedbackBundle(
      user: UserModel(
        id: 1,
        googleUid: 'g-1',
        name: 'Doe, Jane',
        email: 'jane@example.com',
        phone: '+1 555 0100',
        organization: 'Acme "QA"',
        designation: 'Lead',
        createdAt: now,
        updatedAt: now,
      ),
      feedback: FeedbackModel(
        id: 10,
        feedbackUid: 'FB-ABC123',
        userId: 1,
        title: 'Crash, when "saving" report',
        category: FeedbackCategory.bugReport,
        description: 'Line 1 description\nLine 2 with, comma and "quotes"',
        severity: FeedbackSeverity.high,
        reproducibility: Reproducibility.sometimes,
        expectedResult: 'Saves cleanly',
        actualResult: '',
        reproductionSteps: '1. Open\n2. Save',
        deviceModel: 'iPhone 16 Pro',
        operatingSystem: 'iOS',
        osVersion: '18.1',
        appVersion: '1.0.0+1',
        createdAt: now,
        updatedAt: now,
      ),
      media: [
        MediaModel(
          id: 5,
          feedbackId: 10,
          fileName: 'screen.png',
          filePath: '/storage/feedbackly/screen.png',
          mediaType: MediaType.image,
          fileSize: 2048,
          createdAt: now,
        ),
      ],
    );

    final csvString = service.buildCsvContent(
      records: [bundle],
      deviceOwner: 'owner@feedbackly.app',
    );

    final decoded = Csv().decode(csvString);
    expect(decoded.length, 2);
    expect(decoded.first.take(5).toList(), [
      'Device Owner',
      'User Details',
      'Bug/Issue',
      'User Device',
      'Description and Media Links',
    ]);

    final row = decoded[1];
    expect(row[0], 'owner@feedbackly.app');
    expect(row[1], contains('Doe, Jane'));
    expect(row[2], contains('Crash, when "saving" report'));
    expect(row[3], contains('iPhone 16 Pro'));
    expect(row[4], contains('/storage/feedbackly/screen.png'));
    expect(row[5], 'FB-ABC123');
    expect(row[19], 'Line 1 description\nLine 2 with, comma and "quotes"');
  });

  test('exportToCsv writes UTF-8 file with timestamped filename', () async {
    final now = DateTime(2026, 12, 4, 14, 5, 9);
    final bundle = FeedbackBundle(
      user: UserModel(
        id: 1,
        googleUid: 'g-1',
        name: 'Test User',
        email: 'test@example.com',
        phone: '+1 555 0100',
        createdAt: now,
        updatedAt: now,
      ),
      feedback: FeedbackModel(
        id: 1,
        feedbackUid: 'FB-999999',
        userId: 1,
        title: 'Sample UI alignment issue',
        category: FeedbackCategory.uiUxIssue,
        description: 'Button overlaps label on small screens.',
        severity: FeedbackSeverity.low,
        reproducibility: Reproducibility.always,
        deviceModel: 'Pixel 8',
        operatingSystem: 'Android',
        osVersion: '15',
        appVersion: '1.0.0',
        createdAt: now,
        updatedAt: now,
      ),
      media: const [],
    );

    final result = await service.exportToCsv(
      records: [bundle],
      deviceOwner: 'owner@example.com',
      now: now,
    );

    expect(result.fileName, 'feedback_export_20261204_140509.csv');
    expect(result.recordCount, 1);

    final exportedFile = File(result.filePath);
    expect(await exportedFile.exists(), isTrue);
    final text = utf8.decode(await exportedFile.readAsBytes());
    expect(text, contains('FB-999999'));
  });
}
