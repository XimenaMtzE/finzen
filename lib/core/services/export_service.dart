import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/transaction_model.dart';

class ExportService {
  static Future<Directory> _getExportDirectory() async {
    try {
      final externalDir = await getExternalStorageDirectory();
      if (externalDir != null) return externalDir;
    } catch (_) {}

    return await getApplicationDocumentsDirectory();
  }

  static Future<void> exportTransactionsToCsv(
    List<TransactionModel> transactions,
  ) async {
    final List<List<dynamic>> rows = [];

    rows.add(['Fecha', 'Título', 'Categoría', 'Tipo', 'Monto']);

    final dateFormatter = DateFormat('dd/MM/yyyy');

    for (final transaction in transactions) {
      final dateStr = dateFormatter.format(transaction.date);

      rows.add([
        dateStr,
        transaction.title,
        transaction.category,
        transaction.isExpense ? 'Gasto' : 'Ingreso',
        transaction.amount,
      ]);
    }

    final csv = const ListToCsvConverter().convert(rows);

    final directory = await _getExportDirectory();
    final file = File(
      '${directory.path}/finzen_export_${DateTime.now().millisecondsSinceEpoch}.csv',
    );

    await file.writeAsString('\ufeff$csv', encoding: utf8);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: 'Exportación de movimientos - FinZen',
      ),
    );
  }
}
