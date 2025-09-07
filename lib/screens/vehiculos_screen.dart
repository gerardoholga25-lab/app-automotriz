import 'package:flutter/material.dart';
import '../database/db_helper.dart';

class VehiculosScreen extends StatefulWidget {
  final Function(Map<String, dynamic>)? onSeleccionarVehiculo;

  const VehiculosScreen({super.key, this.onSeleccionarVehiculo});

  @override
  State<VehiculosScreen> createState() => _VehiculosScreenState();
}

class _VehiculosScreenState extends State<VehiculosScreen> {
  final clienteController = TextEditingController();
  final correoController = TextEditingController();
  final telefonoController = TextEditingController();
  final cedulaController = TextEditingController();

  final placaController = TextEditingController();
  final modeloController = TextEditingController();
  final chasisController = TextEditingController();
  final motorController = TextEditingController();
  final kilometrajeController = TextEditingController();
  final anoController = TextEditingController();
  final colorController = TextEditingController();

  List<Map<String, dynamic>> vehiculos = [];
  int? editarId;

  @override
  void initState() {
    super.initState();
    cargarVehiculos();
  }

  void limpiarCampos() {
    clienteController.clear();
    correoController.clear();
    telefonoController.clear();
    cedulaController.clear();
    placaController.clear();
    modeloController.clear();
    chasisController.clear();
    motorController.clear();
    kilometrajeController.clear();
    anoController.clear();
    colorController.clear();
    editarId = null;
  }

  Future<void> cargarVehiculos() async {
    final db = DBHelper();
    final lista = await db.obtenerVehiculos();
    setState(() {
      vehiculos = lista;
    });
  }

  Future<void> guardarVehiculo() async {
    final db = DBHelper();
    final vehiculo = {
      'cliente': clienteController.text,
      'correo': correoController.text,
      'telefono': telefonoController.text,
      'cedula': cedulaController.text,
      'placa': placaController.text,
      'modelo': modeloController.text,
      'chasis': chasisController.text,
      'motor': motorController.text,
      'kilometraje': kilometrajeController.text,
      'ano': anoController.text,
      'color': colorController.text,
      'fechaRegistro': DateTime.now().toIso8601String(), // solo fecha de registro
    };

    if (editarId == null) {
      await db.insertarVehiculo(vehiculo);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Vehículo agregado')));
    } else {
      vehiculo['id'] = editarId?.toString() ?? '';
      await db.actualizarVehiculo(vehiculo);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Vehículo actualizado')));
    }

    limpiarCampos();
    await cargarVehiculos();
  }

  Future<void> editarVehiculo(Map<String, dynamic> v) async {
    setState(() {
      editarId = v['id'] != null ? int.tryParse(v['id'].toString()) : null;
      clienteController.text = v['cliente'];
      correoController.text = v['correo'];
      telefonoController.text = v['telefono'];
      cedulaController.text = v['cedula'];
      placaController.text = v['placa'];
      modeloController.text = v['modelo'];
      chasisController.text = v['chasis'];
      motorController.text = v['motor'];
      kilometrajeController.text = v['kilometraje'];
      anoController.text = v['ano'];
      colorController.text = v['color'];
    });
  }

  Future<void> eliminarVehiculo(int id) async {
    final db = DBHelper();
    await db.eliminarVehiculo(id);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Vehículo eliminado')));
    await cargarVehiculos();
  }

  Future<void> verHistorial() async {
    final db = DBHelper();
    final historial = await db.obtenerVehiculos();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Historial de Vehículos'),
          content: SizedBox(
            width: double.maxFinite,
            child: historial.isEmpty
                ? const Text('No hay vehículos registrados')
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: historial.length,
                    itemBuilder: (context, index) {
                      final v = historial[index];
                      return ListTile(
                        title: Text('${v['cliente']} - ${v['placa']}'),
                        subtitle: Text(
                            'Modelo: ${v['modelo']} - Año: ${v['ano']}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () {
                                Navigator.pop(context);
                                editarVehiculo(v);
                              },
                              tooltip: 'Editar',
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                eliminarVehiculo(v['id']);
                                Navigator.pop(context);
                              },
                              tooltip: 'Eliminar',
                            ),
                            if (widget.onSeleccionarVehiculo != null)
                              IconButton(
                                icon: const Icon(Icons.check, color: Colors.green),
                                tooltip: 'Seleccionar para Orden',
                                onPressed: () {
                                  widget.onSeleccionarVehiculo!(v);
                                  Navigator.pop(context);
                                },
                              ),
                            IconButton(
                              icon: const Icon(Icons.remove_red_eye, color: Colors.orange),
                              tooltip: 'Ver Registro',
                              onPressed: () {
                                // Mostrar detalle del vehículo
                                showDialog(
                                  context: context,
                                  builder: (context) {
                                    return AlertDialog(
                                      title: const Text('Detalle Vehículo'),
                                      content: SingleChildScrollView(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text('Cliente: ${v['cliente']}'),
                                            Text('Correo: ${v['correo']}'),
                                            Text('Teléfono: ${v['telefono']}'),
                                            Text('Cédula: ${v['cedula']}'),
                                            Text('Placa: ${v['placa']}'),
                                            Text('Modelo: ${v['modelo']}'),
                                            Text('Chasis: ${v['chasis']}'),
                                            Text('Motor: ${v['motor']}'),
                                            Text('Kilometraje: ${v['kilometraje']}'),
                                            Text('Año: ${v['ano']}'),
                                            Text('Color: ${v['color']}'),
                                            Text('Fecha Registro: ${v['fechaRegistro']}'),
                                          ],
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context),
                                            child: const Text('Cerrar')),
                                      ],
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vehículos')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    const Text('Datos del Propietario',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    TextField(
                        controller: clienteController,
                        decoration: const InputDecoration(labelText: 'Cliente')),
                    TextField(
                        controller: correoController,
                        decoration: const InputDecoration(labelText: 'Correo')),
                    TextField(
                        controller: telefonoController,
                        decoration: const InputDecoration(labelText: 'Teléfono')),
                    TextField(
                        controller: cedulaController,
                        decoration: const InputDecoration(labelText: 'Cédula')),
                    const SizedBox(height: 10),
                    const Text('Datos del Vehículo',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    TextField(
                        controller: placaController,
                        decoration: const InputDecoration(labelText: 'Placa')),
                    TextField(
                        controller: modeloController,
                        decoration: const InputDecoration(labelText: 'Modelo')),
                    TextField(
                        controller: chasisController,
                        decoration: const InputDecoration(labelText: 'Chasis')),
                    TextField(
                        controller: motorController,
                        decoration: const InputDecoration(labelText: 'Motor')),
                    TextField(
                        controller: kilometrajeController,
                        decoration: const InputDecoration(labelText: 'Kilometraje')),
                    TextField(
                        controller: anoController,
                        decoration: const InputDecoration(labelText: 'Año')),
                    TextField(
                        controller: colorController,
                        decoration: const InputDecoration(labelText: 'Color')),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        SizedBox(
                          height: 30,
                          child: ElevatedButton(
                              onPressed: guardarVehiculo,
                              child: Text(editarId == null ? 'Agregar' : 'Actualizar'),
                              style: ElevatedButton.styleFrom(
                                textStyle: const TextStyle(fontSize: 12),
                              )),
                        ),
                        const SizedBox(width: 5),
                        SizedBox(
                          height: 30,
                          child: ElevatedButton(
                              onPressed: limpiarCampos,
                              child: const Text('Limpiar'),
                              style: ElevatedButton.styleFrom(
                                textStyle: const TextStyle(fontSize: 12),
                              )),
                        ),
                        const SizedBox(width: 5),
                        SizedBox(
                          height: 30,
                          child: ElevatedButton(
                              onPressed: verHistorial,
                              child: const Text('Historial'),
                              style: ElevatedButton.styleFrom(
                                textStyle: const TextStyle(fontSize: 12),
                              )),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
