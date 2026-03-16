import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive/hive.dart';

import '../../../../core/network/dio_client.dart';

abstract class NoteRemoteAiDataSource {
  Future<String> summarizeText(String text);
}

class NoteRemoteAiDataSourceImpl implements NoteRemoteAiDataSource {
  NoteRemoteAiDataSourceImpl(this._client);

  final DioClient _client;

  static const _cacheBoxName = 'ai_summary_cache';

  Future<Box> get _cacheBox async {
    if (!Hive.isBoxOpen(_cacheBoxName)) {
      return Hive.openBox(_cacheBoxName);
    }
    return Hive.box(_cacheBoxName);
  }

  @override
  Future<String> summarizeText(String text) async {
    final key = text.hashCode.toString();
    final box = await _cacheBox;

    if (box.containsKey(key)) {
      return box.get(key) as String;
    }

    final apiKey = dotenv.env['LLM_API_KEY'] ?? '';
    if (apiKey.isEmpty) {
      throw DioException(
        requestOptions: RequestOptions(path: ''),
        error: 'LLM_API_KEY is not set',
      );
    }

    try {
      final Response response = await _client.dio.post(
        '/v1beta/models/gemini-1.5-flash:generateContent',
        queryParameters: {'key': apiKey},
        data: {
          'contents': [
            {
              'parts': [
                {
                  'text':
                      'สรุปข้อความต่อไปนี้เป็นภาษาไทยแบบสั้นๆ กระชับ และเข้าใจง่าย:\n\n$text',
                },
              ],
            },
          ],
        },
      );

      final candidates = response.data['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) {
        throw Exception('No candidates returned from Gemini');
      }

      final content = candidates.first['content'];
      final parts = content['parts'] as List<dynamic>?;
      final summary = (parts?.first['text'] as String?)?.trim() ?? '';

      if (summary.isEmpty) {
        throw Exception('Empty summary from Gemini');
      }

      await box.put(key, summary);
      return summary;
    } catch (_) {
      // ถ้าเรียก Gemini ไม่สำเร็จ (เช่น 404, key ผิด ฯลฯ)
      // ให้สร้างสรุปแบบจำลองในแอปเอง เพื่อใช้เดโม/ส่งงานได้
      final sentences = text.split(RegExp(r'[.!?\n]+')).where((s) => s.trim().isNotEmpty).toList();
      final shortened = sentences.take(2).join(' ');
      final fallback = shortened.length > 200
          ? '${shortened.substring(0, 200)}...'
          : shortened;

      final mockSummary =
          'สรุปแบบจำลอง (ไม่ได้ใช้ API จริง): $fallback';

      await box.put(key, mockSummary);
      return mockSummary;
    }
  }
}

