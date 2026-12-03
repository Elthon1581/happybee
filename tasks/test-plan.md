# Plan de Pruebas y Matriz Funcional — HappyBee MVP

## 1. Condiciones de Ejecución
- Todas las pruebas funcionales se ejecutan contra servicios reales de **Firebase** (Authentication, Cloud Firestore y Firebase Storage), sin datos simulados como solución final.
- Se utilizan exclusivamente datos ficticios en las demostraciones (sin datos o fotografías reales de menores).
- Las fallas de cámara o permisos denegados no deben impedir finalizar ni guardar la sesión sin evidencia.

## 2. Matriz Mínima de Pruebas Funcionales

| ID | Escenario | Resultado Esperado | Estado / Evidencia |
| :--- | :--- | :--- | :--- |
| **P-01** | Registro con datos válidos | Cuenta creada en Firebase Authentication y documento en `users/{uid}`. | Pendiente (Hito 2) |
| **P-02** | Inicio de sesión con credenciales válidas | Acceso a la aplicación y perfil autorizado. | Pendiente (Hito 2) |
| **P-03** | Inicio de sesión con credenciales inválidas | Acceso rechazado y mensaje comprensible. | Pendiente (Hito 2) |
| **P-04** | Crear y editar perfil infantil | Datos guardados y recuperados desde Firestore. | Pendiente (Hito 3) |
| **P-05** | Cerrar y volver a abrir la aplicación | Los datos persisten y la sesión se gestiona correctamente. | Pendiente (Hito 3 / Hito 5) |
| **P-06** | Iniciar sesión de cepillado | Temporizador y guía visual comienzan correctamente. | Pendiente (Hito 4) |
| **P-07** | Captura aleatoria durante sesión activa | La cámara real captura una fotografía tras autorización. | Pendiente (Hito 4) |
| **P-08** | Permiso de cámara denegado | La sesión puede continuar/finalizar y queda sin evidencia. | Pendiente (Hito 4) |
| **P-09** | Finalizar sesión | Se guarda fecha, duración, estado y perfil asociado sin duplicados. | Pendiente (Hito 4) |
| **P-10** | Acceso a datos de otro apoderado | La solicitud se bloquea mediante reglas de seguridad. | Pendiente (Hito 3 / Hito 5) |
| **P-11** | Consultar panel e historial | Se muestran los registros del perfil autorizado. | Pendiente (Hito 5) |
| **P-12** | Instalar APK release | La aplicación se instala y ejecuta en Android. | Pendiente (Hito 6) |