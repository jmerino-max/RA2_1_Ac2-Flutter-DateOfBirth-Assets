// PANTALLA 1: formulario con validación.
// Contiene: Nombre, Correo, Fecha de nacimiento (widget reutilizable),
// Checkbox de términos, Dropdown de ciudad y el botón "Enviar" que valida
// y navega a la pantalla de detalle.

import 'package:flutter/material.dart';

import '../models/datos_usuario.dart';
import '../widgets/date_of_birth_field.dart';
import 'detalle_screen.dart';

/// Es StatefulWidget porque la pantalla cambia: el checkbox se marca,
/// se elige una ciudad y se muestra el resultado devuelto por la pantalla 2.
class FormularioScreen extends StatefulWidget {
  const FormularioScreen({super.key});

  @override
  State<FormularioScreen> createState() => _FormularioScreenState();
}

class _FormularioScreenState extends State<FormularioScreen> {
  // Clave global del formulario. Con ella podemos llamar a
  // _formKey.currentState!.validate() para validar TODOS los campos a la vez.
  final _formKey = GlobalKey<FormState>();

  // Controladores: guardan el texto que escribe el usuario en cada campo.
  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();

  // Lista de ciudades que se muestran en el desplegable.
  final List<String> _ciudades = const [
    'Barcelona',
    'Madrid',
    'Valencia',
    'Sevilla',
    'Bilbao',
  ];

  // Estado de la pantalla.
  String? _ciudadSeleccionada; // null = todavía no se ha elegido ciudad
  DateTime? _fechaNacimiento; // la rellena DateOfBirthField con onChanged
  bool _aceptaTerminos = false; // el checkbox empieza desmarcado
  String _resultado = ''; // texto devuelto por la pantalla 2

  // Expresión regular para comprobar el formato de un correo:
  // texto + @ + dominio + . + extensión (ej: nom@domini.cat).
  final RegExp _emailRegExp = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  @override
  void dispose() {
    // Liberamos los controladores cuando la pantalla se destruye
    // para no dejar memoria ocupada.
    _nombreController.dispose();
    _correoController.dispose();
    super.dispose();
  }

  // ---------------- VALIDADORES ----------------
  // Un validador recibe el valor del campo y devuelve:
  //  - null  -> el valor es correcto
  //  - texto -> mensaje de error que se muestra debajo del campo

  String? _validarNombre(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'El nombre es obligatorio';
    }
    return null;
  }

  String? _validarCorreo(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'El correo es obligatorio';
    }
    if (!_emailRegExp.hasMatch(valor.trim())) {
      return 'El formato del correo no es válido';
    }
    return null;
  }

  String? _validarCiudad(String? valor) {
    if (valor == null) {
      return 'Selecciona una ciudad';
    }
    return null;
  }

  String? _validarTerminos(bool? valor) {
    if (valor != true) {
      return 'Debes aceptar los términos y condiciones';
    }
    return null;
  }

  // ---------------- ENVIAR ----------------
  // Es "async" porque esperamos (await) a que la pantalla 2 se cierre
  // y nos devuelva un resultado.
  Future<void> _enviar() async {
    // 1) Validamos el formulario. Si algún validador devuelve un error,
    //    validate() devuelve false y no seguimos.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // 2) Creamos el objeto modelo con los datos introducidos.
    final datos = DatosUsuario(
      nombre: _nombreController.text.trim(),
      correo: _correoController.text.trim(),
      ciudad: _ciudadSeleccionada!,
      aceptaTerminos: _aceptaTerminos,
      // validate() ya ha comprobado que la fecha no es null (isRequired).
      fechaNacimiento: _fechaNacimiento!,
    );

    // 3) Navegamos a la pantalla 2 con Navigator.push.
    //    Los datos se pasan por el CONSTRUCTOR de DetalleScreen.
    //    <String> indica que esperamos que nos devuelva un String.
    final String? respuesta = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => DetalleScreen(datos: datos)),
    );

    // 4) Al volver, comprobamos que la pantalla sigue montada
    //    (buena práctica después de un await).
    if (!mounted) return;

    // Si el usuario vuelve con la flecha atrás, respuesta será null.
    final texto = respuesta ?? 'Sin respuesta';

    // 5) Guardamos el resultado y redibujamos la pantalla con setState.
    setState(() {
      _resultado = texto;
    });

    // 6) Mostramos también el resultado en un SnackBar (mensaje inferior).
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Resultado: $texto')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Formulario de registro')),
      // SingleChildScrollView permite hacer scroll si el teclado tapa campos.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        // Form agrupa todos los campos y usa la clave _formKey.
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ----- Campo NOMBRE -----
              TextFormField(
                key: const Key('campoNombre'),
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: _validarNombre,
              ),
              const SizedBox(height: 16),

              // ----- Campo CORREO -----
              TextFormField(
                key: const Key('campoCorreo'),
                controller: _correoController,
                keyboardType: TextInputType.emailAddress, // teclado con @
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: _validarCorreo,
              ),
              const SizedBox(height: 16),

              // ----- FECHA DE NACIMIENTO (widget reutilizable) -----
              // Primer uso de DateOfBirthField. Es obligatorio y nos
              // devuelve la fecha como DateTime a través de onChanged.
              DateOfBirthField(
                key: const Key('campoFechaNacimiento'),
                label: 'Fecha de nacimiento',
                isRequired: true,
                onChanged: (fecha) {
                  setState(() {
                    _fechaNacimiento = fecha;
                  });
                },
              ),
              const SizedBox(height: 16),

              // ----- Desplegable CIUDAD -----
              DropdownButtonFormField<String>(
                key: const Key('campoCiudad'),
                decoration: const InputDecoration(
                  labelText: 'Ciudad',
                  prefixIcon: Icon(Icons.location_city),
                  border: OutlineInputBorder(),
                ),
                // Convertimos cada ciudad de la lista en un elemento del menú.
                items: _ciudades
                    .map((ciudad) => DropdownMenuItem<String>(
                          value: ciudad,
                          child: Text(ciudad),
                        ))
                    .toList(),
                // Cuando el usuario elige una opción guardamos el valor.
                onChanged: (valor) {
                  setState(() {
                    _ciudadSeleccionada = valor;
                  });
                },
                validator: _validarCiudad,
              ),
              const SizedBox(height: 8),

              // ----- CHECKBOX de términos -----
              // Checkbox no tiene "validator", así que lo envolvemos en un
              // FormField<bool> para que se valide junto al resto del Form.
              FormField<bool>(
                initialValue: _aceptaTerminos,
                validator: _validarTerminos,
                builder: (estadoCampo) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CheckboxListTile(
                        key: const Key('checkTerminos'),
                        title: const Text(
                            'Acepto los términos y condiciones'),
                        value: _aceptaTerminos,
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        onChanged: (valor) {
                          setState(() {
                            _aceptaTerminos = valor ?? false;
                          });
                          // Avisamos al FormField del nuevo valor para que
                          // la validación use el valor actualizado.
                          estadoCampo.didChange(_aceptaTerminos);
                        },
                      ),
                      // Si hay error, lo mostramos en rojo debajo.
                      if (estadoCampo.hasError)
                        Text(
                          estadoCampo.errorText!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),

              // ----- Botón ENVIAR -----
              FilledButton.icon(
                key: const Key('botonEnviar'),
                onPressed: _enviar,
                icon: const Icon(Icons.send),
                label: const Text('Enviar'),
              ),
              const SizedBox(height: 24),

              // ----- RESULTADO devuelto por la pantalla 2 -----
              Text(
                _resultado.isEmpty
                    ? 'Todavía no hay resultado'
                    : 'Resultado: $_resultado',
                key: const Key('textoResultado'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
