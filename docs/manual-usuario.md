# Manual de Usuario — HappyBee

## 1. Inicio de sesión y cuenta
- Abre **HappyBee** en tu dispositivo Android.
- Regístrate con correo y contraseña o inicia sesión con una cuenta ya creada (gestionada con Firebase Authentication).
- Para salir de la cuenta, usa la opción de cerrar sesión desde la aplicación.

## 2. Perfiles infantiles
- Crea uno o más perfiles infantiles indicando sus datos básicos (como nombre/alias y edad).
- Edita los datos de un perfil o selecciona el perfil activo antes de iniciar una sesión de cepillado.

## 3. Sesión de cepillado y cámara
- Entra al módulo de sesión y selecciona el perfil infantil correspondiente.
- Inicia el temporizador y sigue las zonas/duración configuradas para el cepillado.
- Si se solicita permiso de cámara, acéptalo para tomar evidencia fotográfica; la foto se guarda localmente en el dispositivo y en Firestore se registra el estado (`almacenada_local`, `permiso_denegado`, `error_camara`, etc.) bajo el plan Spark (sin Firebase Storage).
- Si deniegas el permiso o la cámara no está disponible, la sesión igualmente puede registrarse sin bloquear el flujo.

## 4. Panel e historial
- Revisa el panel principal para ver las métricas (`Sesiones totales` y `Últimos 7 días`) y el historial de sesiones guardadas.
- Los datos permanecen guardados en la nube y en el equipo al cerrar y volver a abrir la aplicación.