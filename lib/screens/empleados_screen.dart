import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EmpleadosScreen extends StatefulWidget {
  const EmpleadosScreen({super.key});

  @override
  State<EmpleadosScreen> createState() => _EmpleadosScreenState();
}

class _EmpleadosScreenState extends State<EmpleadosScreen> {
  final _formKey = GlobalKey<FormState>();

  // Campos del empleado
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController cedulaController = TextEditingController();
  final TextEditingController telefonoController = TextEditingController();
  final TextEditingController correoController = TextEditingController();

  // Campos de salario por horas
  final TextEditingController horasController = TextEditingController();
  final TextEditingController valorHoraController = TextEditingController();
  double salarioHoras = 0.0;

  // Campo de salario por obra
  final TextEditingController salarioObraController = TextEditingController();

  // Lista de empleados registrados
  List<Map<String, String>> empleados = [];

  void calcularSalarioHoras() {
    final double horas = double.tryParse(horasController.text) ?? 0;
    final double valorHora = double.tryParse(valorHoraController.text) ?? 0;
    setState(() {
      salarioHoras = horas * valorHora;
    });
  }

  void guardarEmpleado() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        empleados.add({
          'nombre': nombreController.text,
          'cedula': cedulaController.text,
          'telefono': telefonoController.text,
          'correo': correoController.text,
          'salarioHoras': NumberFormat.currency(symbol: '\$').format(salarioHoras),
          'salarioObra': salarioObraController.text.isEmpty
              ? '\$0.00'
              : NumberFormat.currency(symbol: '\$').format(double.tryParse(salarioObraController.text) ?? 0),
        });

        // Limpiar los campos
        nombreController.clear();
        cedulaController.clear();
        telefonoController.clear();
        correoController.clear();
        horasController.clear();
        valorHoraController.clear();
        salarioObraController.clear();
        salarioHoras = 0.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro de Empleados'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Datos del empleado
                      Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Datos del Empleado',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: nombreController,
                                decoration:
                                    const InputDecoration(labelText: 'Nombre'),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Ingrese el nombre';
                                  }
                                  return null;
                                },
                              ),
                              TextFormField(
                                controller: cedulaController,
                                decoration:
                                    const InputDecoration(labelText: 'Cédula'),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Ingrese la cédula';
                                  }
                                  return null;
                                },
                              ),
                              TextFormField(
                                controller: telefonoController,
                                decoration:
                                    const InputDecoration(labelText: 'Teléfono'),
                              ),
                              TextFormField(
                                controller: correoController,
                                decoration:
                                    const InputDecoration(labelText: 'Correo'),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // Salario por horas
                      Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Salario por Horas',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: horasController,
                                keyboardType: TextInputType.number,
                                decoration:
                                    const InputDecoration(labelText: 'Horas trabajadas'),
                                onChanged: (_) => calcularSalarioHoras(),
                              ),
                              TextFormField(
                                controller: valorHoraController,
                                keyboardType: TextInputType.number,
                                decoration:
                                    const InputDecoration(labelText: 'Valor por hora'),
                                onChanged: (_) => calcularSalarioHoras(),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Total a pagar: \$${salarioHoras.toStringAsFixed(2)}',
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // Salario por obra/trabajo
                      Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Salario por Obra/Trabajo',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: salarioObraController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                    labelText: 'Valor de la obra'),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      ElevatedButton(
                        onPressed: guardarEmpleado,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                        ),
                        child: const Text(
                          'Guardar Empleado',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // Historial de empleados
            Expanded(
              flex: 2,
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Historial de Empleados',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: ListView.builder(
                          itemCount: empleados.length,
                          itemBuilder: (context, index) {
                            final e = empleados[index];
                            return Card(
                              elevation: 2,
                              margin: const EdgeInsets.symmetric(vertical: 5),
                              child: ListTile(
                                title: Text(e['nombre']!),
                                subtitle: Text(
                                    'Cédula: ${e['cedula']}, Tel: ${e['telefono']}\nSalario Horas: ${e['salarioHoras']}, Salario Obra: ${e['salarioObra']}'),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
