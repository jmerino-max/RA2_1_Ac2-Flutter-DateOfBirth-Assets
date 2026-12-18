# RA2_1_Ac2 · Widget reutilizable de fecha (DateTime) y asset de fondo en Flutter

**Alumno:** Jorge Merino (`jmerino-max`)
**Módulo:** Programació multimèdia i dispositius mòbils · CFGS DAM 2º

Esta práctica parte del proyecto de la **RA2_1_Ac1** (formulario + navegación entre dos pantallas) y añade:

1. Un **widget propio y reutilizable** `DateOfBirthField` para elegir la fecha de nacimiento como `DateTime`.
2. Una **imagen como asset** (`assets/images/fondo.jpg`) usada como **fondo de la Pantalla 2**.

| Pantalla 1 (formulario) | Calendario (sin fechas futuras) | Pantalla 2 (fondo asset) |
|---|---|---|
| ![](docs/evidencias/pantalla1_rellena.png) | ![](docs/evidencias/calendario.png) | ![](docs/evidencias/pantalla2_fondo.png) |

*(Capturas reales del emulador Android "Medium Phone API 37".)*

---

## 1. Cómo se cumple cada requisito

| Requisito del enunciado | Dónde está | Cómo |
|---|---|---|
| Widget en un fichero propio, independiente de las pantallas | `lib/widgets/date_of_birth_field.dart` | Clase `DateOfBirthField` (`StatefulWidget`) |
| Seleccionar la fecha y mostrarla como `dd/mm/aaaa` | `_abrirCalendario()` y `formatearFecha()` | `showDatePicker` + función propia con `padLeft(2, '0')` |
| Recibir parámetros y comunicar la fecha con un callback | constructor del widget | `label`, `initialDate`, `firstDate`, `lastDate`, `isRequired`, `validator` y `onChanged(DateTime)` |
| Evitar fechas no válidas (futuras) | getter `_ultima` e `initState()` | `lastDate` se recorta a **hoy**; una `initialDate` futura se ignora; `readOnly: true` impide escribir a mano |
| Usarlo en más de un sitio sin duplicar código | `formulario_screen.dart` y `detalle_screen.dart` | Pantalla 1: *Fecha de nacimiento* (obligatoria). Pantalla 2: *Corregir fecha de nacimiento* (recalcula la edad) |
| Trabajar con `DateTime` | `models/datos_usuario.dart` | `DatosUsuario.fechaNacimiento` es un `DateTime` que viaja a la Pantalla 2, donde se formatea y se calcula la edad |
| Imagen como asset declarada en `pubspec.yaml` | `assets/images/fondo.jpg` y `pubspec.yaml` | `flutter: assets: - assets/images/` |
| Imagen de fondo de la Pantalla 2, contenido legible | `lib/screens/detalle_screen.dart` | `Container` + `BoxDecoration(image: DecorationImage(AssetImage(...), fit: BoxFit.cover, colorFilter: ...))` + tarjetas blancas semitransparentes |
| Tests con `flutter_test` | `test/` | 12 tests, todos pasan |
| Comentarios `///` y explicativos | todo `lib/` | `///` en el widget y en cada parámetro; `//` en las partes no evidentes |

Además, el calendario está **en español** (`flutter_localizations` + `locale: Locale('es', 'ES')` en `main.dart`).

---

## 2. Estructura del proyecto

```
lib/
├── main.dart                      # MaterialApp, idioma español y pantalla inicial
├── models/
│   └── datos_usuario.dart         # Modelo con los datos (incluye fechaNacimiento: DateTime)
├── screens/
│   ├── formulario_screen.dart     # Pantalla 1: formulario (1er uso de DateOfBirthField)
│   └── detalle_screen.dart        # Pantalla 2: fondo con asset (2º uso de DateOfBirthField)
└── widgets/
    └── date_of_birth_field.dart   # Widget reutilizable + formatearFecha() + calcularEdad()
assets/
└── images/
    └── fondo.jpg                  # Imagen de fondo de la Pantalla 2
test/
├── date_of_birth_field_test.dart  # Tests del widget de fecha
├── detalle_screen_test.dart       # Tests de la Pantalla 2 (fondo y fecha)
└── widget_test.dart               # Tests de la app completa (de la Ac1, adaptados)
docs/evidencias/                   # Capturas del emulador y salida de los tests
```

---

## 3. Cómo ejecutarlo

```bash
flutter pub get        # descarga las dependencias
flutter run            # ejecuta la app (emulador Android, Chrome...)
flutter test           # ejecuta los tests
flutter analyze        # análisis estático del código
```

En Android Studio: **File › Open** sobre esta carpeta, elegir el emulador **Medium Phone API 37** y pulsar ▶ Run.

> La ruta de la carpeta tiene caracteres no ASCII (`2º`), por eso `android/gradle.properties` incluye `android.overridePathCheck=true`.

---

## 4. Tests

| Fichero | Test | Qué comprueba |
|---|---|---|
| `date_of_birth_field_test.dart` | formatearFecha | `DateTime(2001, 3, 7)` → `07/03/2001` |
| | calcularEdad | resta un año si aún no ha llegado el cumpleaños |
| | **Muestra y actualiza la fecha** | se ve `10/05/2000`; se abre el calendario, se elige el 15, se pulsa Aceptar → se ve `15/05/2000` y `onChanged` recibe `DateTime(2000, 5, 15)` |
| | **No permite fechas futuras** | con `initialDate` 2099 y `lastDate` 2100, el campo empieza vacío y el `DatePickerDialog` tiene `lastDate == hoy` |
| | Obligatorio | si `isRequired` y está vacío, `validate()` falla y sale el error |
| | Cancelar | al cancelar el calendario no cambia la fecha ni se llama a `onChanged` |
| `detalle_screen_test.dart` | **Pantalla 2 con imagen de fondo** | el `Container` con `Key('screen2_background')` tiene una `DecorationImage` con `AssetImage('assets/images/fondo.jpg')`, `BoxFit.cover` y `colorFilter`; los datos se ven encima |
| | Fecha formateada | el `DateTime` recibido se muestra como `10/05/2000` |
| | Corregir fecha | el segundo `DateOfBirthField` actualiza la fecha de la tarjeta |
| `widget_test.dart` | Campos vacíos | salen los 5 errores (incluida la fecha obligatoria) |
| | Correo inválido | error de formato |
| | Flujo completo | rellenar, elegir fecha, navegar, ver la fecha en la Pantalla 2, Confirmar y volver |

El botón *Aceptar* del calendario se busca como el último `TextButton` del `DatePickerDialog`, y no por su texto, porque cambia según el idioma (*OK* / *Aceptar*).

### Resultados (Flutter 3.50.3 · Dart 3.14.3)

```
00:02 +12: All tests passed!
```

Salida completa en `docs/evidencias/test_output.txt`.

`flutter analyze`: **0 errores y 0 warnings**. Solo salen avisos *info* porque en esta versión de Flutter `package:flutter/material.dart` aparece como obsoleto en favor de `package:material_ui` (igual que en la Ac1); se mantiene `material.dart` porque es el que se usa en el temario y funciona igual.

---

## 5. Explicación del código (para la defensa)

### `widgets/date_of_birth_field.dart`
- **`formatearFecha(DateTime)`**: `day` y `month` se pasan a texto y `padLeft(2, '0')` añade un 0 delante si tienen una cifra → `dd/mm/aaaa`. Es pública para reutilizarla en la Pantalla 2.
- **`calcularEdad(nacimiento)`**: `hoy.year - nacimiento.year`, y si este año todavía no ha llegado el cumpleaños se resta 1.
- **Parámetros** (todos documentados con `///`): `label`, `initialDate`, `firstDate` (por defecto 1/1/1900), `lastDate` (por defecto hoy), `onChanged` (callback con el `DateTime`), `isRequired` y `validator` opcional.
- **`_hoy`**: `DateUtils.dateOnly(DateTime.now())` quita la hora para comparar solo fechas.
- **`_ultima`**: si `lastDate` es `null` o posterior a hoy, devuelve hoy. **Así la regla "no se puede nacer en el futuro" está dentro del widget** y no hay que repetirla en cada pantalla.
- **`initState()`**: solo acepta `initialDate` si está entre `_primera` y `_ultima`; si no, el campo empieza vacío.
- **`_abrirCalendario()`**: `await showDatePicker(...)` con `firstDate: _primera` y `lastDate: _ultima` (los días futuros salen desactivados). Si devuelve `null` (Cancelar) no se hace nada; si no, `setState` actualiza `_fecha` y el texto, y se llama a `widget.onChanged(elegida)`.
- **`_validar()`**: error si es obligatorio y no hay fecha, error defensivo si es futura, y después el `validator` externo.
- **`build()`**: `TextFormField` con `readOnly: true` (no se escribe a mano, así no hay formatos incorrectos) y `onTap: _abrirCalendario`; icono de tarta y de calendario.

### `screens/formulario_screen.dart` (1er uso)
- `DateOfBirthField(label: 'Fecha de nacimiento', isRequired: true, onChanged: (fecha) => setState(() => _fechaNacimiento = fecha))`.
- En `_enviar()` se crea `DatosUsuario(..., fechaNacimiento: _fechaNacimiento!)` y se pasa a la Pantalla 2 por el constructor.

### `screens/detalle_screen.dart` (fondo + 2º uso)
- Ahora es `StatefulWidget`, porque la fecha se puede corregir y la edad se redibuja.
- **Fondo**: `Container(key: Key('screen2_background'), width/height: double.infinity, decoration: BoxDecoration(image: DecorationImage(...)))`.
  - `AssetImage('assets/images/fondo.jpg')`: carga la imagen empaquetada en la app (declarada en `pubspec.yaml`).
  - `fit: BoxFit.cover`: llena toda la pantalla sin deformarse (recorta lo que sobra).
  - `colorFilter: ColorFilter.mode(Colors.black.withValues(alpha: 0.45), BlendMode.darken)`: oscurece la foto un 45 % para que el contenido se lea.
  - Las `Card` tienen `Colors.white.withValues(alpha: 0.92)`: casi opacas para que el texto tenga buen contraste.
  - `SafeArea` + `SingleChildScrollView`: evita la barra de estado y permite scroll en pantallas pequeñas.
- Se muestra `formatearFecha(_fecha)` y `calcularEdad(_fecha)` años.
- **Segundo uso** del widget: `DateOfBirthField(label: 'Corregir fecha de nacimiento', initialDate: _fecha, onChanged: ...)`.

### Cambios rápidos que se pueden pedir en la defensa
- **Rango de fechas**: pasar `firstDate: DateTime(1950)` o `lastDate: DateTime(2010, 12, 31)` (p. ej. exigir 16 años) al `DateOfBirthField`.
- **Formato**: cambiar el orden o el separador en `formatearFecha` (p. ej. `'$anyo-$mes-$dia'`).
- **Ajuste de la imagen**: cambiar `BoxFit.cover` por `BoxFit.contain`, `BoxFit.fill`…, o la opacidad de la capa oscura (`alpha: 0.45`).

---

## 6. Control de versiones

- Repositorio: https://github.com/jmerino-max/RA2_1_Ac2-Flutter-DateOfBirth-Assets
- `.gitignore` excluye `build/`, `.dart_tool/`, `.idea/` y otros ficheros generados. La carpeta `assets/` **sí** se sube.
