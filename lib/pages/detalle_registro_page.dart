import 'package:flutter/material.dart';
import '../models/registro.dart';

class DetalleRegistroPage extends StatelessWidget {
  final Registro registro;

  const DetalleRegistroPage({required this.registro, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(registro.nombre)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Nombre: ${registro.nombre}', style: TextStyle(fontSize: 18)),
              SizedBox(height: 8),
              Text('Guardia: ${registro.guardia}', style: TextStyle(fontSize: 18)),
              SizedBox(height: 8),
              Text('Área: ${registro.area}', style: TextStyle(fontSize: 18)),
              SizedBox(height: 8),
              Text('Fecha: ${registro.fecha}', style: TextStyle(fontSize: 18)),
              SizedBox(height: 16),
              Text('Imágenes:', style: TextStyle(fontSize: 18)),
              SizedBox(height: 12),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.4, // Usa 40% del alto de pantalla
                width: double.infinity,
                child: PageView.builder(
                  itemCount: registro.imagenes.length,
                  controller: PageController(viewportFraction: 0.85),
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          registro.imagenes[index],
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(child: CircularProgressIndicator());
                          },
                          errorBuilder: (context, error, stackTrace) =>
                              Icon(Icons.error, size: 50),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}