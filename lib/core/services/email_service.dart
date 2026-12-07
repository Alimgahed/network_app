import 'dart:io';

import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class EmailService {
  static const String _email = 'miniawater9@gmail.com';

  // Use a NEW App Password (16 characters)
  static const String _appPassword = 'xdut odnb vory ulsu';

  static Future<void> sendProblemReport({
    required String problemDetails,
    String? additionalInfo,
  }) async {
    final smtpServer = SmtpServer(
      'smtp.gmail.com',
      port: 465,
      ssl: true, // SSL
      allowInsecure: false,
      username: _email,
      password: _appPassword.replaceAll(' ', ''),
    );

    final message = Message()
      ..from = Address(_email, 'Network Monitor')
      ..recipients.add('alimohamedmgahed112@gmail.com')
      ..subject = '⚠️ Network Monitor - Problem Report'
      ..text = '''
Network Monitor has detected a problem.

==================================

Problem Details:
$problemDetails

Additional Information:
${additionalInfo ?? "N/A"}

Time:
${DateTime.now()}

Machine:
${Platform.localHostname}

OS:
${Platform.operatingSystem} ${Platform.operatingSystemVersion}

==================================

This message was generated automatically.
''';

    try {
      print('📤 Connecting to Gmail SMTP...');

      final sendReport = await send(message, smtpServer);

      print('✅ Email sent successfully!');
      print(sendReport);
    } on MailerException catch (e) {
      print('❌ MailerException');

      for (final p in e.problems) {
        print('Code: ${p.code}');
        print('Message: ${p.msg}');
      }

      rethrow;
    } on SocketException catch (e, stack) {
      print('❌ SocketException');
      print('Message: ${e.message}');
      print('Address: ${e.address}');
      print('Port: ${e.port}');
      print(stack);
      rethrow;
    } catch (e, stack) {
      print('❌ Unknown Error');
      print('Type: ${e.runtimeType}');
      print(e);
      print(stack);
      rethrow;
    }
  }
}