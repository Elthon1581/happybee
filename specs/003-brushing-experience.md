# Especificación 003: Experiencia Guiada e Interactiva de Cepillado

## 1. Identificación
- **Identificador:** SPEC-003
- **Nombre:** Experiencia Guiada e Interactiva de Cepillado
- **Versión:** 1.0.0
- **Estado:** Aprobada
- **Requerimientos asociados:** RF-05, RF-06, RF-07

## 2. Objetivo y Descripción
Proporcionar una experiencia visual guiada e interactiva de **2 minutos (120 segundos)** para apoyar al niño en su rutina de cepillado, indicando mediante temporizador, progreso visual y guía por zonas bucales el movimiento de barrido recomendado, y registrando la sesión en Cloud Firestore (`brushing_sessions/{sessionId}`) sin duplicaciones.

## 3. Actor Involucrado
- **Niño/a (7 a 12 años) acompañado/a por su Apoderado:** Ejecuta la rutina guiada bajo la sesión del apoderado y el perfil infantil seleccionado.

## 4. Precondiciones y Dependencias
- Sesión activa del apoderado (`SPEC-001`) y al menos un perfil infantil creado (`SPEC-002`).
- Integración lista con el módulo de evidencia por cámara (`SPEC-004`) para disparo aleatorio durante la sesión activa.

## 5. Flujos de Ejecución
### 5.1 Flujo Principal
1. Desde el Panel del Apoderado, se selecciona el perfil infantil y se presiona *Iniciar cepillado*.
2. La pantalla de sesión inicia un temporizador regresivo de **120 segundos** (2 minutos), dividido en **4 zonas de 30 segundos** cada una:
   - **Zona 1 (02:00 – 01:30):** Muelas y dientes superiores derechos (movimiento de barrido suave de encía a diente).
   - **Zona 2 (01:30 – 01:00):** Muelas y dientes superiores izquierdos (barrido circular y vertical).
   - **Zona 3 (01:00 – 00:30):** Muelas y dientes inferiores izquierdos (barrido de abajo hacia arriba).
   - **Zona 4 (00:30 – 00:00):** Muelas y dientes inferiores derechos y lengua (barrido completo).
3. Durante la sesión, la interfaz muestra el reloj en formato `MM:SS`, barra de progreso, indicador de zona activa e ilustración/guía visual del movimiento de barrido.
4. En un instante aleatorio dentro de la sesión activa (entre el segundo 25 y el segundo 95), se activa el flujo de evidencia por cámara (`SPEC-004`).
5. Al llegar el temporizador a `00:00` (o al confirmar finalización), el sistema bloquea el botón de guardado para evitar doble envío, calcula la duración real transcurrida y guarda el registro en `brushing_sessions/{sessionId}` con `childId`, `apoderadoUid`, `fecha`, `duracion`, `estado`, `evidenciaUrl` y `estadoEvidencia`.
6. Se muestra pantalla/mensaje de felicitación y se retorna al Panel del Apoderado.

### 5.2 Flujos Alternativos y de Error
- **Cancelación anticipada:** Si el usuario abandona la sesión antes de completarla, se solicita confirmación; si confirma salir, no se registra como sesión completada (o se descarta según acción explícita) y se liberan recursos de temporizador y cámara.
- **Doble pulsación al finalizar:** Un flag de estado (`_isSaving`) deshabilita acciones repetidas mientras se ejecuta la escritura en Firestore, garantizando un único documento por sesión.

## 6. Reglas de Negocio y Restricciones
- Duración estándar de la sesión guiada: **120 segundos** (2 minutos), estructurada en 4 zonas bucales con instrucción visual de barrido.
- Cada finalización de sesión debe generar **exactamente un documento** en `brushing_sessions/{sessionId}`.
- El registro debe asociarse obligatoriamente al `childId` activo y al `apoderadoUid` autenticado.

## 7. Criterios de Aceptación Verificables
- **CA-003.1:** Al iniciar la sesión, el temporizador de 2 minutos (120 s) y la guía visual por zonas con técnica de barrido funcionan de manera sincronizada.
- **CA-003.2:** Al finalizar la sesión, se almacena un único registro en `brushing_sessions/{sessionId}` con fecha, hora, duración, estado, perfil infantil y metadatos de evidencia.
- **CA-003.3:** Múltiples clics rápidos sobre el botón de finalizar no crean registros duplicados en Firestore.

## 8. Casos de Prueba Relacionados
- **P-06:** Iniciar sesión de cepillado.
- **P-09:** Finalizar sesión.
