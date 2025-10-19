import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import '../../../core/utils/url_utils.dart';
import '../domain/profile_service.dart';
import '../../../shared/dto/response/user/user_profile_response.dart';

class ProfileManageScreen extends StatefulWidget {
  const ProfileManageScreen({super.key});

  @override
  State<ProfileManageScreen> createState() => _ProfileManageScreenState();
}

class _ProfileManageScreenState extends State<ProfileManageScreen> {
  final ProfileService _service = ProfileService();
  final _formKey = GlobalKey<FormState>();

  bool _loading = true;
  UserProfileResponse? _profile;
  bool _changed = false;

  // Controllers
  final TextEditingController _email = TextEditingController();
  final TextEditingController _username = TextEditingController();
  final TextEditingController _gender = TextEditingController();
  DateTime? _birthday;
  final TextEditingController _country = TextEditingController();
  final TextEditingController _nativeLanguage = TextEditingController();
  final TextEditingController _targetLanguage = TextEditingController();
  final TextEditingController _proficiencyLevel = TextEditingController();
  final TextEditingController _learningGoal = TextEditingController();

  // Dropdown sources and selections
  final List<String> _genders = ['Male', 'Female', 'Other'];
  final Map<String, String> _genderReadable = const {
    'Male': 'Nam',
    'Female': 'Nữ',
    'Other': 'Khác',
  };
  final Map<String, String> _languageReadable = const {
    'VIETNAMESE': 'Tiếng Việt',
    'ENGLISH': 'Tiếng Anh',
    'JAPANESE': 'Tiếng Nhật',
    'KOREAN': 'Tiếng Hàn',
    'CHINESE': 'Tiếng Trung',
  };
  final Map<String, String> _proficiencyReadable = const {
    'BEGINNER': 'Người mới bắt đầu',
    'A1': 'A1',
    'A2': 'A2',
    'B1': 'B1',
    'B2': 'B2',
    'C1': 'C1',
    'C2': 'C2',
    'N5': 'N5',
    'N4': 'N4',
    'N3': 'N3',
    'N2': 'N2',
    'N1': 'N1',
  };
  final List<String> _learningGoals = const [
    'Giao tiếp cơ bản',
    'Thi lấy chứng chỉ',
    'Du học/Làm việc',
    'Du lịch',
    'Sở thích cá nhân',
    'Công việc',
    'Học tập',
  ];
  List<Map<String, String>> _countries = [];
  bool _loadingCountries = true;
  String? _selectedGender;
  String? _selectedCountryCode;
  String? _selectedNativeLanguage;
  String? _selectedTargetLanguage;
  String? _selectedProficiencyLevel;
  String? _selectedLearningGoal;
  List<String> _proficiencyOptions = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final p = await _service.getMyProfile();
      setState(() {
        _profile = p;
        _email.text = p.email;
        _username.text = p.username;
        _gender.text = p.gender;
        _birthday = p.birthday;
        _country.text = p.country;
        _nativeLanguage.text = p.nativeLanguage;
        _targetLanguage.text = p.targetLanguage;
        _proficiencyLevel.text = p.proficiencyLevel;
        _learningGoal.text = p.learningGoal;
        _selectedGender = p.gender.isNotEmpty ? p.gender : null;
        _selectedCountryCode = p.country.isNotEmpty ? p.country : null;
        _selectedNativeLanguage = p.nativeLanguage.isNotEmpty
            ? p.nativeLanguage
            : null;
        _selectedTargetLanguage = p.targetLanguage.isNotEmpty
            ? p.targetLanguage
            : null;
        _selectedProficiencyLevel = p.proficiencyLevel.isNotEmpty
            ? p.proficiencyLevel
            : null;
        _selectedLearningGoal = p.learningGoal.isNotEmpty
            ? p.learningGoal
            : null;
        _loading = false;
      });
      _syncProficiencyOptions();
      if (_countries.isEmpty) {
        _loadCountries();
      }
    } catch (e) {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _loadCountries() async {
    try {
      final dio = Dio();
      final response = await dio.get(
        'https://restcountries.com/v3.1/all?fields=name,cca2',
      );
      if (mounted && response.statusCode == 200) {
        final List<dynamic> data = response.data;
        setState(() {
          _countries = data
              .map(
                (country) => {
                  'name': country['name']['common'] as String,
                  'code': country['cca2'] as String,
                },
              )
              .toList()
              .cast<Map<String, String>>();
          _countries.sort((a, b) => a['name']!.compareTo(b['name']!));
          _loadingCountries = false;
          _normalizeSelectedCountry();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingCountries = false;
        });
      }
    }
  }

  void _syncProficiencyOptions() {
    final lang = _selectedTargetLanguage;
    if (lang == 'JAPANESE') {
      _proficiencyOptions = ['N5', 'N4', 'N3', 'N2', 'N1'];
    } else {
      _proficiencyOptions = ['BEGINNER', 'A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
    }
    if (!_proficiencyOptions.contains(_selectedProficiencyLevel)) {
      _selectedProficiencyLevel = null;
    }
  }

  void _normalizeSelectedCountry() {
    if (_selectedCountryCode == null || _selectedCountryCode!.isEmpty) return;
    final codes = _countries.map((c) => c['code']).whereType<String>().toList();
    // If current value already a valid code, keep it
    if (codes.contains(_selectedCountryCode)) return;
    // Otherwise try find by name and replace with its code
    final byName = _countries.firstWhere(
      (c) => c['name']?.toLowerCase() == _selectedCountryCode!.toLowerCase(),
      orElse: () => {},
    );
    final code = byName['code'];
    if (code is String && code.isNotEmpty) {
      _selectedCountryCode = code;
    } else {
      // Fallback: clear selection to avoid dropdown assertion
      _selectedCountryCode = null;
    }
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null) return;
    try {
      // Use XFile upload (supports Web and Mobile)
      await _service.updateMyProfileAvatarFile(file);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cập nhật ảnh đại diện thành công')),
      );
      await _load();
      _changed = true;
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Cập nhật ảnh thất bại: $e')));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await _service.updateMyProfile(
        username: _username.text,
        gender: (_selectedGender ?? _gender.text),
        birthday: _birthday ?? _profile?.birthday,
        country: (_selectedCountryCode ?? _country.text),
        nativeLanguage: (_selectedNativeLanguage ?? _nativeLanguage.text),
        targetLanguage: (_selectedTargetLanguage ?? _targetLanguage.text),
        proficiencyLevel: (_selectedProficiencyLevel ?? _proficiencyLevel.text),
        learningGoal: (_selectedLearningGoal ?? _learningGoal.text),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã lưu thông tin cá nhân')));
      _changed = true;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lưu thất bại: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(_changed),
        ),
        title: const Text('Quản lý thông tin cá nhân'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: _pickAvatar,
                            child: Stack(
                              children: [
                                CircleAvatar(
                                  radius: 48,
                                  backgroundColor: const Color(0xFFEFF2F7),
                                  backgroundImage:
                                      (_profile?.avatarUrl != null &&
                                          _profile!.avatarUrl!.isNotEmpty)
                                      ? NetworkImage(
                                          UrlUtils.convertToLanUrl(
                                            _profile!.avatarUrl!,
                                          ),
                                        )
                                      : null,
                                  child:
                                      (_profile?.avatarUrl == null ||
                                          _profile!.avatarUrl!.isEmpty)
                                      ? Text(
                                          (_username.text.isNotEmpty
                                                  ? _username.text[0]
                                                  : 'U')
                                              .toUpperCase(),
                                          style: const TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF667085),
                                          ),
                                        )
                                      : null,
                                ),
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.08),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    padding: const EdgeInsets.all(4),
                                    child: const Icon(
                                      Icons.camera_alt_rounded,
                                      size: 18,
                                      color: Color(0xFF0EA5E9),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextButton.icon(
                            onPressed: _pickAvatar,
                            icon: const Icon(Icons.image, size: 18),
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFF1F2937),
                            ),
                            label: const Text('Đổi ảnh đại diện'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _readOnly('Email', _email),
                    const SizedBox(height: 12),
                    _textField('Họ và tên', _username),
                    const SizedBox(height: 12),
                    _dropdown<String>(
                      label: 'Giới tính',
                      value: _genders.contains(_selectedGender)
                          ? _selectedGender
                          : null,
                      items: _genders,
                      itemLabel: (v) => _genderReadable[v] ?? v,
                      onChanged: (v) => setState(() => _selectedGender = v),
                    ),
                    const SizedBox(height: 12),
                    _dateField(
                      'Ngày sinh',
                      initial: _birthday,
                      onPicked: (d) {
                        setState(() => _birthday = d ?? _profile?.birthday);
                      },
                    ),
                    const SizedBox(height: 12),
                    _dropdown<String>(
                      label: 'Quốc gia',
                      value:
                          _countries.any(
                            (c) => c['code'] == _selectedCountryCode,
                          )
                          ? _selectedCountryCode
                          : null,
                      items: _countries.map((e) => e['code']!).toList(),
                      itemLabel: (code) {
                        final found = _countries.firstWhere(
                          (c) => c['code'] == code,
                          orElse: () => {'name': code, 'code': code},
                        );
                        return found['name']!;
                      },
                      onChanged: (v) =>
                          setState(() => _selectedCountryCode = v),
                      isLoading: _loadingCountries,
                    ),
                    const SizedBox(height: 12),
                    _dropdown<String>(
                      label: 'Ngôn ngữ mẹ đẻ',
                      value:
                          _languageReadable.keys.contains(
                            _selectedNativeLanguage,
                          )
                          ? _selectedNativeLanguage
                          : null,
                      items: _languageReadable.keys.toList(),
                      itemLabel: (v) => _languageReadable[v] ?? v,
                      onChanged: (v) =>
                          setState(() => _selectedNativeLanguage = v),
                    ),
                    const SizedBox(height: 12),
                    _dropdown<String>(
                      label: 'Ngôn ngữ học',
                      value:
                          [
                            'ENGLISH',
                            'JAPANESE',
                          ].contains(_selectedTargetLanguage)
                          ? _selectedTargetLanguage
                          : null,
                      items: ['ENGLISH', 'JAPANESE'],
                      itemLabel: (v) => _languageReadable[v] ?? v,
                      onChanged: (v) => setState(() {
                        _selectedTargetLanguage = v;
                        _syncProficiencyOptions();
                      }),
                    ),
                    const SizedBox(height: 12),
                    _dropdown<String>(
                      label: 'Trình độ hiện tại',
                      value:
                          _proficiencyOptions.contains(
                            _selectedProficiencyLevel,
                          )
                          ? _selectedProficiencyLevel
                          : null,
                      items: _proficiencyOptions,
                      itemLabel: (v) => _proficiencyReadable[v] ?? v,
                      onChanged: (v) =>
                          setState(() => _selectedProficiencyLevel = v),
                    ),
                    const SizedBox(height: 12),
                    _dropdown<String>(
                      label: 'Mục tiêu học tập',
                      value: _learningGoals.contains(_selectedLearningGoal)
                          ? _selectedLearningGoal
                          : null,
                      items: _learningGoals,
                      itemLabel: (v) => v,
                      onChanged: (v) =>
                          setState(() => _selectedLearningGoal = v),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () =>
                                Navigator.of(context).pop(_changed),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF1F2937),
                              side: const BorderSide(color: Color(0xFF1F2937)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: const Text('Hủy'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _save,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1F2937),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: const Text('Lưu'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _readOnly(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _textField(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      validator: (v) =>
          (v == null || v.trim().isEmpty) ? 'Không được để trống' : null,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _dateField(
    String label, {
    DateTime? initial,
    required ValueChanged<DateTime?> onPicked,
  }) {
    final text = initial != null ? _fmtDate(initial) : '';
    return InkWell(
      onTap: () async {
        final now = DateTime.now();
        final first = DateTime(now.year - 100);
        final last = now;
        final picked = await showDatePicker(
          context: context,
          initialDate: initial ?? DateTime(now.year - 18, now.month, now.day),
          firstDate: first,
          lastDate: last,
        );
        onPicked(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(text.isEmpty ? 'Chọn ngày' : text),
      ),
    );
  }

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Widget _dropdown<T>({
    required String label,
    required T? value,
    required List<T> items,
    required String Function(T v) itemLabel,
    required ValueChanged<T?> onChanged,
    bool isLoading = false,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      isExpanded: true,
      isDense: true,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: items
          .map(
            (e) => DropdownMenuItem<T>(
              value: e,
              child: Text(itemLabel(e), overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: isLoading ? null : onChanged,
      validator: (v) => (v == null) ? 'Vui lòng chọn $label' : null,
    );
  }
}
