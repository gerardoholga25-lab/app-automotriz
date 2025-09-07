import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import '../database/db_helper.dart';
import 'vehiculos_screen.dart';

class OrdenTrabajoScreen extends StatefulWidget {
  const OrdenTrabajoScreen({super.key});

  @override
  State<OrdenTrabajoScreen> createState() => _OrdenTrabajoScreenState();
}

class _OrdenTrabajoScreenState extends State<OrdenTrabajoScreen> {
  List<Map<String, dynamic>> ordenes = [];
  List<Map<String, dynamic>> servicios = [];

  // Datos del cliente y vehículo
  final clienteController = TextEditingController();
  final cedulaController = TextEditingController();
  final correoController = TextEditingController();
  final telefonoController = TextEditingController();
  final placaController = TextEditingController();
  final modeloController = TextEditingController();

  // Campos de servicios
  final servicioController = TextEditingController();
  final cantidadController = TextEditingController();
  final precioController = TextEditingController();
  final descuentoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarOrdenes();
  }

  void cargarOrdenes() async {
    final lista = await DBHelper().obtenerOrdenes();
    setState(() {
      ordenes = lista;
    });
  }

  void limpiarCampos() {
    clienteController.clear();
    cedulaController.clear();
    correoController.clear();
    telefonoController.clear();
    placaController.clear();
    modeloController.clear();
    servicioController.clear();
    cantidadController.clear();
    precioController.clear();
    descuentoController.clear();
    servicios.clear();
  }

  void importarVehiculo(Map<String, dynamic> vehiculo) {
    setState(() {
      clienteController.text = vehiculo['cliente'] ?? '';
      cedulaController.text = vehiculo['cedula'] ?? '';
      correoController.text = vehiculo['correo'] ?? '';
      telefonoController.text = vehiculo['telefono'] ?? '';
      placaController.text = vehiculo['placa'] ?? '';
      modeloController.text = vehiculo['modelo'] ?? '';
    });
  }

  void agregarServicio() {
    final desc = servicioController.text;
    final cant = double.tryParse(cantidadController.text) ?? 0;
    final precio = double.tryParse(precioController.text) ?? 0;
    final descPorc = double.tryParse(descuentoController.text) ?? 0;
    final total = cant * precio * (1 - descPorc / 100);

    setState(() {
      servicios.add({
        'descripcion': desc,
        'cantidad': cant,
        'precio': precio,
        'descuento': descPorc,
        'total': total,
      });
      servicioController.clear();
      cantidadController.clear();
      precioController.clear();
      descuentoController.clear();
    });
  }

  double calcularTotal() {
    double total = 0;
    for (var s in servicios) total += s['total'];
    return total;
  }

  void eliminarServicio(int index) {
    setState(() {
      servicios.removeAt(index);
    });
  }

  void guardarOrden() async {
    if (clienteController.text.isEmpty ||
        placaController.text.isEmpty ||
        servicios.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Complete cliente, vehículo y servicios')),
      );
      return;
    }

    await DBHelper().insertarOrden({
      'cliente': clienteController.text,
      'cedula': cedulaController.text,
      'correo': correoController.text,
      'telefono': telefonoController.text,
      'placa': placaController.text,
      'modelo': modeloController.text,
      'fecha': DateTime.now().toIso8601String(),
      'total': calcularTotal(),
      'servicios': servicios.map((s) => s).toList(),
    });

    limpiarCampos();
    cargarOrdenes();
  }

  void exportarPDF(Map<String, dynamic> orden) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => pw.Container(
          padding: const pw.EdgeInsets.all(20),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("ORDEN DE TRABAJO",
                  style: pw.TextStyle(
                      fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 20),
              pw.Text("Cliente: ${orden['cliente']}"),
              pw.Text("Cédula: ${orden['cedula']}"),
              pw.Text("Correo: ${orden['correo']}"),
              pw.Text("Teléfono: ${orden['telefono']}"),
              pw.SizedBox(height: 10),
              pw.Text("Vehículo: ${orden['placa']} - ${orden['modelo']}"),
              pw.SizedBox(height: 20),
              pw.Text("Servicios:",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Table.fromTextArray(
                headers: ['Servicio', 'Cantidad', 'Precio', 'Desc.%', 'Total'],
                data: (orden['servicios'] as List<dynamic>)
                    .map((s) => [
                          s['descripcion'],
                          s['cantidad'].toString(),
                          s['precio'].toStringAsFixed(2),
                          '${s['descuento']}%',
                          s['total'].toStringAsFixed(2),
                        ])
                    .toList(),
                border: pw.TableBorder.all(width: 0.5),
                headerStyle: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration:
                    const pw.BoxDecoration(color: PdfColors.grey800),
              ),
              pw.SizedBox(height: 15),
              pw.Align(
                  alignment: pw.Alignment.centerRight,
                  child: pw.Text(
                      "TOTAL: \$${orden['total'].toStringAsFixed(2)}",
                      style: pw.TextStyle(
                          fontSize: 16, fontWeight: pw.FontWeight.bold))),
            ],
          ),
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  void mostrarFormulario() {
    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setStateDialog) => Dialog(
            insetPadding: const EdgeInsets.all(8),
            child: SizedBox(
              width: double.infinity,
              height: MediaQuery.of(context).size.height * 0.95,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ElevatedButton.icon(
                              icon: const Icon(Icons.directions_car),
                              label: const Text('Importar Vehículo'),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => VehiculosScreen(
                                      onSeleccionarVehiculo: (v) {
                                        importarVehiculo(v);
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 10),
                            TextField(
                                controller: clienteController,
                                decoration:
                                    const InputDecoration(labelText: 'Cliente')),
                            TextField(
                                controller: cedulaController,
                                decoration:
                                    const InputDecoration(labelText: 'Cédula')),
                            TextField(
                                controller: correoController,
                                decoration:
                                    const InputDecoration(labelText: 'Correo')),
                            TextField(
                                controller: telefonoController,
                                decoration:
                                    const InputDecoration(labelText: 'Teléfono')),
                            TextField(
                                controller: placaController,
                                decoration:
                                    const InputDecoration(labelText: 'Placa')),
                            TextField(
                                controller: modeloController,
                                decoration:
                                    const InputDecoration(labelText: 'Modelo')),
                            const SizedBox(height: 15),
                            const Text("Agregar Servicios",
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            TextField(
                                controller: servicioController,
                                decoration: const InputDecoration(
                                    labelText: 'Descripción del servicio')),
                            TextField(
                                controller: cantidadController,
                                keyboardType: TextInputType.number,
                                decoration:
                                    const InputDecoration(labelText: 'Cantidad')),
                            TextField(
                                controller: precioController,
                                keyboardType: TextInputType.number,
                                decoration:
                                    const InputDecoration(labelText: 'Precio')),
                            TextField(
                                controller: descuentoController,
                                keyboardType: TextInputType.number,
                                decoration:
                                    const InputDecoration(labelText: 'Descuento %')),
                            const SizedBox(height: 10),
                            ElevatedButton(
                                onPressed: () {
                                  setStateDialog(() => agregarServicio());
                                },
                                child: const Text('Agregar Servicio')),
                            const SizedBox(height: 15),
                            servicios.isEmpty
                                ? const SizedBox()
                                : SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: DataTable(
                                      columns: const [
                                        DataColumn(label: Text('Servicio')),
                                        DataColumn(label: Text('Cant.')),
                                        DataColumn(label: Text('Precio')),
                                        DataColumn(label: Text('Desc.%')),
                                        DataColumn(label: Text('Total')),
                                        DataColumn(label: Text('Acción')),
                                      ],
                                      rows: servicios
                                          .asMap()
                                          .entries
                                          .map(
                                            (entry) => DataRow(
                                              cells: [
                                                DataCell(Text(
                                                    entry.value['descripcion'])),
                                                DataCell(Text(entry.value['cantidad']
                                                    .toString())),
                                                DataCell(Text(entry.value['precio']
                                                    .toString())),
                                                DataCell(Text(entry.value['descuento']
                                                    .toString())),
                                                DataCell(Text(entry.value['total']
                                                    .toStringAsFixed(2))),
                                                DataCell(IconButton(
                                                  icon: const Icon(Icons.delete,
                                                      color: Colors.red),
                                                  onPressed: () {
                                                    setStateDialog(
                                                        () => eliminarServicio(
                                                            entry.key));
                                                  },
                                                )),
                                              ],
                                            ),
                                          )
                                          .toList(),
                                    ),
                                  ),
                            const SizedBox(height: 10),
                            Text(
                                "Total: \$${calcularTotal().toStringAsFixed(2)}",
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancelar')),
                        const SizedBox(width: 10),
                        ElevatedButton(
                            onPressed: () {
                              guardarOrden();
                              Navigator.pop(context);
                            },
                            child: const Text('Guardar Orden')),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void verHistorial(Map<String, dynamic> orden) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        contentPadding: const EdgeInsets.all(12),
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
        title: const Text('Detalle de la Orden'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Cliente: ${orden['cliente']}"),
                Text("Cédula: ${orden['cedula']}"),
                Text("Vehículo: ${orden['placa']} - ${orden['modelo']}"),
                const SizedBox(height: 10),
                const Text("Servicios:",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Servicio')),
                      DataColumn(label: Text('Cant.')),
                      DataColumn(label: Text('Precio')),
                      DataColumn(label: Text('Desc.%')),
                      DataColumn(label: Text('Total')),
                    ],
                    rows: (orden['servicios'] as List<dynamic>)
                        .map(
                          (s) => DataRow(cells: [
                            DataCell(Text(s['descripcion'])),
                            DataCell(Text(s['cantidad'].toString())),
                            DataCell(Text(s['precio'].toString())),
                            DataCell(Text(s['descuento'].toString())),
                            DataCell(Text(s['total'].toStringAsFixed(2))),
                          ]),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 10),
                Text("Total: \$${orden['total'].toStringAsFixed(2)}",
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cerrar')),
          ElevatedButton.icon(
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text("Exportar PDF"),
            onPressed: () {
              Navigator.pop(context);
              exportarPDF(orden);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Órdenes de Trabajo')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Nueva Orden'),
              onPressed: mostrarFormulario,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ordenes.isEmpty
                  ? const Center(child: Text('No hay órdenes registradas.'))
                  : ListView.builder(
                      itemCount: ordenes.length,
                      itemBuilder: (context, index) {
                        final o = ordenes[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            title: Text('${o['cliente']} - ${o['placa']}'),
                            subtitle:
                                Text('Total: \$${o['total'].toStringAsFixed(2)}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.remove_red_eye),
                              onPressed: () => verHistorial(o),
                              tooltip: 'Ver Orden',
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
