import 'package:flutter/material.dart';

class EmpleadoScreen extends StatefulWidget {
  @override
  _EmpleadoScreenState createState() => _EmpleadoScreenState();
}

class _EmpleadoScreenState extends State<EmpleadoScreen> {
  List<Map<String, String>> empleados = [
    {'nombre': 'Juan Pérez', 'puesto': 'Mecánico'},
    {'nombre': 'María López', 'puesto': 'Administrativa'},
  ];

  final TextEditingController nombreController = TextEditingController();
  final TextEditingController puestoController = TextEditingController();

  void agregarEmpleado() {
    if (nombreController.text.isNotEmpty && puestoController.text.isNotEmpty) {
      setState(() {
        empleados.add({
          'nombre': nombreController.text,
          'puesto': puestoController.text,
        });
      });
      nombreController.clear();
      puestoController.clear();
      Navigator.pop(context); // cerrar diálogo
    }
  }

  void mostrarDialogoAgregar() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Agregar Empleado'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nombreController,
              decoration: InputDecoration(labelText: 'Nombre'),
            ),
            TextField(
              controller: puestoController,
              decoration: InputDecoration(labelText: 'Puesto'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: agregarEmpleado,
            child: Text('Agregar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Empleados')),
      body: ListView.builder(
        itemCount: empleados.length,
        itemBuilder: (context, index) {
          return ListTile(
            leading: Icon(Icons.person),
            title: Text(empleados[index]['nombre']!),
            subtitle: Text(empleados[index]['puesto']!),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: mostrarDialogoAgregar,
        child: Icon(Icons.add),
      ),
    );
  }
}
