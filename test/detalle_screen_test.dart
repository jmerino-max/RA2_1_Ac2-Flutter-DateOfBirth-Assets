// Tests de la Pantalla 2 (DetalleScreen): imagen de fondo y fecha.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:formularis_navegacio/models/datos_usuario.dart';
import 'package:formularis_navegacio/screens/detalle_screen.dart';

// Datos de prueba que "llegarían" desde la pantalla 1.
final datosPrueba = DatosUsuario(
  nombre: 'Jorge',
  correo: 'jorge@ejemplo.com',
  ciudad: 'Barcelona',
  aceptaTerminos: true,
  fechaNacimiento: DateTime(2000, 5, 10),
);

void main() {
  testWidgets('La Pantalla 2 se construye con la imagen de fondo (asset)',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: DetalleScreen(datos: datosPrueba)),
    );

    // Buscamos el Container del fondo por su Key.
    final fondo = find.byKey(const Key('screen2_background'));
    expect(fondo, findsOneWidget);

    // Su decoración es una BoxDecoration con una DecorationImage...
    final container = tester.widget<Container>(fondo);
    final decoracion = container.decoration as BoxDecoration;
    final imagen = decoracion.image!;

    // ...que carga el asset assets/images/fondo.jpg y cubre toda la pantalla.
    expect(imagen.image, isA<AssetImage>());
    expect((imagen.image as AssetImage).assetName, 'assets/images/fondo.jpg');
    expect(imagen.fit, BoxFit.cover);
    // Tiene la capa oscura para que el texto se pueda leer.
    expect(imagen.colorFilter, isNotNull);

    // El contenido se sigue mostrando encima del fondo.
    expect(find.text('Jorge'), findsOneWidget);
    expect(find.text('Barcelona'), findsOneWidget);
  });

  testWidgets('Muestra la fecha recibida (DateTime) formateada',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: DetalleScreen(datos: datosPrueba)),
    );

    final texto =
        tester.widget<Text>(find.byKey(const Key('textoFechaDetalle')));
    expect(texto.data, '10/05/2000');
  });

  testWidgets('Se puede corregir la fecha con el mismo widget reutilizable',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: DetalleScreen(datos: datosPrueba)),
    );

    // Segundo uso de DateOfBirthField: empieza con la fecha recibida.
    await tester.ensureVisible(find.byKey(const Key('campoFechaDetalle')));
    await tester.tap(find.byKey(const Key('campoFechaDetalle')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('20'));
    await tester.tap(find
        .descendant(
          of: find.byType(DatePickerDialog),
          matching: find.byType(TextButton),
        )
        .last);
    await tester.pumpAndSettle();

    // La fecha de la tarjeta se ha actualizado gracias a onChanged.
    final texto =
        tester.widget<Text>(find.byKey(const Key('textoFechaDetalle')));
    expect(texto.data, '20/05/2000');
  });
}
