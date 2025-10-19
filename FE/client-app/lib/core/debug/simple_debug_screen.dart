import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../storage/local_storage.dart';
import '../utils/debug_storage.dart';

class SimpleDebugScreen extends StatefulWidget {
  const SimpleDebugScreen({super.key});

  @override
  State<SimpleDebugScreen> createState() => _SimpleDebugScreenState();
}

class _SimpleDebugScreenState extends State<SimpleDebugScreen> {
  String _debugInfo = 'Loading...';

  @override
  void initState() {
    super.initState();
    _loadDebugInfo();
  }

  Future<void> _loadDebugInfo() async {
    try {
      final authData = await DebugStorage.checkAuthTokens();
      final storedData = await DebugStorage.checkStoredData();

      setState(() {
        _debugInfo =
            '''
🔍 DEBUG INFO:
================
Auth Token: ${authData['auth_token'] != null ? 'EXISTS (${authData['auth_token']!.length} chars)' : 'NULL'}
Refresh Token: ${authData['refresh_token'] != null ? 'EXISTS (${authData['refresh_token']!.length} chars)' : 'NULL'}
User Data: ${authData['user_data'] != null ? 'EXISTS' : 'NULL'}

Total Stored Keys: ${storedData.length}
Stored Keys: ${storedData.keys.join(', ')}

Current Route: ${GoRouterState.of(context).uri.path}
================
        ''';
      });
    } catch (e) {
      setState(() {
        _debugInfo = 'Error loading debug info: $e';
      });
    }
  }

  Future<void> _clearAllData() async {
    await LocalStorage.clearAll();
    await _loadDebugInfo();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Đã xóa tất cả dữ liệu'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simple Debug'),
        backgroundColor: const Color(0xFF20B2AA),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDebugInfo,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Clear Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _clearAllData,
                icon: const Icon(Icons.delete_forever),
                label: const Text('Xóa tất cả dữ liệu'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Navigation Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => context.go('/login'),
                    child: const Text('Go to Login'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => context.go('/home'),
                    child: const Text('Go to Home'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Debug Info
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _debugInfo,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
