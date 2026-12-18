// WIDGET REUTILIZABLE: campo de fecha de nacimiento.
// Está en su propio fichero (independiente de las pantallas) para poder
// usarlo en cualquier sitio de la app sin copiar código.
// Se usa en: FormularioScreen (pantalla 1) y DetalleScreen (pantalla 2).

import 'package:flutter/material.dart';

/// Convierte un [DateTime] en un texto con formato `dd/mm/aaaa`.
///
/// `padLeft(2, '0')` añade un 0 delante si el número tiene una sola cifra
/// (5 -> "05"), así el día y el mes siempre ocupan dos caracteres.
/// Es una función pública para poder reutilizarla también en la pantalla 2.
String formatearFecha(DateTime fecha) {
  final dia = fecha.day.toString().padLeft(2, '0');
  final mes = fecha.month.toString().padLeft(2, '0');
  final anyo = fecha.year.toString().padLeft(4, '0');
  return '$dia/$mes/$anyo';
}

/// Calcula la edad (años cumplidos) de alguien nacido en [nacimiento]
/// a fecha de [hoy] (por defecto, el día actual).
///
/// Restamos los años y, si este año todavía no ha llegado el día del
/// cumpleaños, restamos uno más.
int calcularEdad(DateTime nacimiento, [DateTime? hoy]) {
  final ahora = hoy ?? DateTime.now();
  int edad = ahora.year - nacimiento.year;
  final yaCumplidos = ahora.month > nacimiento.month ||
      (ahora.month == nacimiento.month && ahora.day >= nacimiento.day);
  if (!yaCumplidos) edad--;
  return edad;
}

/// Campo de formulario para elegir una **fecha de nacimiento**.
///
/// Muestra un [TextFormField] de solo lectura con un icono de calendario.
/// Al pulsarlo abre el selector de fechas de Material ([showDatePicker]),
/// enseña la fecha elegida con el formato `dd/mm/aaaa` y avisa a la
/// pantalla que lo usa mediante [onChanged] con un [DateTime].
///
/// Nunca permite fechas futuras: aunque se pase un [lastDate] posterior
/// a hoy, se recorta al día de hoy.
///
/// Ejemplo de uso:
/// ```dart
/// DateOfBirthField(
///   label: 'Fecha de nacimiento',
///   isRequired: true,
///   onChanged: (fecha) => setState(() => _fecha = fecha),
/// )
/// ```
class DateOfBirthField extends StatefulWidget {
  /// Texto de la etiqueta del campo (por ejemplo, "Fecha de nacimiento").
  final String label;

  /// Fecha que aparece seleccionada al construir el widget.
  ///
  /// Si es `null`, el campo empieza vacío. Si está fuera del rango
  /// permitido (por ejemplo, una fecha futura) se ignora.
  final DateTime? initialDate;

  /// Fecha más antigua que se puede elegir.
  ///
  /// Si es `null` se usa el 1 de enero de 1900.
  final DateTime? firstDate;

  /// Fecha más reciente que se puede elegir.
  ///
  /// Si es `null` o es posterior a hoy, se usa el día de hoy:
  /// una fecha de nacimiento nunca puede estar en el futuro.
  final DateTime? lastDate;

  /// Función que se llama cada vez que el usuario elige una fecha.
  /// Recibe la fecha seleccionada como [DateTime] (sin hora).
  final ValueChanged<DateTime> onChanged;

  /// Si es `true`, el campo es obligatorio y el [Form] no se valida
  /// mientras no se elija una fecha.
  final bool isRequired;

  /// Validación extra opcional (por ejemplo, exigir una edad mínima).
  /// Devuelve `null` si la fecha es correcta o un texto de error.
  final String? Function(DateTime? fecha)? validator;

  /// Crea un campo de fecha de nacimiento.
  const DateOfBirthField({
    super.key,
    required this.label,
    required this.onChanged,
    this.initialDate,
    this.firstDate,
    this.lastDate,
    this.isRequired = false,
    this.validator,
  });

  @override
  State<DateOfBirthField> createState() => _DateOfBirthFieldState();
}

class _DateOfBirthFieldState extends State<DateOfBirthField> {
  // Controlador del TextFormField: guarda el texto "dd/mm/aaaa" que se ve.
  final _controller = TextEditingController();

  // Fecha seleccionada actualmente (null = todavía no hay ninguna).
  DateTime? _fecha;

  // Hoy SIN hora (00:00). DateUtils.dateOnly quita horas y minutos para
  // que las comparaciones de fechas no fallen por la hora del día.
  DateTime get _hoy => DateUtils.dateOnly(DateTime.now());

  // Límite inferior real del rango (por defecto, 1/1/1900).
  DateTime get _primera => widget.firstDate ?? DateTime(1900);

  // Límite superior real del rango. Lo recortamos a hoy porque nadie puede
  // haber nacido en el futuro, aunque quien use el widget pase un lastDate
  // mayor por error. Así la regla "sin fechas futuras" vive DENTRO del
  // widget y no hay que repetirla en cada pantalla.
  DateTime get _ultima {
    final ultima = widget.lastDate;
    if (ultima == null || ultima.isAfter(_hoy)) return _hoy;
    return DateUtils.dateOnly(ultima);
  }

  @override
  void initState() {
    super.initState();
    final inicial = widget.initialDate;
    // Solo aceptamos la fecha inicial si está dentro del rango permitido.
    // Una fecha futura se ignora y el campo empieza vacío.
    if (inicial != null &&
        !inicial.isBefore(_primera) &&
        !inicial.isAfter(_ultima)) {
      _fecha = DateUtils.dateOnly(inicial);
      _controller.text = formatearFecha(_fecha!);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Abre el calendario y, si el usuario pulsa Aceptar, guarda la fecha.
  Future<void> _abrirCalendario() async {
    final elegida = await showDatePicker(
      context: context,
      // showDatePicker exige que initialDate esté entre firstDate y lastDate;
      // si no hay fecha todavía, empezamos en el último día permitido (hoy).
      initialDate: _fecha ?? _ultima,
      firstDate: _primera,
      lastDate: _ultima,
      helpText: widget.label,
    );

    // Si el usuario cancela, showDatePicker devuelve null: no cambiamos nada.
    if (elegida == null) return;

    setState(() {
      _fecha = elegida;
      _controller.text = formatearFecha(elegida);
    });
    // Comunicamos la fecha a la pantalla que usa el widget (callback).
    widget.onChanged(elegida);
  }

  // Validador del TextFormField. Trabaja con el DateTime guardado,
  // no con el texto, para no tener que volver a convertir "dd/mm/aaaa".
  String? _validar(String? _) {
    if (_fecha == null) {
      return widget.isRequired
          ? 'La fecha de nacimiento es obligatoria'
          : widget.validator?.call(null);
    }
    // Comprobación defensiva: el calendario ya no deja elegir el futuro.
    if (_fecha!.isAfter(_hoy)) {
      return 'La fecha no puede ser futura';
    }
    return widget.validator?.call(_fecha);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      // readOnly: no se puede escribir a mano, solo elegir en el calendario.
      // Así evitamos textos con formato incorrecto como "31/02/abc".
      readOnly: true,
      onTap: _abrirCalendario,
      validator: _validar,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: 'dd/mm/aaaa',
        prefixIcon: const Icon(Icons.cake),
        suffixIcon: const Icon(Icons.calendar_today),
        border: const OutlineInputBorder(),
      ),
    );
  }
}
