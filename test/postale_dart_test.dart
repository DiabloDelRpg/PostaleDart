import 'package:postale_dart/postale_dart.dart';
import 'package:test/test.dart';

void main() {
  test('ApiException guarda el código de estado y el mensaje', () {
    final exception = ApiException(404, 'no encontrado');
    expect(exception.statusCode, 404);
    expect(exception.message, 'no encontrado');
  });
}
