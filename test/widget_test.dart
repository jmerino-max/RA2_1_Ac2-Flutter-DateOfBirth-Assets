// Tests de la app completa (flujo de la pantalla 1 a la pantalla 2).
// Se ejecutan con: flutter test

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:formularis_navegacio/main.dart';
import 'package:formularis_navegacio/widgets/date_of_birth_field.dart';

/// Botón de confirmar del calendario. Lo buscamos por posición (el último
/// TextButton del diálogo) y no por su texto, porque el texto cambia según
/// el idioma: "OK" en inglés, "Aceptar" en español.
Finder botonAceptarCalendario() => find
    .descendant(
      of: find.byType(DatePickerDialog),
      matching: find.byType(TextButton),
    )
    .last;

void main() {
  // Test 1: si pulsamos Enviar con todo vacío, salen los errores.
  testWidgets('Con los campos vacíos se muestran los errores',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MiApp()); // dibuja la app

    await tester.tap(find.byKey(const Key('botonEnviar')));
    await tester.pump(); // redibuja para mostrar los errores

    expect(find.text('El nombre es obligatorio'), findsOneWidget);
    expect(find.text('El correo es obligatorio'), findsOneWidget);
    expect(find.text('La fecha de nacimiento es obligatoria'), findsOneWidget);
    expect(find.text('Selecciona una ciudad'), findsOneWidget);
    expect(find.text('Debes aceptar los términos y condiciones'),
        findsOneWidget);
  });

  // Test 2: un correo sin formato válido da error.
  testWidgets('Un correo inválido muestra error de formato',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MiApp());

    await tester.enterText(find.byKey(const Key('campoCorreo')), 'correo-malo');
    await tester.tap(find.byKey(const Key('botonEnviar')));
    await tester.pump();

    expect(find.text('El formato del correo no es válido'), findsOneWidget);
  });

  // Test 3: flujo completo -> rellenar (incluida la fecha), navegar,
  // comprobar la fecha en la pantalla 2, Confirmar y volver.
  testWidgets('Flujo completo con fecha de nacimiento devuelve "Confirmado"',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MiApp());

    // Rellenamos nombre y correo.
    await tester.enterText(find.byKey(const Key('campoNombre')), 'Jorge');
    await tester.enterText(
        find.byKey(const Key('campoCorreo')), 'jorge@ejemplo.com');

    // Elegimos la fecha: el calendario se abre en el mes actual (hoy es el
    // último día permitido) y pulsamos el día 1, que siempre es <= hoy.
    await tester.tap(find.byKey(const Key('campoFechaNacimiento')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1'));
    await tester.tap(botonAceptarCalendario());
    await tester.pumpAndSettle();

    final hoy = DateTime.now();
    final esperada = formatearFecha(DateTime(hoy.year, hoy.month, 1));
    expect(find.text(esperada), findsOneWidget);

    // Abrimos el desplegable y elegimos Valencia.
    await tester.tap(find.byKey(const Key('campoCiudad')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Valencia').last);
    await tester.pumpAndSettle();

    // Marcamos el checkbox de términos.
    await tester.tap(find.byKey(const Key('checkTerminos')));
    await tester.pump();

    // Enviamos y esperamos a que termine la animación de navegación.
    await tester.ensureVisible(find.byKey(const Key('botonEnviar')));
    await tester.tap(find.byKey(const Key('botonEnviar')));
    await tester.pumpAndSettle();

    // Estamos en la pantalla 2 y se ven los datos, con la fecha formateada.
    expect(find.text('Detalle de los datos'), findsOneWidget);
    expect(find.text('Jorge'), findsOneWidget);
    expect(find.text('jorge@ejemplo.com'), findsOneWidget);
    expect(find.text('Valencia'), findsOneWidget);
    final textoFecha =
        tester.widget<Text>(find.byKey(const Key('textoFechaDetalle')));
    expect(textoFecha.data, esperada);

    // Pulsamos Confirmar y volvemos a la pantalla 1.
    await tester.ensureVisible(find.byKey(const Key('botonConfirmar')));
    await tester.tap(find.byKey(const Key('botonConfirmar')));
    await tester.pumpAndSettle();

    // El resultado se ve en el Text y en el SnackBar.
    expect(find.text('Resultado: Confirmado'), findsNWidgets(2));
  });
}
