import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:file_saver/file_saver.dart';

import '../../core/services/expense_service.dart';
import '../../providers/selected_institute_provider.dart';
import '../../widgets/dialogs/app_message_dialog.dart';
import '../../providers/expense_category_provider.dart';
import 'add_expense_screen.dart';
import '../../core/theme/app_colors.dart';

class ExpenseDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> expense;

  final ExpenseCategoryProvider categoryProvider;

  const ExpenseDetailsScreen({
    super.key,
    required this.expense,
    required this.categoryProvider,
  });

  @override
  Widget build(BuildContext context) {
    final name = expense['name']?.toString() ?? '-';
    final category = expense['category']?.toString() ?? '-';
    final amount = (expense['amount'] as num?)?.toDouble() ?? 0.0;
    final date = expense['date']?.toString() ?? '-';
    final description = expense['description']?.toString() ?? '';
    final reason = expense['reason']?.toString() ?? '';
    final paymentMethod = expense['paymentMethod']?.toString() ?? '';
    final reference = expense['reference']?.toString() ?? '';

    final recordedBy = expense['recordedBy']?.toString() ?? 'Not available';

    final recordedAt = expense['recordedAt'] is DateTime
        ? expense['recordedAt'] as DateTime
        : null;

    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        elevation: 0,
        title: const Text(
          'Expense Details',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.authHeading,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Download Receipt',
            icon: const Icon(Icons.download),
            onPressed: () => _downloadExpenseReceipt(context),
          ),
          IconButton(
            tooltip: 'Edit expense',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              final updatedExpense = await Navigator.push<Map<String, dynamic>>(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider.value(
                    value: categoryProvider,
                    child: AddExpenseScreen(expense: expense),
                  ),
                ),
              );

              if (updatedExpense != null && context.mounted) {
                Navigator.pop(context, updatedExpense);
              }
            },
          ),
          IconButton(
            tooltip: 'Delete expense',
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('Delete expense?'),
                  content: const Text(
                    'Are you sure you want to delete this expense? '
                    'This action cannot be undone.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, true),
                      child: const Text(
                        'Delete',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );

              if (confirmed != true || !context.mounted) return;

              final expenseId = expense['id']?.toString();

              if (expenseId == null || expenseId.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Expense ID not found.')),
                );
                return;
              }

              try {
                await ExpenseService().deleteExpense(expenseId);

                if (!context.mounted) return;

                Navigator.pop(context, {'_deleted': true});
              } catch (e) {
                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to delete expense: $e')),
                );
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.profileDivider),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: AppColors.moduleIconBackground,
                  child: const Icon(
                    Icons.receipt_long_outlined,
                    color: AppColors.primary,
                    size: 25,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.authHeading,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  amount.toStringAsFixed(2),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.authIcon,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'Expense information',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.authHeading,
            ),
          ),
          const SizedBox(height: 12),

          _detailCard([
            _detailRow('Expense name', name),
            _detailRow('Category', category),
            _detailRow('Amount', amount.toStringAsFixed(2)),
            _detailRow('Expense date', date),
            _detailRow('Recorded by', recordedBy),
            if (recordedAt != null)
              _detailRow(
                'Recorded date',
                '${recordedAt.day.toString().padLeft(2, '0')}/'
                    '${recordedAt.month.toString().padLeft(2, '0')}/'
                    '${recordedAt.year}',
              ),
            if (recordedAt != null)
              _detailRow(
                'Recorded time',
                '${recordedAt.hour.toString().padLeft(2, '0')}:'
                    '${recordedAt.minute.toString().padLeft(2, '0')}',
              ),
            if (description.isNotEmpty) _detailRow('Description', description),
            if (category == 'Other' && reason.isNotEmpty)
              _detailRow('Reason', reason),
            if (paymentMethod.isNotEmpty)
              _detailRow('Payment method', paymentMethod),
            if (reference.isNotEmpty) _detailRow('Reference number', reference),
          ]),
        ],
      ),
    );
  }

  Future<void> _downloadExpenseReceipt(BuildContext context) async {
    try {
      final name = expense['name']?.toString() ?? '-';
      final category = expense['category']?.toString() ?? '-';
      final amount = (expense['amount'] as num?)?.toDouble() ?? 0.0;
      final date = expense['date']?.toString() ?? '-';
      final description = expense['description']?.toString() ?? '';
      final reason = expense['reason']?.toString() ?? '';
      final paymentMethod = expense['paymentMethod']?.toString() ?? '';
      final reference = expense['reference']?.toString() ?? '';
      final recordedBy = expense['recordedBy']?.toString() ?? 'Not available';

      final recordedAt = expense['recordedAt'] is DateTime
          ? expense['recordedAt'] as DateTime
          : null;

      final institute = context
          .read<SelectedInstituteProvider>()
          .selectedInstitute;

      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(35),
          build: (pdfContext) => [
            pw.Center(
              child: pw.Text(
                'EXPENSE RECEIPT',
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 12),

            pw.Center(
              child: pw.Text(
                institute.name,
                style: pw.TextStyle(
                  fontSize: 15,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),

            if (institute.company.isNotEmpty)
              pw.Center(child: pw.Text(institute.company)),

            pw.SizedBox(height: 18),
            pw.Divider(),

            _pdfExpenseRow('Expense', name),
            _pdfExpenseRow('Date', date),
            _pdfExpenseRow('Recorded by', recordedBy),
            _pdfExpenseRow('Category', category),

            if (recordedAt != null) ...[
              _pdfExpenseRow(
                'Recorded date',
                '${recordedAt.day.toString().padLeft(2, '0')}/'
                    '${recordedAt.month.toString().padLeft(2, '0')}/'
                    '${recordedAt.year}',
              ),
              _pdfExpenseRow(
                'Recorded time',
                '${recordedAt.hour.toString().padLeft(2, '0')}:'
                    '${recordedAt.minute.toString().padLeft(2, '0')}',
              ),
            ],

            pw.SizedBox(height: 15),
            pw.Divider(),

            pw.Text(
              'EXPENSE BREAKDOWN',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),

            if (description.isNotEmpty)
              _pdfExpenseRow('Description', description),

            if (category == 'Other' && reason.isNotEmpty)
              _pdfExpenseRow('Reason', reason),

            if (paymentMethod.isNotEmpty)
              _pdfExpenseRow('Payment method', paymentMethod),

            if (reference.isNotEmpty) _pdfExpenseRow('Reference', reference),

            pw.SizedBox(height: 12),
            pw.Divider(),

            _pdfExpenseRow(
              'TOTAL',
              'Rs. ${amount.toStringAsFixed(2)}',
              bold: true,
            ),

            pw.SizedBox(height: 25),
            pw.Center(
              child: pw.Text(
                'Expense Receipt',
                style: const pw.TextStyle(fontSize: 11),
              ),
            ),
          ],
        ),
      );

      final safeName = name.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');

      await FileSaver.instance.saveAs(
        name: 'Expense_Receipt_$safeName',
        bytes: await pdf.save(),
        fileExtension: 'pdf',
        mimeType: MimeType.pdf,
        dialogTitle: 'Save Expense Receipt',
      );

      if (!context.mounted) return;

      AppMessageDialog.show(
        context,
        title: 'Success',
        message: 'Expense receipt saved successfully.',
        type: AppMessageType.success,
      );
    } catch (error) {
      if (!context.mounted) return;

      AppMessageDialog.show(
        context,
        title: 'Download Failed',
        message: 'Unable to download expense receipt: $error',
        type: AppMessageType.error,
      );
    }
  }

  pw.Widget _pdfExpenseRow(String label, String value, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              ),
            ),
          ),
          pw.SizedBox(width: 15),
          pw.Expanded(
            child: pw.Text(
              value,
              textAlign: pw.TextAlign.right,
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.profileDivider),
      ),
      child: Column(children: children),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.authIcon),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.authHeading,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
