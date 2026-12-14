import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:file_saver/file_saver.dart';

import '../../providers/selected_institute_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/payment_model.dart';
import '../../models/student_model.dart';
import '../../widgets/dialogs/app_message_dialog.dart';

import 'package:provider/provider.dart';

import '../../providers/refund_provider.dart';

class ReceiptDetailsScreen extends StatelessWidget {
  final StudentPayment? payment;
  final StudentModel? student;
  final PaymentReceipt? apiReceipt;

  const ReceiptDetailsScreen({
    super.key,
    this.payment,
    this.student,
    this.apiReceipt,
  }) : assert(payment != null || apiReceipt != null);

  String _money(double amount) {
    return amount.toStringAsFixed(amount == amount.roundToDouble() ? 0 : 2);
  }

  String _methodLabel(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
        return 'Cash';
      case 'card':
        return 'Card';
      case 'banktransfer':
      case 'bank_transfer':
        return 'Bank transfer';
      case 'online':
        return 'Online';
      case 'cheque':
        return 'Cheque';
      default:
        return method;
    }
  }

  Future<void> _downloadApiReceipt(
    BuildContext context,
    PaymentReceipt receipt,
  ) async {
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(35),
          build: (pdfContext) => [
            pw.Center(
              child: pw.Text(
                'PAYMENT RECEIPT',
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 12),

            if (receipt.instituteName != null)
              pw.Center(
                child: pw.Text(
                  receipt.instituteName!,
                  style: pw.TextStyle(
                    fontSize: 15,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),

            if (receipt.instituteAddress != null)
              pw.Center(child: pw.Text(receipt.instituteAddress!)),

            if (receipt.instituteContact != null)
              pw.Center(child: pw.Text(receipt.instituteContact!)),

            pw.SizedBox(height: 18),
            pw.Divider(),

            _pdfRow('Receipt No.', receipt.receiptNo),
            _pdfRow('Date', receipt.paymentDate),
            _pdfRow('Student', receipt.studentName),
            _pdfRow('Student No.', receipt.studentNo),
            _pdfRow('Student Code', receipt.studentCode),

            pw.SizedBox(height: 15),
            pw.Text(
              'PAYMENT BREAKDOWN',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),

            if (receipt.lines.isEmpty)
              pw.Text('No payment line details available.')
            else
              pw.TableHelper.fromTextArray(
                headers: ['Description', 'Fee Type', 'Amount'],
                data: receipt.lines.map((line) {
                  return [
                    line.description,
                    line.feeType,
                    'Rs. ${_money(line.amount)}',
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                cellStyle: const pw.TextStyle(fontSize: 9),
                border: pw.TableBorder.all(color: PdfColors.grey400),
                cellAlignment: pw.Alignment.centerLeft,
              ),

            pw.SizedBox(height: 12),
            pw.Divider(),

            _pdfRow('TOTAL', 'Rs. ${_money(receipt.amount)}', bold: true),
            _pdfRow('Refunded', 'Rs. ${_money(receipt.refundedAmount)}'),
            _pdfRow('Payment Status', receipt.status),
            _pdfRow('Payment Method', _methodLabel(receipt.method)),

            if (receipt.reference != null && receipt.reference!.isNotEmpty)
              _pdfRow('Reference', receipt.reference!),

            if (receipt.collectedByName.isNotEmpty)
              _pdfRow('Collected By', receipt.collectedByName),

            if (receipt.balanceAfter != null)
              _pdfRow(
                'Balance After Payment',
                'Rs. ${_money(receipt.balanceAfter!)}',
                bold: true,
              ),

            if (receipt.refunds.isNotEmpty) ...[
              pw.SizedBox(height: 18),
              pw.Text(
                'REFUND HISTORY',
                style: pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),

              ...receipt.refunds.map(
                (refund) => pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _pdfRow('Refund No.', refund.refundNo),
                    _pdfRow('Amount', 'Rs. ${_money(refund.amount)}'),
                    _pdfRow('Type', refund.refundType),
                    _pdfRow('Status', refund.status),
                    _pdfRow('Reason', refund.reason),
                    _pdfRow('Requested Date', refund.requestedDate),
                    if (refund.approvedDate != null)
                      _pdfRow('Approved Date', refund.approvedDate!),
                    if (refund.processedDate != null)
                      _pdfRow('Processed Date', refund.processedDate!),
                    if (refund.approvedByName != null)
                      _pdfRow('Approved By', refund.approvedByName!),
                    pw.Divider(),
                  ],
                ),
              ),
            ],

            pw.SizedBox(height: 25),
            pw.Center(
              child: pw.Text(
                'Thank you for your payment.',
                style: const pw.TextStyle(fontSize: 11),
              ),
            ),
          ],
        ),
      );

      final receiptName = receipt.receiptNo.replaceAll(
        RegExp(r'[^A-Za-z0-9_-]'),
        '_',
      );

      // await FileSaver.instance.saveAs(
      //   name: 'Receipt_$receiptName',
      //   bytes: await pdf.save(),
      //   fileExtension: 'pdf',
      //   mimeType: MimeType.pdf,
      //   dialogTitle: 'Save Payment Receipt',
      // );

      final pdfBytes = await pdf.save();

      debugPrint('========== RECEIPT PDF DEBUG ==========');
      debugPrint('PDF SIZE: ${pdfBytes.length} bytes');
      debugPrint('PDF HEADER: ${String.fromCharCodes(pdfBytes.take(5))}');
      debugPrint('RECEIPT NAME: $receiptName');

      if (pdfBytes.isEmpty) {
        throw Exception('Generated receipt PDF is empty.');
      }

      if (String.fromCharCodes(pdfBytes.take(5)) != '%PDF-') {
        throw Exception('Generated file is not a valid PDF.');
      }

      final savedUri = await FileSaver.instance.saveToDownloads(
        name: 'Receipt_$receiptName',
        bytes: pdfBytes,
        fileExtension: 'pdf',
        mimeType: MimeType.pdf,
      );

      debugPrint('SAVED RECEIPT URI: $savedUri');

      if (savedUri == null || savedUri.isEmpty) {
        throw Exception('Unable to save receipt to Downloads.');
      }

      if (!context.mounted) return;

      AppMessageDialog.show(
        context,
        title: 'Success',
        message: 'Receipt PDF saved successfully.',
        type: AppMessageType.success,
      );
    } catch (error) {
      if (!context.mounted) return;

      AppMessageDialog.show(
        context,
        title: 'Download Failed',
        message: 'Unable to download receipt: $error',
        type: AppMessageType.error,
      );
    }
  }

  Future<void> _showRequestRefundDialog(
    BuildContext context,
    PaymentReceipt receipt,
  ) async {
    if (!context.read<SelectedInstituteProvider>().canCreateModule(
      'Payments',
    )) {
      AppMessageDialog.show(
        context,
        title: 'Permission Denied',
        message: 'You do not have permission to request refunds.',
        type: AppMessageType.error,
      );
      return;
    }
    String amountText = '';
    String reasonText = '';

    String refundType = 'Refund';
    String? validationError;

    final remainingAmount = (receipt.amount - receipt.refundedAmount)
        .clamp(0.0, double.infinity)
        .toDouble();

    if (remainingAmount <= 0) {
      AppMessageDialog.show(
        context,
        title: 'Refund Unavailable',
        message: 'No refundable amount remains for this receipt.',
        type: AppMessageType.warning,
      );
      return;
    }

    final refundProvider = context.read<RefundProvider>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Request Refund'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Receipt: ${receipt.receiptNo}'),
                    const SizedBox(height: 6),
                    Text(
                      'Remaining amount: Rs. ${_money(remainingAmount)}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      initialValue: refundType,
                      decoration: const InputDecoration(
                        labelText: 'Request type',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Refund',
                          child: Text('Refund'),
                        ),
                        DropdownMenuItem(
                          value: 'Adjustment',
                          child: Text('Adjustment'),
                        ),
                      ],
                      onChanged: refundProvider.isSubmitting
                          ? null
                          : (value) {
                              if (value != null) {
                                setDialogState(() {
                                  refundType = value;
                                });
                              }
                            },
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (value) {
                        amountText = value;
                      },
                      decoration: const InputDecoration(
                        labelText: 'Amount (Rs.)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      maxLines: 3,
                      onChanged: (value) {
                        reasonText = value;
                      },
                      decoration: const InputDecoration(
                        labelText: 'Reason',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                    ),

                    if (validationError != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        validationError!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: refundProvider.isSubmitting
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: refundProvider.isSubmitting
                      ? null
                      : () async {
                          final amount = double.tryParse(amountText.trim());
                          final reason = reasonText.trim();
                          if (amount == null || amount <= 0) {
                            setDialogState(() {
                              validationError = 'Please enter a valid amount.';
                            });
                            return;
                          }

                          if (amount > remainingAmount) {
                            setDialogState(() {
                              validationError =
                                  'Amount cannot exceed the remaining amount.';
                            });
                            return;
                          }

                          if (reason.isEmpty) {
                            setDialogState(() {
                              validationError = 'Please enter a reason.';
                            });
                            return;
                          }

                          setDialogState(() {
                            validationError = null;
                          });

                          try {
                            await refundProvider.requestRefund(
                              paymentId: receipt.id,
                              refundType: refundType,
                              amount: amount,
                              reason: reason,
                            );

                            if (!dialogContext.mounted) return;

                            Navigator.pop(dialogContext);

                            AppMessageDialog.show(
                              context,
                              title: 'Success',
                              message: 'Refund request submitted successfully.',
                              type: AppMessageType.success,
                            );
                          } catch (error) {
                            if (!dialogContext.mounted) return;

                            setDialogState(() {
                              validationError = error.toString().replaceFirst(
                                'Exception: ',
                                '',
                              );
                            });
                          }
                        },
                  child: refundProvider.isSubmitting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Submit Request'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  pw.Widget _pdfRow(String label, String value, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Text(
              label,
              style: pw.TextStyle(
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
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                color: AppColors.authHeading,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 11,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                color: AppColors.authHeading,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.authHeading,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canViewPayments = context
        .watch<SelectedInstituteProvider>()
        .canViewModule('Payments');

    if (!canViewPayments) {
      return const Scaffold(
        body: Center(
          child: Text('You do not have permission to view payments.'),
        ),
      );
    }
    if (apiReceipt != null) {
      return _buildApiReceipt(context, apiReceipt!);
    }

    return _buildDemoReceipt(context);
  }

  Widget _buildApiReceipt(BuildContext context, PaymentReceipt receipt) {
    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        title: Text(
          receipt.receiptNo,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),

        actions: [
          if (context.watch<SelectedInstituteProvider>().canCreateModule(
            'Payments',
          ))
            IconButton(
              tooltip: 'Request Refund',
              icon: const Icon(Icons.currency_exchange),
              onPressed: () => _showRequestRefundDialog(context, receipt),
            ),
          IconButton(
            tooltip: 'Download Receipt',
            icon: const Icon(Icons.download),
            onPressed: () => _downloadApiReceipt(context, receipt),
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
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              children: [
                const Text(
                  'Payment Receipt',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.authHeading,
                  ),
                ),
                const SizedBox(height: 6),

                if (receipt.instituteName != null)
                  Text(
                    receipt.instituteName!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.authHeading,
                    ),
                  ),

                if (receipt.instituteAddress != null)
                  Text(
                    receipt.instituteAddress!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.authIcon,
                    ),
                  ),

                if (receipt.instituteContact != null)
                  Text(
                    receipt.instituteContact!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.authIcon,
                    ),
                  ),

                const SizedBox(height: 18),
                const Divider(),

                _detailRow('Receipt', receipt.receiptNo),
                _detailRow('Date', receipt.paymentDate),
                _detailRow('Student', receipt.studentName),
                _detailRow('Student No.', receipt.studentNo),
                _detailRow('Student Code', receipt.studentCode),

                const SizedBox(height: 12),
                const Divider(),

                _sectionTitle('Payment breakdown'),
                const SizedBox(height: 10),

                if (receipt.lines.isEmpty)
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'No payment line details available.',
                      style: TextStyle(fontSize: 11, color: AppColors.authIcon),
                    ),
                  )
                else
                  ...receipt.lines.map(
                    (line) => Column(
                      children: [
                        _detailRow(
                          line.description,
                          'Rs. ${_money(line.amount)}',
                        ),
                        _detailRow('Fee type', line.feeType),
                        _detailRow('Fee status', line.feeStatus),
                        if (line.feeBalance > 0)
                          _detailRow(
                            'Fee balance',
                            'Rs. ${_money(line.feeBalance)}',
                          ),
                      ],
                    ),
                  ),

                const Divider(),

                _detailRow(
                  'TOTAL',
                  'Rs. ${_money(receipt.amount)}',
                  bold: true,
                ),
                _detailRow('Refunded', 'Rs. ${_money(receipt.refundedAmount)}'),
                _detailRow('Payment status', receipt.status),
                _detailRow('Paid by', _methodLabel(receipt.method)),

                if (receipt.reference != null && receipt.reference!.isNotEmpty)
                  _detailRow('Reference', receipt.reference!),

                if (receipt.collectedByName.isNotEmpty)
                  _detailRow('Collected by', receipt.collectedByName),

                if (receipt.balanceAfter != null)
                  _detailRow(
                    'Balance after payment',
                    'Rs. ${_money(receipt.balanceAfter!)}',
                    bold: true,
                  ),

                if (receipt.refunds.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Divider(),
                  _sectionTitle('Refund history'),
                  const SizedBox(height: 10),

                  ...receipt.refunds.map(
                    (refund) => Column(
                      children: [
                        _detailRow('Refund No.', refund.refundNo),
                        _detailRow('Amount', 'Rs. ${_money(refund.amount)}'),
                        _detailRow('Type', refund.refundType),
                        _detailRow('Status', refund.status),
                        _detailRow('Reason', refund.reason),
                        _detailRow('Requested date', refund.requestedDate),
                        if (refund.approvedDate != null)
                          _detailRow('Approved date', refund.approvedDate!),
                        if (refund.processedDate != null)
                          _detailRow('Processed date', refund.processedDate!),
                        if (refund.approvedByName != null)
                          _detailRow('Approved by', refund.approvedByName!),
                        const Divider(),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 12),
                const Text(
                  'Thank you for your payment.',
                  style: TextStyle(fontSize: 11, color: AppColors.authIcon),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDemoReceipt(BuildContext context) {
    final demoPayment = payment!;

    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        title: Text(
          demoPayment.receiptNumber,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              children: [
                const Text(
                  'Payment Receipt',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.authHeading,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Institute ID: ${demoPayment.instituteId}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.authIcon,
                  ),
                ),
                const SizedBox(height: 18),
                const Divider(),

                _detailRow('Receipt', demoPayment.receiptNumber),
                _detailRow(
                  'Date',
                  '${demoPayment.paidAt.day}/'
                      '${demoPayment.paidAt.month}/'
                      '${demoPayment.paidAt.year}',
                ),
                _detailRow(
                  'Student',
                  student?.name ?? 'Student #${demoPayment.studentId}',
                ),

                if (student != null)
                  _detailRow('Student No.', student!.studentCode),

                const SizedBox(height: 12),
                const Divider(),

                _sectionTitle('Payment breakdown'),
                const SizedBox(height: 10),

                ...demoPayment.allocations.map(
                  (allocation) => _detailRow(
                    'Charge #${allocation.chargeId}',
                    'Rs. ${_money(allocation.amount)}',
                  ),
                ),

                const Divider(),

                _detailRow(
                  'TOTAL',
                  'Rs. ${_money(demoPayment.amount)}',
                  bold: true,
                ),

                const SizedBox(height: 8),
                _detailRow('Paid by', _methodLabel(demoPayment.method)),

                if (demoPayment.referenceNumber != null &&
                    demoPayment.referenceNumber!.isNotEmpty)
                  _detailRow('Reference', demoPayment.referenceNumber!),

                const SizedBox(height: 12),
                const Text(
                  'Thank you for your payment.',
                  style: TextStyle(fontSize: 11, color: AppColors.authIcon),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
