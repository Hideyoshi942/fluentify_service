import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../learning/data/placement_repository.dart';
import '../../../shared/dto/response/placement/placement_models.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  String? _selectedLanguageCode; // e.g. 'ENGLISH'
  bool _loadingType = false;
  bool _loadingList = true;
  final PlacementRepository _repo = PlacementRepository();
  List<String> _languagesFromApi = [];

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Chọn ngôn ngữ',
          style: TextStyle(
            color: Color(0xFF1F2937),
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          onPressed: () {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                context.canPop() ? context.pop() : context.go('/home');
              }
            });
          },
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1F2937)),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.06,
                      vertical: screenHeight * 0.02,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: screenHeight * 0.02),
                        Text(
                          'Chọn ngôn ngữ bạn muốn học',
                          style: TextStyle(
                            fontSize: screenWidth * 0.06,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1F2937),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: screenHeight * 0.015),
                        Text(
                          'Bạn có thể thay đổi sau trong phần Cài đặt.',
                          style: TextStyle(
                            fontSize: screenWidth * 0.035,
                            color: const Color(0xFF6B7280),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: screenHeight * 0.03),

                        if (_loadingList)
                          const Center(child: CircularProgressIndicator())
                        else
                          ..._languagesFromApi.map((enumName) {
                            final displayName =
                                enumName[0] +
                                enumName.substring(1).toLowerCase();
                            final isSelected =
                                _selectedLanguageCode == enumName;
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: screenHeight * 0.015,
                              ),
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    _selectedLanguageCode =
                                        enumName; // keep enum string for API
                                  });
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected
                                          ? const Color(0xFF20B2AA)
                                          : const Color(0xFFE5E7EB),
                                      width: 1,
                                    ),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.04,
                                    vertical: screenHeight * 0.02,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          displayName,
                                          style: TextStyle(
                                            fontSize: screenWidth * 0.04,
                                            color: const Color(0xFF1F2937),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      if (isSelected)
                                        Icon(
                                          Icons.check_circle,
                                          color: const Color(0xFF20B2AA),
                                          size: screenWidth * 0.06,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),

                        const Spacer(),

                        SizedBox(
                          height: screenHeight * 0.07,
                          child: ElevatedButton(
                            onPressed: _selectedLanguageCode == null
                                ? null
                                : () {
                                    _showTypeTestPopup(context);
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF20B2AA),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _loadingType
                                ? SizedBox(
                                    width: screenWidth * 0.06,
                                    height: screenWidth * 0.06,
                                    child: const CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    'Bắt đầu kiểm tra trình độ',
                                    style: TextStyle(
                                      fontSize: screenWidth * 0.045,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showTypeTestPopup(BuildContext context) async {
    if (_selectedLanguageCode == null) return;
    setState(() {
      _loadingType = true;
    });
    PlacementResponse? typeTest;
    try {
      // API does not need language param; we fetch the first test info
      typeTest = await _repo.getTypeTest();
    } catch (_) {}
    setState(() {
      _loadingType = false;
    });

    if (!mounted) return;
    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        final width = MediaQuery.of(ctx).size.width;
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: EdgeInsets.all(width * 0.04),
          title: Text(
            typeTest?.title.isNotEmpty == true
                ? typeTest!.title
                : 'Bài kiểm tra khởi đầu',
            style: TextStyle(
              fontSize: width * 0.05,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (typeTest == null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Không thể tải thông tin bài thi. Bạn vẫn có thể bắt đầu kiểm tra.',
                    style: TextStyle(
                      fontSize: width * 0.035,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                )
              else ...[
                Text(
                  typeTest.description,
                  style: TextStyle(
                    fontSize: width * 0.038,
                    color: const Color(0xFF1F2937),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Thời lượng: ${typeTest.duration} phút',
                  style: TextStyle(
                    fontSize: width * 0.035,
                    color: const Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Cấp độ: ${typeTest.levelTag.name.toUpperCase()}',
                  style: TextStyle(
                    fontSize: width * 0.035,
                    color: const Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Loại bài thi: ${typeTest.placementType.name.toUpperCase()}',
                  style: TextStyle(
                    fontSize: width * 0.035,
                    color: const Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Số câu hỏi: ${typeTest.questions.length}',
                  style: TextStyle(
                    fontSize: width * 0.035,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    Navigator.of(ctx).pop();
                  }
                });
              },
              child: const Text('Để sau'),
            ),
            ElevatedButton(
              onPressed: () {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    Navigator.of(ctx).pop();
                    context.go(
                      '/placement-test',
                      extra: {'languageCode': _selectedLanguageCode},
                    );
                  }
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF20B2AA),
              ),
              child: const Text('Bắt đầu'),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _loadLanguagesFromApi();
  }

  Future<void> _loadLanguagesFromApi() async {
    try {
      final list = await _repo.getTypeTestList();
      final langs = list
          .map((e) => e.language.name.toUpperCase())
          .toSet()
          .toList();
      if (langs.isNotEmpty) {
        setState(() {
          _languagesFromApi = langs;
          _loadingList = false;
        });
      } else {
        setState(() {
          _loadingList = false;
        });
      }
    } catch (_) {
      setState(() {
        _loadingList = false;
      });
    }
  }
}
