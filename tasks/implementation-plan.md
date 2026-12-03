# Plan de Implementación y Trazabilidad SDD — HappyBee MVP

## 1. Trazabilidad Requerimientos -> Especificaciones -> Tareas -> Pruebas

| Requerimiento | Especificación | Tareas Clave de Implementación | Pruebas / Evidencias |
| :--- | :--- | :--- | :--- |
| **RF-01 / RF-02** | `specs/001-authentication.md` | Configurar Firebase Auth, `AuthService`, `AuthProvider`, pantallas de login/registro/logout y protección de rutas. | `P-01`, `P-02`, `P-03`, `P-05` · Hito 2 |
| **RF-03** | `specs/002-child-profile.md` | Crear `ChildModel`, `FirestoreService` para `children/{childId}`, formulario de creación/edición y Security Rules. | `P-04`, `P-05`, `P-10` · Hito 3 |
| **RF-05** | `specs/003-brushing-experience.md` | Crear `BrushingSessionModel`, persistir sesión en `brushing_sessions/{sessionId}` y bloqueo anti-duplicados (`_isSaving`). | `P-06`, `P-09` · Hito 4 |
| **RF-06 / RF-07** | `specs/003-brushing-experience.md` | Temporizador de 120 s (2 min), 4 zonas de 30 s, guía visual del movimiento de barrido y progreso en pantalla. | `P-06`, `P-09` · Hito 4 |
| **RF-08** | `specs/004-camera-evidence.md` | Disparo aleatorio en sesión activa, aviso previo, permiso de cámara Android, plugin `camera`, subida a Storage y manejo de denegación/fallos. | `P-07`, `P-08`, `P-09` · Hito 4 |
| **RF-26** | `specs/005-brushing-history.md` | Panel del apoderado con perfil activo, métricas básicas de seguimiento e historial de sesiones desde Firestore. | `P-05`, `P-10`, `P-11` · Hito 5 |

## 2. Plan de Ejecución por Hitos (15 Días)
- **Hito 1 (Días 1–2 · Análisis y diseño):** Repositorio Git, `requirements.md`, `specs/001`–`005`, `docs/architecture.md`, `docs/database-model.md`, `tasks/` y propuesta inicial de marca.
- **Hito 2 (Días 3–5 · Base y autenticación):** Proyecto Flutter, vinculación Firebase, registro, login, logout y protección de rutas.
- **Hito 3 (Días 6–8 · Perfil y datos):** CRUD de perfil infantil en Firestore, persistencia al reiniciar y reglas de seguridad.
- **Hito 4 (Días 9–11 · Experiencia y cámara):** Temporizador de 2 minutos, guía por zonas y barrido, captura aleatoria con cámara real, subida a Storage y manejo de permiso denegado/fallo sin bloquear el guardado.
- **Hito 5 (Días 12–13 · Integración y pruebas):** Panel e historial, validación de reglas de acceso, ejecución de matriz de pruebas, corrección de defectos y cierre de documentación (`README.md` y `docs/user-manual.md`).
- **Hito 6 (Días 14–15 · Distribución y defensa):** `app-release.apk` en GitHub Release (`v1.0.0`), `app-release.aab` firmado con keystore seguro, manual de marca, piezas de Google Play, ficha comercial y defensa individual de 10–12 minutos.