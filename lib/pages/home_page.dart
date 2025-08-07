import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../models/registro.dart';
import 'listado_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class HomePage extends StatefulWidget {
  static List<Registro> registros = [];

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _formKey = GlobalKey<FormState>();
  String _nombre = '';
  String _guardia = 'A';
  String _area = 'Molienda';
  final List<File> _imagenes = [];

  final List<String> _guardias = ['A', 'B', 'C', 'D'];
  final List<String> _areas = ["Chancado","Molienda", "Flotacion", "Filtros y Espesadores", "Reactivos"];

  String get _fechaActual =>
      '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}';

  Future<void> _seleccionarImagenes() async {
    final picker = ImagePicker();
    final List<XFile>? imagenesSeleccionadas = await picker.pickMultiImage(imageQuality: 70,);

    if (imagenesSeleccionadas != null) {
      setState(() {
        _imagenes.clear();
        _imagenes.addAll(imagenesSeleccionadas.map((xfile) => File(xfile.path)));
      });
    }
  }

  Future<void> _guardarRegistro() async {
    if (_formKey.currentState!.validate() && _imagenes.isNotEmpty) {
      _formKey.currentState!.save();

      try {
        // Subir imágenes a Firebase Storage
        List<String> urlsImagenes = [];

        for (var i = 0; i < _imagenes.length; i++) {
          final image = _imagenes[i];
          final fileName = '${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
          final ref = FirebaseStorage.instance.ref().child('imagenes/$fileName');

          final uploadTask = await ref.putFile(image);
          final url = await uploadTask.ref.getDownloadURL();
          urlsImagenes.add(url);
        }

        // Crear objeto Registro
        final nuevo = Registro(
          nombre: _nombre,
          guardia: _guardia,
          fecha: _fechaActual,
          area: _area,
          imagenes: urlsImagenes,
        );

        // Guardar en Firestore
        await FirebaseFirestore.instance
            .collection('registros')
            .add(nuevo.toJson());

        // Limpiar formulario
        setState(() {
          _nombre = '';
          _guardia = 'A';
          _area = 'Molienda';
          _imagenes.clear();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registro guardado en Firebase')),
        );
      } catch (e) {
        print('Error al guardar: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar el registro')),
        );
      }
      } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Completa todos los campos e imágenes')),
      );
    }
  }


  void _irAListado() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ListadoPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Registrar'),
        actions: [
          IconButton(icon: Icon(Icons.list), onPressed: _irAListado),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(children: [
            TextFormField(
              initialValue: _nombre,
              decoration: InputDecoration(labelText: 'Nombre Completo'),
              validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
              onSaved: (value) => _nombre = value!,
            ),
            SizedBox(height: 10),
            DropdownButtonFormField(
              value: _guardia,
              decoration: InputDecoration(labelText: 'Guardia'),
              items: _guardias
                  .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                  .toList(),
              onChanged: (val) => setState(() => _guardia = val as String),
            ),
            SizedBox(height: 10),
            TextFormField(
              decoration: InputDecoration(labelText: 'Fecha'),
              initialValue: _fechaActual,
              enabled: false,
            ),
            SizedBox(height: 10),
            DropdownButtonFormField(
              value: _area,
              decoration: InputDecoration(labelText: 'Área'),
              items: _areas
                  .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                  .toList(),
              onChanged: (val) => setState(() => _area = val as String),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: _seleccionarImagenes,
              child: Text('Seleccionar Imágenes'),
            ),
            SizedBox(height: 10),
            _imagenes.isNotEmpty
                ? SizedBox(
                    height: 100,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: _imagenes
                          .map((img) => Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Image.file(img),
                              ))
                          .toList(),
                    ),
                  )
                : Text('No se han seleccionado imágenes'),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _guardarRegistro,
              child: Text('Guardar Registro'),
            ),
          ]),
        ),
      ),
    );
  }
}

