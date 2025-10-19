import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AIAssistantCard extends StatefulWidget {
  const AIAssistantCard({super.key});

  @override
  State<AIAssistantCard> createState() => _AIAssistantCardState();
}

class _AIAssistantCardState extends State<AIAssistantCard> {
  late Map<String, dynamic> _selectedSuggestion;

  @override
  void initState() {
    super.initState();
    _selectRandomSuggestion();
  }

  void _selectRandomSuggestion() {
    final suggestions = [
      {
        'type': 'pronunciation',
        'title': 'Gợi ý AI: Luyện phát âm',
        'description': 'Cải thiện kỹ năng phát âm của bạn',
        'icon': Icons.record_voice_over,
        'gradient': [Color(0xFFFF6B6B), Color(0xFFFF8E8E)],
        'route': '/ai-pronunciation-detail',
        'item': {
          'id': 'pronunciation_practice',
          'title': 'Luyện phát âm',
          'description': 'Cải thiện kỹ năng phát âm của bạn',
          'difficulty': 'Trung bình',
          'duration': '10 phút',
        },
      },
      {
        'type': 'speaking',
        'title': 'Gợi ý AI: Luyện nói',
        'description': 'Thực hành kỹ năng giao tiếp',
        'icon': Icons.chat_bubble_outline,
        'gradient': [Color(0xFF4ECDC4), Color(0xFF44A08D)],
        'route': '/ai-speaking-detail',
        'item': {
          'id': 'speaking_practice',
          'title': 'Luyện nói',
          'description': 'Thực hành kỹ năng giao tiếp',
          'difficulty': 'Trung bình',
          'duration': '15 phút',
        },
      },
      {
        'type': 'writing',
        'title': 'Gợi ý AI: Luyện viết',
        'description': 'Nâng cao kỹ năng viết tiếng Anh',
        'icon': Icons.edit_note,
        'gradient': [Color(0xFF667EEA), Color(0xFF764BA2)],
        'route': '/ai-writing-detail',
        'item': {
          'id': 'writing_practice',
          'title': 'Luyện viết',
          'description': 'Nâng cao kỹ năng viết tiếng Anh',
          'difficulty': 'Trung bình',
          'duration': '20 phút',
        },
      },
    ];

    final random = Random();
    _selectedSuggestion = suggestions[random.nextInt(suggestions.length)];
  }

  void _navigateToAIPractice() {
    // Navigate to AI Practice Screen with suggestion type
    context.push(
      '/ai-practice',
      extra: {'suggestionType': _selectedSuggestion['type']},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _selectedSuggestion['gradient'] as List<Color>,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (_selectedSuggestion['gradient'] as List<Color>)[0]
                .withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _selectedSuggestion['icon'] as IconData,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedSuggestion['title'] as String,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _selectedSuggestion['description'] as String,
                  style: const TextStyle(fontSize: 14, color: Colors.white),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _navigateToAIPractice,
            icon: const Icon(
              Icons.arrow_forward_ios,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
