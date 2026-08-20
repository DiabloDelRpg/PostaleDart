// Este API regresa las colonias asociadas al código postal,
// consultando el servicio PHP ya publicado en AwardSpace.

import 'dart:convert';
import 'dart:io';

const _apiUrl = 'http://codigos-postales.atwebpages.com/apis/codigos_postales.php';

/// Excepción con el código de estado HTTP que debe devolverse al cliente.
class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);
}

/// Consulta las colonias asociadas a un código postal.
Future<List<String>> obtenerColonias(String codigo) async {
  final uri = Uri.parse(_apiUrl).replace(queryParameters: {'codigo': codigo});

  final client = HttpClient();
  client.connectionTimeout = const Duration(seconds: 10);
  try {
    final request = await client.getUrl(uri).timeout(const Duration(seconds: 10));
    final response = await request.close().timeout(const Duration(seconds: 10));
    final body = await response.transform(utf8.decoder).join();

    dynamic data;
    try {
      data = jsonDecode(body);
    } catch (_) {
      throw ApiException(502, 'Respuesta inválida del servicio de códigos postales');
    }

    if (response.statusCode != HttpStatus.ok) {
      final mensaje = (data is Map && data['error'] is String)
          ? data['error'] as String
          : 'Error al consultar el servicio de códigos postales';
      throw ApiException(response.statusCode, mensaje);
    }

    if (data is! List) {
      throw ApiException(502, 'Respuesta inesperada del servicio de códigos postales');
    }

    return data.whereType<String>().toSet().toList();
  } on ApiException {
    rethrow;
  } catch (e, st) {
    print('Error al conectar con el servicio de códigos postales: $e');
    print(st);
    throw ApiException(502, 'Error al conectar con el servicio de códigos postales');
  } finally {
    client.close();
  }
}
