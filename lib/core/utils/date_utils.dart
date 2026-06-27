// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static String formatDateTime(DateTime dateTime) {
    return DateFormat('dd.MM.yyyy HH:mm').format(dateTime);
  }

  static String formatDate(DateTime dateTime) {
    return DateFormat('dd.MM.yyyy').format(dateTime);
  }

  static String formatTime(DateTime dateTime) {
    return DateFormat('HH:mm').format(dateTime);
  }

  static String formatRelative(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inMinutes < 1) {
      return 'Hozirgina';
    } else if (diff.inHours < 1) {
      return '${diff.inMinutes} daqiqa oldin';
    } else if (diff.inDays < 1) {
      return '${diff.inHours} soat oldin';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} kun oldin';
    } else {
      return formatDate(dateTime);
    }
  }

  static String formatForSchedule(DateTime dateTime) {
    return DateFormat('dd MMM, HH:mm').format(dateTime);
  }
}
