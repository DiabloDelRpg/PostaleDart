import 'dart:convert';
import 'dart:io';

import 'package:postale_dart/postale_dart.dart';

Future<void> main(List<String> arguments) async {
  final server = await HttpServer.bind(InternetAddress.anyIPv4, 8080);
  print('Servidor escuchando en http://${server.address.address}:${server.port}');

  await for (final request in server) {
    _handleRequest(request);
  }
}

Future<void> _handleRequest(HttpRequest request) async {
  final response = request.response;
  response.headers.contentType = ContentType('application', 'json', charset: 'utf-8');
  response.headers.add('Access-Control-Allow-Origin', '*');

  final codigo = request.uri.queryParameters['codigo']?.trim();

  if (codigo == null || codigo.isEmpty) {
    response.statusCode = HttpStatus.badRequest;
    response.write(jsonEncode({"error": "Falta el parámetro 'codigo'"}));
    await response.close();
    return;
  }

  if (!RegExp(r'^\d{5}$').hasMatch(codigo)) {
    response.statusCode = HttpStatus.badRequest;
    response.write(jsonEncode({"error": "El código postal debe tener 5 dígitos"}));
    await response.close();
    return;
  }

  try {
    final colonias = await obtenerColonias(codigo);
    response.write(jsonEncode(colonias));
  } on ApiException catch (e) {
    response.statusCode = e.statusCode;
    response.write(jsonEncode({"error": e.message}));
  } catch (_) {
    response.statusCode = HttpStatus.internalServerError;
    response.write(jsonEncode({"error": "Error inesperado"}));
  } finally {
    await response.close();
  }
}
