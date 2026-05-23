import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:smart_expense_tracker/core/utils/currency_formatter.dart';
import 'package:smart_expense_tracker/core/utils/date_helpers.dart';
import 'package:smart_expense_tracker/models/category.dart';
import 'package:smart_expense_tracker/models/expense.dart';
import 'package:smart_expense_tracker/providers/auth_provider.dart';
import 'package:smart_expense_tracker/providers/expense_provider.dart';
import 'package:smart_expense_tracker/providers/theme_provider.dart';

/// PDF preview screen — generates and renders the full expense report.
class PdfPreviewScreen extends ConsumerWidget {
  const PdfPreviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(expensesStreamProvider);
    final userAsync = ref.watch(userProfileProvider);
    final currency = ref.watch(currencyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Report'),
      ),
      body: expensesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (expenses) {
          final profile = userAsync.value;
          return PdfPreview(
            build: (pageFormat) => _buildPdf(
              expenses: expenses,
              currency: currency,
              name: profile?.displayName ?? 'User',
              email: profile?.email ?? '',
              pageFormat: pageFormat,
            ),
            allowSharing: true,
            allowPrinting: true,
            initialPageFormat: PdfPageFormat.a4,
          );
        },
      ),
    );
  }

  /// Generates the PDF document as bytes.
  Future<Uint8List> _buildPdf({
    required List<Expense> expenses,
    required String currency,
    required String name,
    required String email,
    required PdfPageFormat pageFormat,
  }) async {
    final pdf = pw.Document();

    // Compute summary stats
    final totalSpent = expenses.fold(0.0, (s, e) => s + e.amount);
    final count = expenses.length;
    final days = expenses.isEmpty
        ? 1
        : expenses.first.date.difference(expenses.last.date).inDays + 1;
    final avgPerDay = days > 0 ? totalSpent / days : 0;

    // Category totals
    final categoryTotals = <String, double>{};
    for (final e in expenses) {
      categoryTotals[e.categoryId] =
          (categoryTotals[e.categoryId] ?? 0) + e.amount;
    }
    final topCategory = categoryTotals.isEmpty
        ? 'None'
        : categoryTotals.entries
            .reduce((a, b) => a.value > b.value ? a : b)
            .key;

    // Purple brand color
    final brandColor = PdfColor.fromHex('6C63FF');
    final now = DateTime.now();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: pageFormat,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          // ── Header ──────────────────────────────────────────────────────
          pw.Container(
            padding: const pw.EdgeInsets.all(20),
            decoration: pw.BoxDecoration(
              color: brandColor,
              borderRadius: pw.BorderRadius.circular(12),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  '💰 Smart Expense Tracker',
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Financial Report — ${DateHelpers.formatMonthYear(now)}',
                  style: const pw.TextStyle(color: PdfColor(1.0, 1.0, 1.0, 0.7), fontSize: 13),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 20),

          // ── User Info ────────────────────────────────────────────────────
          pw.Row(children: [
            pw.Text('Name: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Text(name),
            pw.SizedBox(width: 20),
            pw.Text('Email: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Text(email),
          ]),
          pw.Text(
            'Generated on: ${DateHelpers.formatFull(now)}',
            style: const pw.TextStyle(color: PdfColors.grey, fontSize: 11),
          ),
          pw.SizedBox(height: 20),
          pw.Divider(),

          // ── Summary Section ──────────────────────────────────────────────
          pw.Text('Summary',
              style: pw.TextStyle(
                  fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          _buildSummaryTable(
            totalSpent: totalSpent,
            count: count,
            topCategory: topCategory,
            avgPerDay: avgPerDay.toDouble(),
            currency: currency,
            brandColor: brandColor,
          ),
          pw.SizedBox(height: 20),

          // ── Category Breakdown ───────────────────────────────────────────
          pw.Text('Category Breakdown',
              style: pw.TextStyle(
                  fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          _buildCategoryTable(
              categoryTotals: categoryTotals,
              totalSpent: totalSpent,
              currency: currency,
              brandColor: brandColor),
          pw.SizedBox(height: 20),

          // ── Full Expense List ────────────────────────────────────────────
          pw.Text('All Expenses',
              style: pw.TextStyle(
                  fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          _buildExpenseTable(
              expenses: expenses,
              currency: currency,
              brandColor: brandColor),
        ],
        footer: (context) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Generated by Smart Expense Tracker',
              style: const pw.TextStyle(
                  color: PdfColors.grey, fontSize: 10),
            ),
            pw.Text(
              'Page ${context.pageNumber} of ${context.pagesCount}',
              style: const pw.TextStyle(
                  color: PdfColors.grey, fontSize: 10),
            ),
          ],
        ),
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildSummaryTable({
    required double totalSpent,
    required int count,
    required String topCategory,
    required double avgPerDay,
    required String currency,
    required PdfColor brandColor,
  }) {
    final rows = [
      ['Total Spent', CurrencyFormatter.formatAmount(totalSpent, currency)],
      ['Number of Expenses', '$count'],
      ['Top Category', topCategory],
      ['Average per Day', CurrencyFormatter.formatAmount(avgPerDay, currency)],
    ];

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      children: rows.map((row) {
        return pw.TableRow(children: [
          pw.Padding(
            padding: const pw.EdgeInsets.all(8),
            child: pw.Text(row[0],
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.all(8),
            child: pw.Text(row[1]),
          ),
        ]);
      }).toList(),
    );
  }

  pw.Widget _buildCategoryTable({
    required Map<String, double> categoryTotals,
    required double totalSpent,
    required String currency,
    required PdfColor brandColor,
  }) {
    final sorted = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      children: [
        // Header row
        pw.TableRow(
          decoration: pw.BoxDecoration(color: brandColor),
          children: [
            _headerCell('Category'),
            _headerCell('Total'),
            _headerCell('% of Spending'),
            _headerCell('# Transactions'),
          ],
        ),
        ...sorted.map((entry) {
          final cat = Category.defaults.firstWhere(
            (c) => c.id == entry.key,
            orElse: () => Category.defaults.last,
          );
          final pct = totalSpent > 0
              ? (entry.value / totalSpent * 100).toStringAsFixed(1)
              : '0.0';
          final txCount = 0; // TODO: compute per-category count if needed
          return pw.TableRow(children: [
            _dataCell('${cat.icon} ${cat.name}'),
            _dataCell(CurrencyFormatter.formatAmount(entry.value, currency)),
            _dataCell('$pct%'),
            _dataCell('—'),
          ]);
        }),
      ],
    );
  }

  pw.Widget _buildExpenseTable({
    required List<Expense> expenses,
    required String currency,
    required PdfColor brandColor,
  }) {
    final sorted = List.from(expenses)
      ..sort((a, b) => b.date.compareTo(a.date));

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      columnWidths: const {
        0: pw.FlexColumnWidth(2),
        1: pw.FlexColumnWidth(3),
        2: pw.FlexColumnWidth(2),
        3: pw.FlexColumnWidth(2),
      },
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: brandColor),
          children: [
            _headerCell('Date'),
            _headerCell('Title'),
            _headerCell('Category'),
            _headerCell('Amount'),
          ],
        ),
        ...sorted.map((e) {
          final cat = Category.defaults.firstWhere(
            (c) => c.id == e.categoryId,
            orElse: () => Category.defaults.last,
          );
          return pw.TableRow(children: [
            _dataCell(DateHelpers.formatShort(e.date)),
            _dataCell(e.title),
            _dataCell('${cat.icon} ${cat.name}'),
            _dataCell(CurrencyFormatter.formatAmount(e.amount, currency)),
          ]);
        }),
      ],
    );
  }

  pw.Widget _headerCell(String text) => pw.Padding(
        padding: const pw.EdgeInsets.all(8),
        child: pw.Text(
          text,
          style: pw.TextStyle(
            color: PdfColors.white,
            fontWeight: pw.FontWeight.bold,
            fontSize: 11,
          ),
        ),
      );

  pw.Widget _dataCell(String text) => pw.Padding(
        padding: const pw.EdgeInsets.all(8),
        child: pw.Text(text, style: const pw.TextStyle(fontSize: 10)),
      );
}
