# Finzen

Finzen es una aplicación Flutter para gestionar finanzas personales. Ofrece control de presupuestos, categorías, metas y transacciones en un solo lugar, con soporte para múltiples plataformas (Android, iOS, web, macOS, Windows y Linux).

## Descripción del proyecto

- Gestión de presupuestos y metas financieras.
- Registro de transacciones con categorías personalizables.
- Configuración de usuario y preferencias guardadas.
- Estructura basada en modelos `Hive` para persistencia local.
- Interfaz moderna y adaptativa para móviles y escritorio.
- Layout responsivo centralizado con `AppPageContainer` y tokens de espaciado en `lib/core/layout/`.

## Instalación

1. Asegúrate de tener instalado Flutter y las SDK necesarias:
   - [Flutter](https://docs.flutter.dev/get-started/install)
   - Android Studio / Xcode / Visual Studio según la plataforma.

2. Abre una terminal en la carpeta del proyecto:
   ```bash
   cd c:\finzen
   ```

3. Obtén dependencias:
   ```bash
   flutter pub get
   ```

4. Si trabajas con paquetes que requieren generación de código, ejecuta:
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

## Uso

### Ejecutar en un dispositivo conectado o emulador

```bash
flutter run
```

### Compilar para Android

```bash
flutter build apk
```

### Compilar para iOS

```bash
flutter build ios
```

### Compilar para web

```bash
flutter build web
```

### Compilar para Windows

```bash
flutter build windows
```

### Compilar para macOS

```bash
flutter build macos
```

### Compilar para Linux

```bash
flutter build linux
```

## Notas

- El proyecto utiliza `hive_database.dart` para persistencia local.
- Revisa `lib/models/` para los modelos de datos como `budget`, `transaction`, `category`, `goal` y `settings`.
- El sistema de layout usa `lib/core/layout/app_spacing.dart` y `lib/core/layout/responsive.dart` para espaciado consistente y paginación responsiva.
- Para cambios en los modelos de Hive, vuelve a ejecutar `build_runner`.

## Recursos

- Documentación Flutter: https://docs.flutter.dev
- Flutter Pub: https://pub.dev
