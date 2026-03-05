import 'package:talker_flutter/talker_flutter.dart';
import 'package:flutter/foundation.dart';
import 'telegram_report_service.dart';

const _telegramBotToken = '7232887051:AAFOFc4FQ0ICqGQ_n6t9_hlM4HNE7hkdiY8';
const _telegramChatId = '7259436939';

final _telegramService = TelegramReportService(
  botToken: _telegramBotToken,
  chatId: _telegramChatId,
);

class _AppTalkerObserver extends TalkerObserver {
  @override
  void onError(TalkerError err) {
    if (kReleaseMode || kProfileMode) {
      _telegramService.sendFlutterError(err);
    }
    super.onError(err);
  }

  @override
  void onException(TalkerException err) {
    if (kReleaseMode || kProfileMode) {
      _telegramService.sendErrorReport(err);
    }
    super.onException(err);
  }
}

final talker = TalkerFlutter.init(
  observer: _AppTalkerObserver(),
  settings: TalkerSettings(useConsoleLogs: true),
);
