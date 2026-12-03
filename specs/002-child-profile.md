# Especificación 002: Gestión del Perfil Infantil

## 1. Identificación
- **Identificador:** SPEC-002
- **Nombre:** Gestión del Perfil Infantil
- **Versión:** 1.0.0
- **Estado:** Aprobada
- **Requerimientos asociados:** RF-03

## 2. Objetivo y Descripción
Permitir que el apoderado autenticado cree, consulte y actualice al menos un perfil infantil asociado a su `uid` en Cloud Firestore (`children/{childId}`), utilizando datos ficticios para demostración y protegiendo la privacidad de menores.

## 3. Actor Involucrado
- **Apoderado:** Crea, consulta y edita los datos del perfil infantil asociado a su cuenta.

## 4. Precondiciones y Dependencias
- Apoderado autenticado en Firebase Authentication (`SPEC-001`).
- Cloud Firestore habilitado con colección `children` y reglas de seguridad activas.

## 5. Flujos de Ejecución
### 5.1 Flujo Principal (Crear, Consultar y Actualizar Perfil)
1. Desde el Panel del Apoderado, si no existe un perfil infantil, se muestra la acción *Crear perfil infantil* (o *Editar perfil* si ya existe).
2. El apoderado ingresa o modifica: **nombre (alias/ficticio)**, **edad** (rango objetivo 7 a 12 años) y **avatar** (selección predefinida ilustrada de HappyBee).
3. El sistema valida los campos del formulario.
4. Al guardar, el sistema crea o actualiza el documento en `children/{childId}` incluyendo `apoderadoUid = currentUser.uid`.
5. Al consultar el panel o reiniciar la aplicación, el sistema obtiene los perfiles filtrados por `apoderadoUid == currentUser.uid` y los muestra en pantalla.

### 5.2 Flujos Alternativos y de Error
- **Nombre vacío o edad fuera de formato numérico válido:** Se detiene el envío y se solicita corregir el campo.
- **Intento de acceso a perfil ajeno:** Las Firebase Security Rules deniegan la lectura o escritura si `resource.data.apoderadoUid != request.auth.uid`.
- **Error de red al guardar:** Se muestra notificación de error y se conserva el estado del formulario para reintentar.

## 6. Reglas de Negocio y Restricciones
- Todo documento en `children` debe contener obligatoriamente el campo `apoderadoUid` coincidente con el `uid` autenticado.
- Para demostraciones y pruebas solo se utilizarán nombres ficticios y avatares ilustrados (nunca datos personales reales ni fotos de perfil reales de menores).
- La restricción de propiedad debe cumplirse tanto en la consulta del cliente como en las Security Rules de Firestore.

## 7. Criterios de Aceptación Verificables
- **CA-002.1:** El apoderado autenticado puede crear un perfil infantil con nombre, edad y avatar, persistiendo en `children/{childId}` en Firestore.
- **CA-002.2:** El apoderado puede consultar y actualizar los datos del perfil infantil y ver los cambios reflejados inmediatamente.
- **CA-002.3:** Al cerrar y reabrir la aplicación, el perfil infantil se recupera intacto desde Firestore.
- **CA-002.4:** Un apoderado no puede leer ni modificar documentos `children` pertenecientes a otro `apoderadoUid` (bloqueado por Security Rules).

## 8. Casos de Prueba Relacionados
- **P-04:** Crear y editar perfil infantil.
- **P-05:** Cerrar y volver a abrir la aplicación.
- **P-10:** Acceso a datos de otro apoderado.
