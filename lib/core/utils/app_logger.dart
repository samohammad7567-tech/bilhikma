import 'app_talker.dart';

class AppLogger {
  AppLogger._();

  static const String _defaultName = 'bilhikma';

  static void info(String message, {String name = _defaultName}) =>
      AppTalker.info('[$name] $message');

  static void warning(
    String message, {
    String name = _defaultName,
    Object? error,
  }) => AppTalker.warning('[$name] $message', error);

  static void error(
    String message, {
    String name = _defaultName,
    Object? error,
    StackTrace? stackTrace,
  }) => AppTalker.error('[$name] $message', error, stackTrace);
}
