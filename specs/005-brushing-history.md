# Especificación 005: Panel del Apoderado e Historial de Cepillado

## 1. Identificación
- **Identificador:** SPEC-005
- **Nombre:** Panel del Apoderado e Historial de Cepillado
- **Versión:** 1.0.0
- **Estado:** Aprobada
- **Requerimientos asociados:** RF-26, RF-05

## 2. Objetivo y Descripción
Brindar al apoderado autenticado una vista consolidada donde pueda visualizar el perfil infantil activo, indicadores básicos de seguimiento (total de sesiones registradas, duración acumulada/promedio y última sesión) y el historial cronológico de sesiones de cepillado con su estado y estado de evidencia.

## 3. Actor Involucrado
- **Apoderado:** Consulta el avance, historial de sesiones y detalles de evidencia de sus perfiles infantiles.

## 4. Precondiciones y Dependencias
- Apoderado autenticado (`SPEC-001`).
- Perfil infantil creado (`SPEC-002`) y sesiones registradas en Firestore (`SPEC-003` y `SPEC-004`).

## 5. Flujos de Ejecución
### 5.1 Flujo Principal
1. Al ingresar al Panel del Apoderado tras iniciar sesión, la aplicación consulta en Cloud Firestore:
   - El perfil infantil donde `apoderadoUid == currentUser.uid`.
   - Las sesiones en `brushing_sessions` donde `apoderadoUid == currentUser.uid` ordenadas por `fecha` descendente.
2. El panel muestra:
   - Tarjeta resumen del perfil infantil (nombre, edad, avatar) con botón de edición y botón principal *Iniciar sesión de cepillado*.
   - Indicadores básicos de seguimiento: cantidad de sesiones completadas, tiempo total/promedio cepillado y sesiones con evidencia.
   - Listado cronológico del historial de sesiones mostrando fecha, hora, duración en segundos/minutos, estado de la sesión y estado de evidencia (`capturada`, `permiso_denegado`, `error_camara` o visualización de evidencia si existe).

### 5.2 Flujos Alternativos y de Error
- **Sin sesiones registradas aún:** Se muestra un estado vacío claro invitando a iniciar la primera sesión de cepillado.
- **Sin perfil infantil creado aún:** Se destaca la tarjeta de configuración inicial para crear el perfil infantil antes de iniciar cepillado.
- **Intento de consulta no autorizada:** Firestore Security Rules bloquea cualquier lectura cuyo `apoderadoUid` no coincida con `request.auth.uid`.

## 6. Reglas de Negocio y Restricciones
- El historial debe mostrar exclusivamente registros pertenecientes al `apoderadoUid` autenticado.
- Los datos deben actualizarse tras finalizar una nueva sesión y persistir al cerrar y volver a abrir la aplicación.

## 7. Criterios de Aceptación Verificables
- **CA-005.1:** El Panel del Apoderado visualiza correctamente el perfil infantil, los indicadores básicos de seguimiento y el listado de sesiones registradas.
- **CA-005.2:** Al registrar una nueva sesión (con o sin evidencia), esta aparece en el historial del panel con fecha, hora, duración y estado correctos.
- **CA-005.3:** Al cerrar y volver a abrir la app, todo el historial y las métricas siguen disponibles desde Firestore.
- **CA-005.4:** Un apoderado no puede consultar el historial ni evidencias de otro apoderado.

## 8. Casos de Prueba Relacionados
- **P-05:** Cerrar y volver a abrir la aplicación.
- **P-10:** Acceso a datos de otro apoderado.
- **P-11:** Consultar panel e historial.
