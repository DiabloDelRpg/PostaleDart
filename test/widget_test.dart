import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:postale_dart/main.dart';

void main() {
  testWidgets('Muestra el campo de código postal y el botón de búsqueda', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CodigoPostalApp());

    expect(find.text('Buscar Código Postal - Dart'), findsOneWidget);
    expect(find.text('Escriba el código postal:'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Buscar'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('El campo de texto solo admite dígitos', (WidgetTester tester) async {
    await tester.pumpWidget(const CodigoPostalApp());

    await tester.enterText(find.byType(TextField), '12a3b4');

    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.controller!.text, '1234');
  });
}
