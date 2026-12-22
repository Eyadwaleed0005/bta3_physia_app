import 'dart:developer';

import 'package:bta3_physia/core/launcher/launcher.dart';
import 'package:url_launcher/url_launcher.dart';

final class WhatsApp implements Launcher {
  const WhatsApp();

  static const String _phoneNumber = '201061543567';

  @override
  Future<bool> callExternalPlatform({
    required String studentName,
    required String studentEmail,
    required String gradeName,
    required String courseName,
  }) async {
    final uri = Uri.https('wa.me', '/$_phoneNumber', {
      'text': _courseActivationMessage(
        studentName: studentName,
        studentEmail: studentEmail,
        gradeName: gradeName,
        courseName: courseName,
      ),
    });

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (launched) {
        return true;
      }

      return await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (error) {
      log('Could not launch WhatsApp: $error');
      return false;
    }
  }

  String _courseActivationMessage({
    required String studentName,
    required String studentEmail,
    required String gradeName,
    required String courseName,
  }) {
    final normalizedStudentName = studentName.trim();
    final normalizedStudentEmail = studentEmail.trim();
    final normalizedGradeName = gradeName.trim();
    final normalizedCourseName = courseName.trim();

    return 'السلام عليكم، أنا الطالب $normalizedStudentName'
        '${normalizedGradeName.isEmpty ? '' : ' من $normalizedGradeName'}.\n'
        'أرغب في تفعيل كورس «$normalizedCourseName».\n'
        '${normalizedStudentEmail.isEmpty ? '' : 'الإيميل: $normalizedStudentEmail\n'}';
  }
}
