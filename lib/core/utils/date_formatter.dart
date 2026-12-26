import 'package:intl/intl.dart';

final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
final DateFormat _timeFormat = DateFormat('HH:mm');

/// Formate une date au format `dd/MM/yyyy à HH:mm`.
String formatDateTime(DateTime dateTime) {
  final local = dateTime.toLocal();
  return '${_dateFormat.format(local)} à ${_timeFormat.format(local)}';
}
