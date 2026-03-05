import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:talker_flutter/talker_flutter.dart';

class TelegramReportService {
  final String botToken;
  final String chatId;
  final Dio _dio = Dio();

  TelegramReportService({required this.botToken, required this.chatId});

  Future<void> sendErrorReport(TalkerException error) async {
    try {
      final message = _formatErrorMessage(error);
      await _sendMessage(message);
    } catch (e) {
      debugPrint('Failed to send error to Telegram: $e');
    }
  }

  Future<void> sendFlutterError(TalkerError error) async {
    try {
      final message = _formatFlutterErrorMessage(error);
      await _sendMessage(message);
    } catch (e) {
      debugPrint('Failed to send Flutter error to Telegram: $e');
    }
  }

  String _formatErrorMessage(TalkerException error) {
    return '''
🚨 *App Crash/Exception* 🚨
*Time:* ${DateTime.now().toLocal()}
*Message:*
`${error.exception}`

*Stacktrace:*
```
${error.stackTrace}
```
''';
  }

  String _formatFlutterErrorMessage(TalkerError error) {
    return '''
🐞 *Flutter Error* 🐞
*Time:* ${DateTime.now().toLocal()}
*Message:*
`${error.message}`

*Error:*
`${error.error}`

*Stacktrace:*
```
${error.stackTrace}
```
''';
  }

  Future<void> _sendMessage(String message) async {
    final url = 'https://api.telegram.org/bot$botToken/sendMessage';

    await _dio.post(
      url,
      data: {'chat_id': chatId, 'text': message, 'parse_mode': 'Markdown'},
    );
  }
}
