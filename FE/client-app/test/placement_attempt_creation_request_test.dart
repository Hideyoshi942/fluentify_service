import 'package:flutter_test/flutter_test.dart';
import 'package:app/shared/dto/request/placement/placement_attempt_creation_request.dart';
import 'package:app/shared/dto/response/placement/placement_enums.dart';

void main() {
  group('PlacementAttemptCreationRequest Tests', () {
    test('should serialize startedAt as Instant (ISO 8601)', () {
      final now = DateTime.now();
      final request = PlacementAttemptCreationRequest(
        userId: 'user123',
        status: AttemptStatus.inProgress,
        score: 0,
        estimatedLevel: LevelTag.beginner,
        totalQuestions: 10,
        answered: 0,
        correct: 0,
        startedAt: now.toIso8601String(),
        grammarScore: 0,
        vocabScore: 0,
        readingScore: 0,
        listeningScore: 0,
      );

      final json = request.toJson();

      // Verify startedAt is in ISO 8601 format
      expect(json['startedAt'], isA<String>());
      expect(
        json['startedAt'],
        matches(RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d+Z?$')),
      );

      // Verify it can be parsed back to DateTime
      final parsedDateTime = DateTime.parse(json['startedAt']);
      expect(parsedDateTime, isA<DateTime>());

      // Verify the time difference is minimal (within 1 second)
      final timeDiff = now.difference(parsedDateTime).inSeconds.abs();
      expect(timeDiff, lessThanOrEqualTo(1));
    });

    test('should deserialize startedAt from Instant (ISO 8601)', () {
      final instantString = '2025-01-20T10:30:45.123Z';
      final json = {
        'userId': 'user123',
        'status': 'IN_PROGRESS',
        'score': 0,
        'estimatedLevel': 'BEGINNER',
        'totalQuestions': 10,
        'answered': 0,
        'correct': 0,
        'startedAt': instantString,
        'grammarScore': 0,
        'vocabScore': 0,
        'readingScore': 0,
        'listeningScore': 0,
      };

      final request = PlacementAttemptCreationRequest.fromJson(json);

      expect(request.startedAt, equals(instantString));

      // Verify it can be parsed to DateTime
      final parsedDateTime = DateTime.parse(request.startedAt);
      expect(parsedDateTime, isA<DateTime>());
      expect(parsedDateTime.year, equals(2025));
      expect(parsedDateTime.month, equals(1));
      expect(parsedDateTime.day, equals(20));
      expect(parsedDateTime.hour, equals(10));
      expect(parsedDateTime.minute, equals(30));
      expect(parsedDateTime.second, equals(45));
    });
  });
}
