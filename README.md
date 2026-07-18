# FarmacyNOW

Aplicación móvil que permite a usuarios autenticados encontrar farmacias de turno cercanas y consultar las condiciones meteorológicas de su ubicación.

El estado del proyecto y las notas de uso son breves y están enfocadas en el desarrollo para una entrega académica.

## Instalación y ejecución

### 1. Prerrequisitos

- Instalar el SDK de Flutter (canal **stable**) y las herramientas necesarias para cada plataforma (Xcode para iOS y Android SDK para Android).
- Configurar un emulador de Android o conectar un dispositivo físico.

### 2. Obtener el repositorio e instalar dependencias

```bash
cd Trabajo_Final
flutter pub get
```

### 3. Firebase / Inicio de sesión con Google

- Crear un proyecto en Firebase y habilitar el inicio de sesión con Google.
- Registrar las aplicaciones de Android e iOS en Firebase y descargar los archivos de configuración correspondientes:
  - **Android:** descargar `google-services.json` y colocarlo en `android/app/`.
  - **iOS:** descargar `GoogleService-Info.plist` y agregarlo a `ios/Runner` mediante Xcode.
- Además de Firebase, obtener el **Client ID de OAuth 2.0** para Google Sign-In y configurarlo en `lib/core/constants/app_constants.dart`, asignando el valor a `googleClientId`.

### 4. Google Maps

- Habilitar **Maps SDK para Android** y **Maps SDK para iOS** en Google Cloud Console y obtener una clave de API.
- **Android:** agregar la clave en `android/app/src/main/AndroidManifest.xml` dentro de `<application>` como una entrada `meta-data`.
- **iOS:** agregar la clave en `ios/Runner/AppDelegate` o `Info.plist`, según la documentación de `google_maps_flutter`.

### 5. Configuración de la API (backend)

- La aplicación consume la API de UTEM documentada en:
  https://api.sebastian.cl/cmutem/swagger-ui/index.html
- Los endpoints requieren un Google ID Token en el encabezado:

```text
Authorization: Bearer <idToken>
```

- La aplicación almacena el token al iniciar sesión y lo restaura automáticamente al iniciarse.
- Si es necesario cambiar la URL base o los endpoints de la API, editar los siguientes archivos:
  - `lib/core/constants/app_constants.dart`
  - `lib/core/network/api_client.dart`

### 6. Ejecutar la aplicación

```bash
# Instalar dependencias
flutter pub get

# iOS
flutter run -d iphone

# Android
flutter run -d android
```

## Notas y archivos de configuración

- Configurar el **Google OAuth Client ID** en `lib/core/constants/app_constants.dart` (`googleClientId`).
- Las claves de la API de Google Maps deben configurarse en los archivos específicos de cada plataforma (`AndroidManifest.xml` e `Info.plist`), según lo requerido por `google_maps_flutter`.
- El flujo de autenticación almacena el `idToken` y el identificador del usuario mediante `AuthLocalDataSource` (`SharedPreferences`). El cliente de la API adjunta automáticamente el token en cada solicitud.

## Arquitectura

- El proyecto utiliza **Clean Architecture** con una estructura por características (*features*), organizada en las capas `data`, `domain` y `presentation`.
- La gestión de estado se realiza mediante **BLoC** (`flutter_bloc`). Cada funcionalidad expone sus casos de uso en `domain` y sus BLoCs en `presentation`.
- Las utilidades compartidas y los clientes comunes se encuentran en `lib/core/`, incluyendo `ApiClient`, `service_locator` y las constantes de la aplicación.
- Para una descripción centrada únicamente en la estructura del código, consultar `ARCHITECTURE.md`.

## Archivos importantes

- **Inyección de dependencias e inicio de la aplicación:** `lib/core/services/service_locator.dart`
- **Cliente de la API:** `lib/core/network/api_client.dart`
- **Constantes de la aplicación (API Keys y Client IDs):** `lib/core/constants/app_constants.dart`
- **Autenticación:** `lib/features/auth/`
- **Ubicación y mapa:** `lib/features/location/`
- **Farmacias:** `lib/features/pharmacies/`
- **Clima:** `lib/features/weather/`

## Soporte y pruebas

- Para probar el inicio de sesión con Google, utilizar un dispositivo físico o un emulador de Android con **Google Play Services**, o configurar correctamente el **Reverse Client ID** en iOS.
- Para realizar pruebas sin conexión, modificar los repositorios para que devuelvan datos simulados (*mocked*) o utilizar un proxy que simule las respuestas de `api.sebastian.cl`.
