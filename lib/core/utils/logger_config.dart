// lib/core/utils/logger_config.dart
import 'package:logger/logger.dart';

class LoggerConfig {
  static Logger getLogger() {
    return Logger(
      printer: PrettyPrinter(
        methodCount: 2,
        errorMethodCount: 8,
        lineLength: 120,
        colors: true,
        printEmojis: true,
        printTime: true,
      ),
    );
  }

  // For production, use a simpler logger
  static Logger getProductionLogger() {
    return Logger(printer: SimplePrinter(printTime: true));
  }
}
