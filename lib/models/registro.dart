import 'package:cloud_firestore/cloud_firestore.dart';

class Registro {
  final String nombre;
  final String guardia;
  final String fecha;
  final String area;
  final List<String> imagenes;

  Registro({
    required this.nombre,
    required this.guardia,
    required this.fecha,
    required this.area,
    required this.imagenes,
  });
  
    Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'guardia': guardia,
      'fecha': fecha,
      'area': area,
      'imagenes': imagenes,
      'timestamp': FieldValue.serverTimestamp(),
    };
  }

  factory Registro.fromJson(Map<String, dynamic> json) {
    return Registro(
      nombre: json['nombre'],
      guardia: json['guardia'],
      fecha: json['fecha'],
      area: json['area'],
      imagenes: List<String>.from(json['imagenes']),
    );
  }
}