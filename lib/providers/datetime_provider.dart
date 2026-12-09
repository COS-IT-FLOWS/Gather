import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateTimeProvider with ChangeNotifier {
  DateTime initialDate = DateTime.now();
  final TimeOfDay initialTime = const TimeOfDay(hour: 8, minute: 30);
  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = const TimeOfDay(hour: 8, minute: 30);

  void selectDate(DateTime date) {
    selectedDate = date;
    notifyListeners();
  }

  void selectTime(TimeOfDay time) {
    selectedTime = time;
    notifyListeners();
  }

  void setNow() {
    final now = DateTime.now();
    selectedDate = now;
    selectedTime = TimeOfDay.fromDateTime(now);
    notifyListeners();
  }

  void resetToDefault() {
    selectedDate = DateTime.now();
    selectedTime = const TimeOfDay(hour: 8, minute: 30);
    notifyListeners();
  }

  String getDateString(DateTime date) {
    final dateFormatter = DateFormat('MMM d');
    return dateFormatter.format(date);
  }

  String getFullDateString(DateTime date) {
    final dateFormatter = DateFormat('EEE, MMM d, y');
    return dateFormatter.format(date);
  }

  String getTimeString(TimeOfDay time) {
    final timeFormatter = DateFormat('hh:mm a');
    final today = DateTime.now();
    final formattedDate = DateTime(
      today.year,
      today.month,
      today.day,
      time.hour,
      time.minute,
    );
    return timeFormatter.format(formattedDate);
  }

  DateTime getSelectedDateTime() {
    return DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );
  }
}
