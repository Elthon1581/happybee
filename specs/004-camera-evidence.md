# Especificación 004: Evidencia Fotográfica mediante Cámara Real

## 1. Identificación
- **Identificador:** SPEC-004
- **Nombre:** Evidencia Fotográfica mediante Cámara Real
- **Versión:** 1.0.0
- **Estado:** Aprobada
- **Requerimientos asociados:** RF-08

## 2. Objetivo y Descripción
Capturar una fotografía real utilizando la cámara física del dispositivo Android de manera aleatoria **únicamente durante una sesión de cepillado activa**, informando previamente al usuario y solicitando autorización al sistema operativo. La imagen se sube a **Firebase Storage** con acceso restringido y su referencia queda asociada en Firestore, permitiendo finalizar y guardar la sesión sin evidencia si el permiso es denegado o ocurre un fallo de hardware.

## 3. Actor Involucrado
- **Apoderado / Niño/a en sesión activa:** Autoriza el permiso del sistema operativo y realiza la captura en el momento aleatorio indicado durante el cepillado.

## 4. Precondiciones y Dependencias
- Sesión de cepillado activa en curso (`SPEC-003`).
- Dispositivo Android con cámara física disponible.
- Plugin `camera` de Flutter configurado en `pubspec.yaml` y permiso `android.permission.CAMERA` declarado en `AndroidManifest.xml`.
- Firebase Storage habilitado con reglas de seguridad por `apoderadoUid`.

## 5. Flujos de Ejecución
### 5.1 Flujo Principal (Permiso Concedido y Captura Exitosa)
1. Al iniciar la sesión de cepillado, el sistema determina un segundo aleatorio dentro de la ventana activa (ej. entre 25 s y 95 s).
2. Al alcanzarse ese instante, la app pausa momentáneamente el conteo y muestra un aviso claro explicando que se tomará una foto de verificación de cepillado.
3. El sistema solicita el permiso de cámara al sistema operativo Android (`CAMERA`).
4. Con el permiso concedido, se inicializa el `CameraController` con la cámara real del dispositivo y se muestra la vista previa en vivo.
5. El usuario presiona *Capturar evidencia* (o captura confirmada en vista previa real), obteniendo el archivo de imagen (`XFile`).
6. La app libera inmediatamente el recurso de cámara (`dispose()`), reanuda/continúa la sesión y sube la fotografía a Firebase Storage en la ruta `evidencias/{apoderadoUid}/{sessionId}.jpg`.
7. Se obtiene la URL de descarga (`evidenciaUrl`) y se marca `estadoEvidencia = "capturada"`.

### 5.2 Flujos Alternativos y de Error (Tolerancia a Fallos)
- **Permiso denegado por el usuario (`PermissionDenied`):** La app informa de manera amigable que no se obtuvo permiso de cámara, registra `evidenciaUrl = null` y `estadoEvidencia = "permiso_denegado"`, y permite continuar y finalizar la sesión normalmente.
- **Cámara no disponible o fallo de inicialización/captura:** Se captura la excepción (`CameraException`), se notifica sin bloquear la interfaz, se registra `evidenciaUrl = null` y `estadoEvidencia = "error_camara"`, y la sesión finaliza y se guarda en Firestore.
- **Error de subida a Firebase Storage:** Si falla la transferencia de red al subir la foto, se guarda la sesión en Firestore indicando `estadoEvidencia = "error_subida"` sin perder el registro del cepillado.

## 6. Reglas de Negocio y Restricciones
- **Prohibición de simulaciones:** Está estrictamente prohibido usar imágenes precargadas, assets estáticos, capturas de pantalla o animaciones en reemplazo de la cámara real.
- **Solo durante sesión activa:** La cámara no puede activarse fuera de una sesión de cepillado en curso.
- **Privacidad:** En demostraciones no se deben capturar rostros ni datos personales reales de menores (enfocar cepillo/mano o entorno de demostración).
- **Seguridad en Storage:** Solo el apoderado propietario (`request.auth.uid == apoderadoUid`) puede subir y leer sus evidencias.

## 7. Criterios de Aceptación Verificables
- **CA-004.1:** La captura se dispara de forma aleatoria únicamente mientras existe una sesión de cepillado activa.
- **CA-004.2:** Antes de abrir la cámara, se informa al usuario y se solicita permiso nativo de Android.
- **CA-004.3:** La fotografía capturada proviene de la cámara física real, se sube a Firebase Storage y su referencia queda guardada en `brushing_sessions/{sessionId}`.
- **CA-004.4:** Si el permiso es denegado o la cámara falla, la sesión no se bloquea y se guarda en Firestore indicando que no se obtuvo evidencia.

## 8. Casos de Prueba Relacionados
- **P-07:** Captura aleatoria durante sesión activa.
- **P-08:** Permiso de cámara denegado.
- **P-09:** Finalizar sesión.
