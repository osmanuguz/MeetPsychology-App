import 'package:url_launcher/url_launcher.dart';
import '../models/appointment.dart';

Future<bool> openVideoSession(Appointment appt) async {
  final room = 'MeetPsychology-${appt.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '')}';
  final uri = Uri.parse('https://meet.jit.si/$room');
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

Future<bool> openGoogleCalendarEvent(Appointment appt) async {
  // Parse YYYY-MM-DD and HH:mm safely
  final cleanDate = appt.tarih.replaceAll('-', '');
  final cleanTime = appt.saat.replaceAll(':', '').padRight(4, '0');
  final start = '${cleanDate}T${cleanTime}00';
  final hour = int.tryParse(cleanTime.substring(0, 2)) ?? 10;
  final endHour = (hour + 1).toString().padLeft(2, '0');
  final end = '${cleanDate}T$endHour${cleanTime.substring(2, 4)}00';

  final uri = Uri.https('calendar.google.com', '/calendar/render', {
    'action': 'TEMPLATE',
    'text': 'MeetPsychology Seans: ${appt.uzmanAd}',
    'dates': '$start/$end',
    'details': 'MeetPsychology Online Psikolojik Danışmanlık Seansı (${appt.uzmanAd}).',
  });
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}
