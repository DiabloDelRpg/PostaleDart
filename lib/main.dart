import 'dart:convert';
import 'dart:io' show exit;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const CodigoPostalApp());
}

class CodigoPostalApp extends StatelessWidget {
  const CodigoPostalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Buscar Código Postal - Dart',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const BuscarCodigoPostalPage(),
    );
  }
}

class BuscarCodigoPostalPage extends StatefulWidget {
  const BuscarCodigoPostalPage({super.key});

  @override
  State<BuscarCodigoPostalPage> createState() => _BuscarCodigoPostalPageState();
}

class _BuscarCodigoPostalPageState extends State<BuscarCodigoPostalPage> {
  static const _apiUrl = 'http://localhost:8080';

  final _codigoController = TextEditingController();
  List<String> _colonias = [];
  String? _coloniaSeleccionada;
  bool _cargando = false;
  String? _error;

  @override
  void dispose() {
    _codigoController.dispose();
    super.dispose();
  }

  Future<void> _buscar() async {
    final codigo = _codigoController.text.trim();
    if (codigo.isEmpty) return;

    setState(() {
      _cargando = true;
      _error = null;
      _colonias = [];
      _coloniaSeleccionada = null;
    });

    try {
      final uri = Uri.parse(_apiUrl).replace(queryParameters: {'codigo': codigo});
      final response = await http.get(uri);
      final data = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode != 200) {
        final mensaje = (data is Map && data['error'] is String)
            ? data['error'] as String
            : 'Error al consultar el código postal';
        setState(() => _error = mensaje);
        return;
      }

      final colonias = (data as List).cast<String>();
      setState(() {
        _colonias = colonias;
        _coloniaSeleccionada = colonias.isNotEmpty ? colonias.first : null;
        if (colonias.isEmpty) {
          _error = 'No se encontraron colonias para ese código postal';
        }
      });
    } catch (_) {
      setState(() => _error = 'No se pudo conectar con el servicio de códigos postales');
    } finally {
      setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar Código Postal - Dart')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text('Escriba el código postal:'),
                const SizedBox(width: 16),
                SizedBox(
                  width: 220,
                  child: TextField(
                    controller: _codigoController,
                    keyboardType: TextInputType.number,
                    onSubmitted: (_) => _buscar(),
                    decoration: const InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _cargando ? null : _buscar,
                  child: _cargando
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Buscar'),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 260,
                  child: DropdownButtonFormField<String>(
                    value: _coloniaSeleccionada,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    items: _colonias
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (value) => setState(() => _coloniaSeleccionada = value),
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
          ],
        ),
      ),
      bottomNavigationBar: kIsWeb
          ? null
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.bottomRight,
                child: OutlinedButton(
                  onPressed: () => exit(0),
                  child: const Text('Salir'),
                ),
              ),
            ),
    );
  }
}
