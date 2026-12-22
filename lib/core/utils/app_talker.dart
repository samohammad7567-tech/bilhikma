import 'package:flutter/foundation.dart';
import 'package:talker_flutter/talker_flutter.dart';

class AppTalker {
  AppTalker._();

  static const String apiKey = 'api';

  static final Talker talker = _createTalker();

  static Talker _createTalker() {
    final Talker instance = TalkerFlutter.init(
      settings: TalkerSettings(
        titles: <String, String>{apiKey: 'API'},
        useConsoleLogs: kDebugMode,
        maxHistoryItems: 500,
      ),
    );
    instance.settings.registerKeys(<String>[apiKey]);
    return instance;
  }

  static void debug(String message) => talker.debug(message);

  static void info(String message) => talker.info(message);

  static void verbose(String message) => talker.verbose(message);

  static void warning(
    String message, [
    Object? exception,
    StackTrace? stackTrace,
  ]) => talker.warning(message, exception, stackTrace);

  static void error(
    String message, [
    Object? exception,
    StackTrace? stackTrace,
  ]) => talker.error(message, exception, stackTrace);

  static void critical(
    String message, [
    Object? exception,
    StackTrace? stackTrace,
  ]) => talker.critical(message, exception, stackTrace);

  static void handle(
    Object exception, [
    StackTrace? stackTrace,
    String? message,
  ]) => talker.handle(exception, stackTrace, message);

  static void api(String message) => talker.logCustom(
    TalkerLog(
      message,
      key: apiKey,
      pen: AnsiPen()..xterm(219),
      logLevel: LogLevel.verbose,
    ),
  );

  static TalkerScreen console() => TalkerScreen(talker: talker);

  static void clearHistory() => talker.cleanHistory();
}
