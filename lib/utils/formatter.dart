import 'package:intl/intl.dart';

String formatDateTime(DateTime dt) {
  return DateFormat('dd/MM/yyyy HH:mm').format(dt);
}

String formatDuration(double hours) {
  final totalSeconds = (hours * 3600).toInt();
  final days = totalSeconds ~/ 86400;
  final hoursLeft = (totalSeconds % 86400) ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;

  return "${days} hari ${hoursLeft} jam ${minutes} menit ${seconds} detik";
}
