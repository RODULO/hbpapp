import 'package:flutter/material.dart';
import 'package:hbpapp/pages/detalle_registro_page.dart';
import 'dart:io';
import '../models/registro.dart';
import 'home_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ListadoPage extends StatelessWidget {
  final List<String> guardias = ['A', 'B', 'C', 'D'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Listado por Guardia')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('registros').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          // Convertir documentos a objetos Registro
          List<Registro> registros = snapshot.data!.docs.map((doc) {
            return Registro.fromJson(doc.data() as Map<String, dynamic>);
          }).toList();

          // Agrupar por guardia
          Map<String, List<Registro>> registrosPorGuardia = {
            for (var g in guardias) g: []
          };

          for (var reg in registros) {
            registrosPorGuardia[reg.guardia]?.add(reg);
          }

          return ListView(
            children: guardias.map((g) {
              final lista = registrosPorGuardia[g]!;
              return ExpansionTile(
                title: Text('Guardia $g'),
                children: lista.isNotEmpty
                    ? lista.map((reg) => ListTile(
                          title: Text(reg.nombre),
                          subtitle: Text('Área: ${reg.area} | Fecha: ${reg.fecha}'),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetalleRegistroPage(registro: reg),
                              ),
                            );
                          },
                        )).toList()
                    : [ListTile(title: Text('Sin registros'))],
              );
            }).toList(),
          );
        },
      ),
    );
  }
}


