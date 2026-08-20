import 'dart:async' show TimeoutException;
import 'dart:convert';
import 'dart:io' show exit;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FilteringTextInputFormatter, LengthLimitingTextInputFormatter;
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
      debugShowCheckedModeBanner: false,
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
    if (_cargando) return;

    final codigo = _codigoController.text.trim();

    if (codigo.isEmpty) {
      setState(() {
        _error = 'Ingresa un código postal';
        _colonias = [];
        _coloniaSeleccionada = null;
      });
      return;
    }

    if (!RegExp(r'^\d{5}$').hasMatch(codigo)) {
      setState(() {
        _error = 'El código postal debe tener 5 dígitos';
        _colonias = [];
        _coloniaSeleccionada = null;
      });
      return;
    }

    setState(() {
      _cargando = true;
      _error = null;
      _colonias = [];
      _coloniaSeleccionada = null;
    });

    try {
      final uri = Uri.parse(_apiUrl).replace(queryParameters: {'codigo': codigo});
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (!mounted) return;

      final data = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode != 200) {
        final mensaje = (data is Map && data['error'] is String)
            ? data['error'] as String
            : 'Error al consultar el código postal';
        setState(() => _error = mensaje);
        return;
      }

      if (data is! List) {
        setState(() => _error = 'Respuesta inesperada del servicio de códigos postales');
        return;
      }

      // whereType + toSet: descarta entradas no-String/nulas y elimina
      // duplicados, ya que DropdownButtonFormField truena si dos items
      // comparten el mismo value.
      final colonias = data.whereType<String>().toSet().toList();
      setState(() {
        _colonias = colonias;
        _coloniaSeleccionada = colonias.isNotEmpty ? colonias.first : null;
        if (colonias.isEmpty) {
          _error = 'No se encontraron colonias para ese código postal';
        }
      });
    } on TimeoutException {
      if (!mounted) return;
      setState(() => _error = 'El servicio de códigos postales tardó demasiado en responder');
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'No se pudo conectar con el servicio de códigos postales');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar Código Postal - Dart')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                const Text('Escriba el código postal:'),
                SizedBox(
                  width: 220,
                  child: TextField(
                    controller: _codigoController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(5),
                    ],
                    onSubmitted: (_) => _buscar(),
                    decoration: const InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => exit(0),
                    child: const Text('Salir'),
                  ),
                ],
              ),
            ),
    );
  }
}
