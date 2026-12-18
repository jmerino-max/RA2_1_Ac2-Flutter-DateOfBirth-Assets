// Tests del widget reutilizable DateOfBirthField (y de sus funciones).
// Se prueba el widget AISLADO, dentro de un MaterialApp mínimo.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:formularis_navegacio/widgets/date_of_birth_field.dart';

/// Monta el widget dentro de MaterialApp + Scaffold + Form, que es lo
/// mínimo que necesita (Material para el TextFormField y el calendario).
Widget envolver(Widget hijo, {GlobalKey<FormState>? formKey}) {
  return MaterialApp(
    home: Scaffold(
      body: Form(key: formKey, child: hijo),
    ),
  );
}

/// Último TextButton del calendario = botón de confirmar ("OK"/"Aceptar").
/// Así el test no depende del idioma.
Finder botonAceptarCalendario() => find
    .descendant(
      of: find.byType(DatePickerDialog),
      matching: find.byType(TextButton),
    )
    .last;

void main() {
  group('Funciones auxiliares', () {
    test('formatearFecha usa dd/mm/aaaa con ceros a la izquierda', () {
      expect(formatearFecha(DateTime(2001, 3, 7)), '07/03/2001');
      expect(formatearFecha(DateTime(1999, 12, 31)), '31/12/1999');
    });

    test('calcularEdad tiene en cuenta si ya ha pasado el cumpleaños', () {
      final hoy = DateTime(2026, 12, 18);
      expect(calcularEdad(DateTime(2000, 12, 18), hoy), 26); // cumple hoy
      expect(calcularEdad(DateTime(2000, 12, 19), hoy), 25); // mañana
    });
  });

  testWidgets('Muestra la fecha inicial y la actualiza al elegir otra',
      (WidgetTester tester) async {
    DateTime? recibida; // aquí guardamos lo que llega por onChanged

    await tester.pumpWidget(envolver(DateOfBirthField(
      label: 'Fecha de nacimiento',
      initialDate: DateTime(2000, 5, 10),
      onChanged: (fecha) => recibida = fecha,
    )));

    // 1) Se ve la fecha inicial con formato dd/mm/aaaa.
    expect(find.text('10/05/2000'), findsOneWidget);

    // 2) Al pulsar el campo se abre el calendario en mayo de 2000.
    await tester.tap(find.byType(DateOfBirthField));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);

    // 3) Elegimos el día 15 y confirmamos.
    await tester.tap(find.text('15'));
    await tester.tap(botonAceptarCalendario());
    await tester.pumpAndSettle();

    // 4) El texto se actualiza y el callback recibe el DateTime correcto.
    expect(find.text('15/05/2000'), findsOneWidget);
    expect(find.text('10/05/2000'), findsNothing);
    expect(recibida, DateTime(2000, 5, 15));
  });

  testWidgets('No permite fechas futuras (lastDate se recorta a hoy)',
      (WidgetTester tester) async {
    await tester.pumpWidget(envolver(DateOfBirthField(
      label: 'Fecha de nacimiento',
      // A propósito pasamos fechas futuras: el widget debe ignorarlas.
      initialDate: DateTime(2099, 1, 1),
      lastDate: DateTime(2100, 1, 1),
      onChanged: (_) {},
    )));

    // La fecha inicial futura se ignora: el campo empieza vacío.
    expect(find.text('01/01/2099'), findsNothing);

    await tester.tap(find.byType(DateOfBirthField));
    await tester.pumpAndSettle();

    // El calendario que se abre no deja pasar de hoy.
    final hoy = DateUtils.dateOnly(DateTime.now());
    final dialogo =
        tester.widget<DatePickerDialog>(find.byType(DatePickerDialog));
    expect(dialogo.lastDate.isAfter(hoy), isFalse);
    expect(dialogo.lastDate, hoy);
    expect(dialogo.firstDate, DateTime(1900));
  });

  testWidgets('Si es obligatorio y está vacío, el Form muestra un error',
      (WidgetTester tester) async {
    final formKey = GlobalKey<FormState>();

    await tester.pumpWidget(envolver(
      DateOfBirthField(
        label: 'Fecha de nacimiento',
        isRequired: true,
        onChanged: (_) {},
      ),
      formKey: formKey,
    ));

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('La fecha de nacimiento es obligatoria'), findsOneWidget);
  });

  testWidgets('Al cancelar el calendario no cambia nada',
      (WidgetTester tester) async {
    var llamadas = 0;

    await tester.pumpWidget(envolver(DateOfBirthField(
      label: 'Fecha de nacimiento',
      initialDate: DateTime(1990, 1, 20),
      onChanged: (_) => llamadas++,
    )));

    await tester.tap(find.byType(DateOfBirthField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5'));
    // El primer TextButton del diálogo es "Cancelar".
    await tester.tap(find
        .descendant(
          of: find.byType(DatePickerDialog),
          matching: find.byType(TextButton),
        )
        .first);
    await tester.pumpAndSettle();

    expect(find.text('20/01/1990'), findsOneWidget);
    expect(llamadas, 0);
  });
}
