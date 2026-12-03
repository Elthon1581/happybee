# HappyBee

Aplicación móvil en Flutter (Material 3) para acompañar hábitos de cepillado dental infantil con perfiles, temporizador, registro de sesión y panel de métricas.

## Arquitectura y backend (Plan Spark)
- **Frontend:** Flutter con Material 3.
- **Autenticación y datos:** Firebase Authentication y Cloud Firestore bajo el plan gratuito Spark (**sin Firebase Storage**).
- **Evidencia de sesión:** Captura local en el dispositivo y registro de estado (`almacenada_local`, `permiso_denegado`, `error_camara`, etc.) en Firestore para no bloquear el guardado de sesiones.
- **Android:** Configurado con `compileSdk = 37` y paquete `cl.ceduc.happybee`.

## Ejecución y verificación
- Análisis estático: `flutter analyze`