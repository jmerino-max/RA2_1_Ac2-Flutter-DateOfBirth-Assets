// Punto de entrada de la aplicación.
// Aquí solo se arranca la app y se indica cuál es la primera pantalla.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/formulario_screen.dart';

// main() es la primera función que ejecuta Dart.
// runApp() recibe el widget raíz y lo dibuja en la pantalla.
void main() {
  runApp(const MiApp());
}

/// Widget raíz de la aplicación.
/// Es StatelessWidget porque no guarda ningún estado propio.
class MiApp extends StatelessWidget {
  const MiApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MaterialApp configura el tema, el título y el Navigator
    // (la "pila" de pantallas que usamos con push y pop).
    return MaterialApp(
      title: 'Formularios y navegación',
      debugShowCheckedModeBanner: false, // quita la etiqueta "DEBUG"
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo, // color principal de la app
        useMaterial3: true,
      ),
      // Idioma de la app: español de España. Gracias a esto el
      // calendario (showDatePicker) sale en español ("Aceptar", "Cancelar",
      // nombres de los meses) y la semana empieza en lunes.
      locale: const Locale('es', 'ES'),
      supportedLocales: const [Locale('es', 'ES')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // home = primera pantalla que se muestra (la base de la pila).
      home: const FormularioScreen(),
    );
  }
}
