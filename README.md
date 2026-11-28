# Tasky

Organizador personal desarrollado con Flutter. El código incluye módulos de tareas, categorías y eventos, con persistencia local en SQLite mediante Drift y estado gestionado con Riverpod.

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=flat&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-0175C2?style=flat&logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/Drift-2E7D32?style=flat" alt="Drift">
  <img src="https://img.shields.io/badge/Riverpod-7B1FA2?style=flat" alt="Riverpod">
  <img src="https://img.shields.io/badge/SQLite-003B57?style=flat&logo=sqlite&logoColor=white" alt="SQLite">
  <img src="https://img.shields.io/badge/GoRouter-4285F4?style=flat" alt="GoRouter">
  <img src="https://img.shields.io/badge/Material_3-6750A4?style=flat&logo=materialdesign&logoColor=white" alt="Material 3">
  <img src="https://img.shields.io/badge/Android-3DDC84?style=flat&logo=android&logoColor=white" alt="Android">
  <img src="https://img.shields.io/badge/Figma-F24E1E?style=flat&logo=figma&logoColor=white" alt="Figma">
</p>

## Inicio rápido

Requisitos: Flutter 3.41.4 y Dart 3.11.1 o superior, dentro del rango declarado en `pubspec.yaml`.

```bash
flutter pub get
flutter run
```

Para revisar el proyecto:

```bash
flutter analyze --fatal-infos
flutter test
```

La CI también analiza, prueba y compila un APK de depuración.

## Cómo está organizado

- `lib/features/<módulo>/domain`: entidades, contratos de repositorio y casos de uso.
- `lib/features/<módulo>/data`: acceso local, repositorios concretos y conversión de datos.
- `lib/features/<módulo>/presentation`: controladores Riverpod y widgets.
- `lib/core/database`: tablas y configuración de Drift.
- `lib/core/di/providers.dart`: conecta las dependencias entre capas.

El recorrido habitual es **widget → controlador → caso de uso → repositorio → fuente local → Drift**. Las capas de dominio dependen de contratos; la implementación SQLite se conecta desde los providers.

## Conceptos importantes del código

### 1. Drift: esquema, relaciones y reglas en SQLite

Las tablas se declaran como clases Dart. Por ejemplo, una tarea puede tener categoría opcional, que se pone a `NULL` si se elimina esa categoría:

```dart
TextColumn get categoryId => text().nullable().references(
  Categories,
  #id,
  onDelete: KeyAction.setNull,
)();
```

La base de datos activa las claves foráneas antes de abrirse y crea cuatro categorías predeterminadas al crear una instalación nueva:

```dart
@override
MigrationStrategy get migration => MigrationStrategy(
  beforeOpen: (details) async {
    await customStatement('PRAGMA foreign_keys = ON');
  },
  onCreate: (m) async {
    await m.createAll();
    // Inserta las categorías iniciales.
  },
);
```

Las tareas también restringen prioridad y estado con `CHECK`; los eventos restringen en SQLite la combinación válida de fecha completa o intervalo horario. Así, algunas reglas se protegen incluso si un dato no pasa por la interfaz.

### 2. Eventos de día completo y eventos con horario

Un evento usa una de dos representaciones: día completo con `eventDate`, o evento con `startAt` y `endAt`. No se mezclan. La entidad valida esa regla antes de guardar:

```dart
if (isAllDay) {
  return eventDate != null && startAt == null && endAt == null;
}
return eventDate == null &&
    startAt != null &&
    endAt != null &&
    endAt!.isAfter(startAt!);
```

El mapper convierte fechas de día completo a `YYYY-MM-DD` y horas a milisegundos Unix. La consulta de un día compara eventos de día completo por fecha y eventos con horario por solapamiento con el intervalo local de ese día:

```dart
final timedEvent = event.startAt.isSmallerThanValue(dayEnd) &
    event.endAt.isBiggerThanValue(dayStart);
condition = condition & (allDayEvent | timedEvent);
```

El final del intervalo se calcula como la siguiente medianoche local, no sumando una cantidad fija de horas; esto contempla los cambios de horario estacional.

### 3. Entidades de dominio y mappers

La aplicación no expone directamente las filas de Drift al resto del código. Los mappers convierten filas (`TaskEntry`) en entidades (`Task`) y entidades en `Companion` para insertar o actualizar:

```dart
Task toDomain() => Task(
  id: id,
  title: title,
  priority: TaskPriorityParsing.fromString(priority),
  status: TaskStatusParsing.fromString(status),
  scheduledDate: _parseOptionalDate(scheduledDate),
  // ...
);
```

Las fechas de tarea se guardan como texto ISO de fecha (`YYYY-MM-DD`), mientras que marcas de tiempo como `createdAt` se guardan como milisegundos Unix. Los estados y prioridades se guardan por nombre (`pending`, `high`) y se convierten a enums al leer. Si la base contiene un valor desconocido, el parser usa `pending` o `medium` como valor de respaldo.

### 4. Casos de uso, validación y errores

Los casos de uso expresan operaciones del dominio y llaman a contratos como `TaskRepository`; no conocen Drift. Por ejemplo, crear una tarea rechaza títulos vacíos antes de delegar el guardado:

```dart
Future<void> call(Task task) {
  if (task.title.trim().isEmpty) {
    throw const ValidationFailure('El título de la tarea no puede estar vacío.');
  }
  return _repository.createTask(task);
}
```

Los repositorios concretos traducen errores de persistencia a `DatabaseFailure` y preservan fallos conocidos como `ValidationFailure`, `NotFoundFailure` y `ConflictFailure`. Las categorías predeterminadas se protegen al borrarlas; la regla se valida en el caso de uso y también en el repositorio.

### 5. Estado y dependencias con Riverpod

`providers.dart` compone la implementación: crea la fuente de datos a partir de `appDatabaseProvider`, el repositorio a partir de la fuente y el controlador a partir de los casos de uso. La pantalla observa un estado asíncrono (`AsyncValue`), que representa carga, datos o error.

El controlador de tareas también aplica filtro y orden en memoria. El filtro pendiente conserva solo las tareas con estado `pending`; el orden por prioridad usa el rango `high → medium → low`. Los métodos de mutación vuelven a cargar la lista para reflejar el resultado persistido.

## Persistencia y evolución del esquema

La base `tasky_app.sqlite` se guarda en el directorio de documentos de la aplicación. La versión actual del esquema es `1`. Si se cambia una tabla después de publicar datos, hay que incrementar `schemaVersion` y definir la migración correspondiente en `AppDatabase`; de lo contrario, las instalaciones existentes no reciben automáticamente el nuevo esquema.

## Estado actual

El router registra la lista de tareas como ruta inicial. Las capas de dominio y datos incluyen tareas, categorías y eventos; la navegación y las pantallas disponibles pueden ser más limitadas que esos módulos internos.

# Imagenes

### Icon
<img width="842" height="701" alt="image" src="https://github.com/user-attachments/assets/e8430fd8-3d06-4fab-aef0-bd9391a5bcbc" />

### Layouts

<img width="837" height="1600" alt="image" src="https://github.com/user-attachments/assets/6ac35367-129c-4ba8-af0a-aee90eb81b66" />
<img width="824" height="1600" alt="image" src="https://github.com/user-attachments/assets/4010d09f-8c87-4381-814b-deee3863697b" />
<img width="808" height="1600" alt="image" src="https://github.com/user-attachments/assets/7ac725b9-0e70-4355-af7f-7104e237a1e4" />
<img width="800" height="1600" alt="image" src="https://github.com/user-attachments/assets/5d2e45a6-4a3f-4e8a-b401-1120a96b626b" />

