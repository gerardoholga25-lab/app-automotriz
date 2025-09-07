import 'dart:io';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:path_provider/path_provider.dart';

class PDFHelper {
  static Future<void> exportarOrdenPDF({
    required String cliente,
    required String placa,
    required List<Map<String, dynamic>> trabajos,
    required double total,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Orden de Trabajo', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('Cliente: $cliente'),
              pw.Text('Vehículo: $placa'),
              pw.SizedBox(height: 10),
              pw.Table.fromTextArray(
                headers: ['Descripción', 'Cantidad', 'Precio', 'Descuento %', 'Total'],
                data: trabajos.map((t) => [
                  t['descripcion'],
                  t['cantidad'].toString(),
                  t['precio'].toStringAsFixed(2),
                  t['descuento'].toStringAsFixed(2),
                  t['total'].toStringAsFixed(2),
                ]).toList(),
              ),
              pw.SizedBox(height: 10),
              pw.Text('Total: \$${total.toStringAsFixed(2)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ],
          );
        },
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/Orden_$placa.pdf');
    await file.writeAsBytes(await pdf.save());
  }
}
