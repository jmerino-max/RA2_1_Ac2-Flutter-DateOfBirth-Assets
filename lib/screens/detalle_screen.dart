// PANTALLA 2: muestra los datos recibidos y permite confirmar o cancelar.
// Al pulsar un botón se cierra con Navigator.pop y DEVUELVE un texto
// a la pantalla anterior ('Confirmado' o 'Cancelado').
//
// Novedades de la Ac2:
//  - Imagen de fondo cargada como ASSET (assets/images/fondo.jpg).
//  - Muestra la fecha de nacimiento (DateTime) formateada y la edad.
//  - Segundo uso del widget reutilizable DateOfBirthField para corregirla.

import 'package:flutter/material.dart';

import '../models/datos_usuario.dart';
import '../widgets/date_of_birth_field.dart';

/// Ruta del asset de fondo. Debe coincidir con la carpeta declarada
/// en pubspec.yaml (flutter > assets > assets/images/).
const String rutaFondoPantalla2 = 'assets/images/fondo.jpg';

/// Ahora es StatefulWidget porque la fecha de nacimiento se puede
/// corregir en esta pantalla y la edad se tiene que redibujar.
class DetalleScreen extends StatefulWidget {
  // Datos recibidos desde la pantalla 1 a través del constructor.
  final DatosUsuario datos;

  const DetalleScreen({super.key, required this.datos});

  @override
  State<DetalleScreen> createState() => _DetalleScreenState();
}

class _DetalleScreenState extends State<DetalleScreen> {
  // Fecha que se muestra. Empieza con la que llega de la pantalla 1.
  late DateTime _fecha = widget.datos.fechaNacimiento;

  @override
  Widget build(BuildContext context) {
    final datos = widget.datos;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de los datos')),
      // Container que ocupa toda la pantalla y pinta la imagen de fondo.
      body: Container(
        key: const Key('screen2_background'),
        // width infinito = ocupar todo el ancho disponible.
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            // AssetImage carga la imagen desde los assets de la app
            // (se empaqueta dentro del APK, no se descarga de internet).
            image: const AssetImage(rutaFondoPantalla2),
            // cover: la imagen llena todo el Container manteniendo la
            // proporción (se recorta lo que sobra, no se deforma).
            fit: BoxFit.cover,
            // Capa oscura semitransparente encima de la foto. Sin ella, las
            // zonas claras de la imagen (el cielo) harían difícil leer el
            // texto. darken mezcla la foto con negro al 45 %.
            colorFilter: ColorFilter.mode(
              Colors.black.withValues(alpha: 0.45),
              BlendMode.darken,
            ),
          ),
        ),
        // SafeArea evita la barra de estado / zona del notch;
        // SingleChildScrollView permite hacer scroll en pantallas pequeñas.
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Card blanca casi opaca: el texto se lee bien sobre la foto.
                Card(
                  color: Colors.white.withValues(alpha: 0.92),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.person),
                        title: const Text('Nombre'),
                        subtitle: Text(datos.nombre),
                      ),
                      ListTile(
                        leading: const Icon(Icons.email),
                        title: const Text('Correo'),
                        subtitle: Text(datos.correo),
                      ),
                      ListTile(
                        leading: const Icon(Icons.cake),
                        title: const Text('Fecha de nacimiento'),
                        // Usamos la misma función de formateo que el widget.
                        subtitle: Text(
                          formatearFecha(_fecha),
                          key: const Key('textoFechaDetalle'),
                        ),
                        trailing: Text(
                          '${calcularEdad(_fecha)} años',
                          key: const Key('textoEdad'),
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.location_city),
                        title: const Text('Ciudad'),
                        subtitle: Text(datos.ciudad),
                      ),
                      ListTile(
                        leading: const Icon(Icons.check_box),
                        title: const Text('Términos y condiciones'),
                        // Operador ternario: si es true muestra "Aceptados".
                        subtitle: Text(
                            datos.aceptaTerminos ? 'Aceptados' : 'No aceptados'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Segundo uso del widget reutilizable: corregir la fecha.
                // Le pasamos la fecha actual como initialDate y, al cambiarla,
                // actualizamos _fecha para que se redibujen la fecha y la edad.
                Card(
                  color: Colors.white.withValues(alpha: 0.92),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: DateOfBirthField(
                      key: const Key('campoFechaDetalle'),
                      label: 'Corregir fecha de nacimiento',
                      initialDate: _fecha,
                      onChanged: (nueva) {
                        setState(() {
                          _fecha = nueva;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Botones en una fila.
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('botonCancelar'),
                        // Fondo blanco para que el botón se vea sobre la foto.
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                        ),
                        // pop cierra esta pantalla y devuelve 'Cancelado'.
                        onPressed: () => Navigator.pop(context, 'Cancelado'),
                        icon: const Icon(Icons.close),
                        label: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: FilledButton.icon(
                        key: const Key('botonConfirmar'),
                        // pop cierra esta pantalla y devuelve 'Confirmado'.
                        onPressed: () => Navigator.pop(context, 'Confirmado'),
                        icon: const Icon(Icons.check),
                        label: const Text('Confirmar'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
