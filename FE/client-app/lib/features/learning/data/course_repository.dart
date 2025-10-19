import 'package:dio/dio.dart';
import '../../../config/configuration.dart';
import '../../../config/http_client.dart';
import '../../../shared/dto/response/course/course_response.dart';
import '../../../shared/dto/response/course/course_section_response.dart';
import '../../../shared/dto/response/course/lesson_response.dart';

class CourseRepository {
  final Dio _client = HttpClient(AppConfig.courseApiGateway).dio;

  Future<List<Map<String, dynamic>>>
  getAllCategoriesAndCoursesOfCategory() async {
    final resp = await _client.get(
      ApiConfig.getAllCategoriesAndCoursesOfCategory,
    );
    final data = resp.data;
    final List list = (data is Map<String, dynamic>)
        ? ((data['result'] as List?) ?? [])
        : (data is List ? data : []);
    return list.whereType<Map<String, dynamic>>().map((e) {
      return {
        'theme': (e['theme'] ?? '').toString(),
        'count': (e['count'] is int)
            ? e['count'] as int
            : int.tryParse((e['count'] ?? '0').toString()) ?? 0,
      };
    }).toList();
  }

  Future<Map<String, dynamic>> getAllCoursesPublic({
    String keyword = '',
    int page = 0,
    int size = 10,
    String sort = 'createdAt',
    String direction = 'desc',
  }) async {
    final resp = await _client.get(
      ApiConfig.getAllCoursesPublic,
      queryParameters: {
        'keyword': keyword,
        'page': page,
        'size': size,
        'sort': sort,
        'direction': direction,
      },
    );
    final data = resp.data;
    final result = (data is Map<String, dynamic>)
        ? (data['result'] ?? data)
        : data;
    // Extract Page structure
    if (result is Map<String, dynamic>) {
      final content = (result['content'] as List?) ?? [];
      final totalElements = result['totalElements'] ?? 0;
      final totalPages = result['totalPages'] ?? 1;
      final currentPage = result['number'] ?? page;
      final courses = content.whereType<Map<String, dynamic>>().toList();
      return {
        'courses': courses,
        'totalElements': totalElements,
        'totalPages': totalPages,
        'page': currentPage,
      };
    }
    return {
      'courses': <Map<String, dynamic>>[],
      'totalElements': 0,
      'totalPages': 0,
      'page': 0,
    };
  }

  /// Lấy tất cả khóa học với DTO
  Future<List<CourseResponse>> getAllCoursesPublicWithDto({
    String keyword = '',
    int page = 0,
    int size = 100, // Lấy nhiều hơn để hiển thị tất cả
    String sort = 'createdAt',
    String direction = 'desc',
  }) async {
    final resp = await _client.get(
      ApiConfig.getAllCoursesPublic,
      queryParameters: {
        'keyword': keyword,
        'page': page,
        'size': size,
        'sort': sort,
        'direction': direction,
      },
    );
    final data = resp.data;
    final result = (data is Map<String, dynamic>)
        ? (data['result'] ?? data)
        : data;

    // Extract Page structure
    if (result is Map<String, dynamic>) {
      final content = (result['content'] as List?) ?? [];
      return content
          .whereType<Map<String, dynamic>>()
          .map(_mapCourseSafely)
          .whereType<CourseResponse>()
          .toList();
    }

    return [];
  }

  /// Lấy tất cả khóa học đã publish với DTO (cho trang All Courses)
  Future<List<CourseResponse>> getAllCoursesPublishedWithDto({
    String keyword = '',
    int page = 0,
    int size = 20,
    String sort = 'createdAt',
    String direction = 'desc',
  }) async {
    final resp = await _client.get(
      ApiConfig.getAllCoursesPublic, // Sử dụng cùng endpoint
      queryParameters: {
        'keyword': keyword,
        'page': page,
        'size': size,
        'sort': sort,
        'direction': direction,
      },
    );
    final data = resp.data;
    final result = (data is Map<String, dynamic>)
        ? (data['result'] ?? data)
        : data;

    // Extract Page structure
    if (result is Map<String, dynamic>) {
      final content = (result['content'] as List?) ?? [];
      return content
          .whereType<Map<String, dynamic>>()
          .map(_mapCourseSafely)
          .whereType<CourseResponse>()
          .toList();
    }

    return [];
  }

  /// Lấy chi tiết khóa học theo ID
  Future<CourseResponse> getCourseById(String courseId) async {
    final resp = await _client.get('${ApiConfig.getCourseById}/$courseId');
    final data = resp.data;
    final result = (data is Map<String, dynamic>)
        ? (data['result'] ?? data)
        : data;

    if (result is Map<String, dynamic>) {
      return CourseResponse.fromJson(result);
    }

    throw Exception('Failed to load course details');
  }

  /// Lấy chi tiết bài học theo ID
  Future<LessonResponse> getLessonById(String lessonId) async {
    final resp = await _client.get('${ApiConfig.getLessonById}/$lessonId');
    final data = resp.data;
    final result = (data is Map<String, dynamic>)
        ? (data['result'] ?? data)
        : data;

    if (result is Map<String, dynamic>) {
      return LessonResponse.fromJson(result);
    }

    throw Exception('Failed to load lesson details');
  }
}

// ---------------- Private helpers ----------------
CourseResponse? _mapCourseSafely(Map<String, dynamic> json) {
  try {
    String id = (json['id'] ?? json['courseId'] ?? '').toString();
    if (id.isEmpty) return null;

    String title = (json['title'] ?? json['name'] ?? '').toString();
    if (title.isEmpty) return null;

    String theme = (json['theme'] ?? json['category'] ?? '').toString();
    String description = (json['description'] ?? '').toString();
    String language = (json['language'] ?? json['lang'] ?? '').toString();
    String level = (json['level'] ?? json['difficulty'] ?? '').toString();
    bool published = _asBool(json['published'] ?? json['isPublished']);

    DateTime createdAt = _parseDate(
      json['createdAt'] ?? json['created_at'] ?? json['created'],
    );

    final String? imageUrl =
        (json['imageUrl'] ?? json['thumbnail'] ?? json['image'])?.toString();

    final List<CourseSectionResponse> sections =
        (json['courseSections'] is List)
        ? (json['courseSections'] as List)
              .whereType<Map<String, dynamic>>()
              .map((e) => CourseSectionResponse.fromJson(e))
              .toList()
        : const <CourseSectionResponse>[];

    return CourseResponse(
      id: id,
      imageUrl: (imageUrl != null && imageUrl.isNotEmpty) ? imageUrl : null,
      title: title,
      theme: theme,
      description: description,
      language: language,
      level: level,
      published: published,
      createdAt: createdAt,
      courseSections: sections,
    );
  } catch (_) {
    return null;
  }
}

bool _asBool(dynamic v) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  final s = v?.toString().toLowerCase();
  if (s == 'true') return true;
  if (s == 'false') return false;
  return false;
}

DateTime _parseDate(dynamic value) {
  if (value is DateTime) return value;
  if (value is int) {
    // assume millis since epoch when large
    final isSeconds = value < 2000000000; // ~2033 in seconds
    return DateTime.fromMillisecondsSinceEpoch(
      isSeconds ? value * 1000 : value,
    );
  }
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
    // try numeric in string
    final asInt = int.tryParse(value);
    if (asInt != null) return _parseDate(asInt);
  }
  return DateTime.fromMillisecondsSinceEpoch(0);
}
