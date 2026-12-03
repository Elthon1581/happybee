# Arquitectura del Sistema — HappyBee MVP

## 1. Visión General de la Arquitectura
HappyBee implementa una arquitectura cliente-servidor desacoplada basada en **Flutter (Android)** en el frontend y **Firebase (BaaS)** en el backend, diseñada bajo **Spec-Driven Development (SDD)**.

- **Capa de Presentación (`screens/`, `theme/`):** Pantallas organizadas por flujo funcional (`auth`, `home`, `profile`, `brushing`) usando widgets `StatelessWidget` y `StatefulWidget` con diseño responsivo e identidad visual corporativa.
- **Capa de Estado (`providers/`):** Gestión de estado reactiva mediante `Provider` (`ChangeNotifier`) para separar la lógica de negocio de la interfaz, controlar estados de carga/error y bloquear acciones duplicadas.
- **Capa de Servicios (`services/`):** Encapsula la comunicación con **Firebase Authentication**, **Cloud Firestore**, **Firebase Storage** y el hardware de cámara mediante el plugin oficial `camera` y `permission_handler`.
- **Capa de Modelos (`models/`):** Clases Dart tipadas (`UserModel`, `ChildModel`, `BrushingSessionModel`) con serialización y deserialización (`fromMap` / `toMap`).

## 2. Organización de la Carpeta `lib/`
lib/
├── main.dart
├── firebase_options.dart
├── theme/
│   └── app_theme.dart
├── models/
│   ├── user_model.dart
│   ├── child_model.dart
│   └── brushing_session_model.dart
├── services/
│   ├── auth_service.dart
│   ├── firestore_service.dart
│   └── storage_service.dart
├── providers/
│   ├── auth_provider.dart
│   └── happybee_provider.dart
└── screens/
    ├── auth/
    │   ├── login_screen.dart
    │   └── register_screen.dart
    ├── home/
    │   └── dashboard_screen.dart
    ├── profile/
    │   └── child_profile_screen.dart
    └── brushing/
        ├── brushing_session_screen.dart
        └── camera_evidence_screen.dart


3. Decisiones Técnicas Clave

Persistencia: Cloud Firestore mantiene persistencia local automática en Android y sincronización en la nube al reabrir la aplicación.

Cámara real y tolerancia a fallos: Se accede a la cámara física únicamente durante una sesión de cepillado activa tras solicitar permiso al sistema operativo; si se deniega o falla, se libera el controlador y la sesión se guarda sin evidencia.

Prevención de duplicados: Un bloqueo de estado (_isSaving) impide múltiples registros ante toques repetidos al finalizar.

Seguridad: El acceso por propietario se garantiza en el backend mediante Firebase Security Rules (request.auth.uid == apoderadoUid).

## Arquitectura y Plan Spark
- **Frontend:** Flutter con Material 3 y gestión de estado reactiva para autenticación, perfiles infantiles, panel de métricas y sesiones de cepillado.
- **Backend:** Firebase Authentication y Cloud Firestore bajo el plan gratuito **Spark**, sin uso de Firebase Storage.
- **Evidencia de sesión:** La captura fotográfica del cepillado se resuelve de forma local en el dispositivo y en Firestore se guardan los metadatos y el estado del respaldo/evidencia (`almacenada_local`, `permiso_denegado`, `error_camara`), garantizando que la sesión se registre incluso si no hay permiso o falla la cámara.
- **Android:** Compilación configurada con `compileSdk = 37`, paquete `cl.ceduc.happybee` y permisos necesarios para el flujo en dispositivo físico.