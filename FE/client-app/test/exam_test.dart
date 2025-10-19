import 'package:flutter_test/flutter_test.dart';
import 'package:app/shared/dto/response/exam/exam_detail_response.dart';

void main() {
  group('Exam Detail Response Tests', () {
    test('should parse exam detail response correctly', () {
      // Sample response data
      final jsonData = {
        "id": "f1676351-7613-4735-bf35-97f124f3a724",
        "title": "Bài thi thử số 1",
        "description": "",
        "duration": 30,
        "levelTag": "BEGINNER",
        "language": "ENGLISH",
        "placementType": "IELTS",
        "createdAt": "2025-09-11T17:37:32.460248Z",
        "updatedAt": null,
        "questions": [
          {
            "id": "fab90c77-5435-428b-aa0c-6362055110a7",
            "placementId": null,
            "skill": "VOCAB",
            "type": "SINGLE_CHOICE",
            "difficulty": "EASY",
            "stem": "Joey là ai",
            "explanation": "Joey là ai tôi cũng không biết",
            "mediaUrl": null,
            "createdAt": "2025-09-12T03:35:26.719256Z",
            "updatedAt": "2025-09-12T03:35:26.719256Z",
            "answers": [
              {
                "id": "9400b3ab-1fc8-448a-88e8-c70e607a5959",
                "questionId": null,
                "answer": "Tôi biết",
                "correct": false,
                "createdAt": "2025-09-12T04:25:58.640377Z",
                "updatedAt": null,
              },
              {
                "id": "c4708b89-e9f3-4b59-96b2-e75576ef1319",
                "questionId": null,
                "answer": "Tôi không biết",
                "correct": true,
                "createdAt": "2025-09-12T04:13:57.555139Z",
                "updatedAt": null,
              },
            ],
          },
        ],
      };

      // Test parsing
      final examDetail = ExamDetailResponse.fromJson(jsonData);

      // Assertions
      expect(examDetail.id, equals("f1676351-7613-4735-bf35-97f124f3a724"));
      expect(examDetail.title, equals("Bài thi thử số 1"));
      expect(examDetail.duration, equals(30)); // 30 seconds = 0.5 minutes
      expect(examDetail.levelTag, equals("BEGINNER"));
      expect(examDetail.language, equals("ENGLISH"));
      expect(examDetail.placementType, equals("IELTS"));
      expect(examDetail.questions?.length, equals(1));

      // Test question
      final question = examDetail.questions!.first;
      expect(question.id, equals("fab90c77-5435-428b-aa0c-6362055110a7"));
      expect(question.skill, equals("VOCAB"));
      expect(question.type, equals("SINGLE_CHOICE"));
      expect(question.difficulty, equals("EASY"));
      expect(question.stem, equals("Joey là ai"));
      expect(question.answers?.length, equals(2));

      // Test answers
      final answer1 = question.answers!.first;
      final answer2 = question.answers!.last;
      expect(answer1.answer, equals("Tôi biết"));
      expect(answer1.correct, equals(false));
      expect(answer2.answer, equals("Tôi không biết"));
      expect(answer2.correct, equals(true));
    });

    test('should convert to JSON correctly', () {
      final examDetail = ExamDetailResponse(
        id: "test-id",
        title: "Test Exam",
        description: "Test Description",
        duration: 60,
        levelTag: "INTERMEDIATE",
        language: "ENGLISH",
        placementType: "TOEIC",
        createdAt: "2025-01-01T00:00:00Z",
        updatedAt: null,
        questions: [],
      );

      final json = examDetail.toJson();

      expect(json['id'], equals("test-id"));
      expect(json['title'], equals("Test Exam"));
      expect(json['duration'], equals(60));
      expect(json['levelTag'], equals("INTERMEDIATE"));
      expect(json['language'], equals("ENGLISH"));
      expect(json['placementType'], equals("TOEIC"));
    });
  });
}
