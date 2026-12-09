import 'dart:io';
import 'dart:developer' as developer;

import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:network_app/core/services/link_report_template.dart';
import 'package:network_app/features/links/domain/entities/link_entity.dart';

class EmailService {
  static const String _email = 'miniawater9@gmail.com';
  static const String senderAddress = _email;
  static const String reportRecipient = 'psupport@te.eg';
  static const List<String> reportCc = ['h.elgepaly@yahoo.com', 'asmaariad883@gmail.com', 'taha.ahmed@hcww.com.eg'];

  // Use a NEW App Password (16 characters)
  static const String _appPassword = 'xdut odnb vory ulsu';

  static Future<void> sendProblemReport({
    required String problemDetails,
    String? additionalInfo,
  }) async {
    final message = Message()
      ..from = Address(_email, 'Network Monitor')
      ..recipients.add(reportRecipient)
      ..ccRecipients.addAll(reportCc)
      ..subject = '⚠️ Network Monitor - Problem Report'
      ..text =
          '''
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

    await _sendMessage(message);
  }

  static Message createLinkProblemMessage(LinkEntity link) => Message()
    ..from = Address(senderAddress, 'Network Monitor')
    ..recipients.add(reportRecipient)
      ..ccRecipients.addAll(reportCc)
    ..subject = LinkReportTemplate.subject(link)
    ..text = LinkReportTemplate.body(link);

  static Future<void> sendLinkProblemReport(LinkEntity link) =>
      _sendMessage(createLinkProblemMessage(link));

  static Future<void> _sendMessage(Message message) async {
    final smtpServer = SmtpServer(
      'smtp.gmail.com',
      port: 465,
      ssl: true, // SSL
      allowInsecure: false,
      username: _email,
      password: _appPassword.replaceAll(' ', ''),
    );

    try {
      developer.log('📤 Connecting to Gmail SMTP...');

      final sendReport = await send(message, smtpServer);

      developer.log('✅ Email sent successfully!');
      developer.log(sendReport.toString());
    } on MailerException catch (e) {
      developer.log('❌ MailerException');

      for (final p in e.problems) {
        developer.log('Code: ${p.code}');
        developer.log('Message: ${p.msg}');
      }

      rethrow;
    } on SocketException catch (e, stack) {
      developer.log('❌ SocketException');
      developer.log('Message: ${e.message}');
      developer.log('Address: ${e.address}');
      developer.log('Port: ${e.port}');
      developer.log(stack.toString());
      rethrow;
    } catch (e, stack) {
      developer.log('❌ Unknown Error');
      developer.log('Type: ${e.runtimeType}');
      developer.log(e.toString());
      developer.log(stack.toString());
      rethrow;
    }
  }
}
