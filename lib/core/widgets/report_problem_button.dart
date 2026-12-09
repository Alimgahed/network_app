import 'package:flutter/material.dart';
import 'package:network_app/core/services/email_service.dart';

class ReportProblemButton extends StatefulWidget {
  final String? problemDetails;

  const ReportProblemButton({super.key, this.problemDetails});

  @override
  State<ReportProblemButton> createState() => _ReportProblemButtonState();
}

class _ReportProblemButtonState extends State<ReportProblemButton> {
  bool _isSending = false;

  Future<void> _handleSendReport() async {
    setState(() {
      _isSending = true;
    });

    try {
      // إرسال الإيميل
      await EmailService.sendProblemReport(
        problemDetails:
            widget.problemDetails ??
            'المستخدم قام بالتبليغ يدوياً عن طريق الزر',
      );

      // إظهار رسالة نجاح للمستخدم
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إرسال المشكلة بنجاح، شكراً لك!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      // إظهار رسالة خطأ
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('حدث خطأ أثناء الإرسال، حاول مرة أخرى.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: _isSending ? null : _handleSendReport,
      icon: _isSending
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.report_problem),
      label: Text(_isSending ? 'جاري الإرسال...' : 'إبلاغ عن مشكلة'),
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: Colors.redAccent, // لون الزرار
      ),
    );
  }
}
