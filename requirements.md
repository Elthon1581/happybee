# HappyBee — Especificación de Requerimientos del MVP

- **Proyecto:** HappyBee (MVP Móvil Android)
- **Asignatura:** CP-430-0 Desarrollo de Aplicaciones Móviles
- **Carrera:** TNS en Computación e Informática Mención Programación (V)
- **Docente:** Iván Estrada Ríos
- **Enfoque:** Spec-Driven Development (SDD)

## 1. Propósito y Contexto del Producto
HappyBee es una aplicación móvil orientada a apoyar a niñas y niños de **7 a 12 años** en la formación de hábitos de higiene bucal mediante una experiencia guiada e interactiva, complementada con herramientas de seguimiento para sus **apoderados**.

El alcance de esta entrega corresponde exclusivamente a un **Producto Mínimo Viable (MVP)** para **Android**, construido con **Flutter y Dart**, respaldado por servicios reales de **Firebase** (Authentication, Cloud Firestore y Firebase Storage), con control de versiones en **Git y GitHub** y empaquetado distribuible (**APK release** y **Android App Bundle firmado**).

## 2. Alcance Funcional Obligatorio

| ID | Funcionalidad | Alcance y Resultado Mínimo Verificable |
| :--- | :--- | :--- |
| **RF-01 / RF-02** | Usuarios y autenticación | Registro, inicio y cierre de sesión mediante Firebase Authentication (correo y contraseña, como mínimo). El alcance de roles se limita al **apoderado**. |
| **RF-03** | Perfil infantil | Crear, consultar y actualizar al menos un perfil infantil asociado al apoderado autenticado (con datos ficticios para demostración). |
| **RF-05** | Registro de cepillado | Guardar fecha, hora, duración, estado y asociación al perfil infantil en Firestore, evitando duplicados por una única acción de finalización. |
| **RF-06** | Guía interactiva | Experiencia visual guiada de aproximadamente **2 minutos** (120 segundos) con temporizador y guía de avance. |
| **RF-07** | Técnica de cepillado | Instrucciones visuales del movimiento de barrido y orientación por zonas bucales durante la sesión. |
| **RF-08** | Evidencia mediante cámara | Captura de fotografía real mediante la cámara del dispositivo Android, de forma aleatoria y **solo durante una sesión activa**, previa información al usuario y autorización del sistema operativo. Si se deniega el permiso o falla la cámara, la sesión puede finalizar y guardarse indicando que no se obtuvo evidencia. |
| **RF-26** | Panel del apoderado | Visualizar perfil infantil, sesiones registradas (historial) y datos básicos de seguimiento pertenecientes al apoderado autenticado. |

## 3. Reglas y Condiciones de Aceptación
- **Servicios reales:** La autenticación y la persistencia deben funcionar con servicios reales de Firebase. No se aceptan datos simulados o mocks como solución final.
- **Persistencia:** Los datos de usuario, perfiles infantiles y sesiones deben mantenerse al cerrar y volver a abrir la aplicación.
- **Aislamiento y seguridad por propietario:** El apoderado solo puede consultar y modificar los perfiles, sesiones y evidencias que le pertenecen. Esto debe exigirse mediante **Firebase Security Rules**, no solo ocultando opciones en la interfaz.
- **Cámara real:** Debe utilizarse la cámara real del dispositivo Android (no imágenes precargadas, capturas de pantalla ni animaciones).
- **Ciclo de captura y tolerancia a fallos:** La captura ocurre solo en sesión activa, tras informar al usuario y solicitar permiso al sistema operativo. Si el permiso es denegado o la cámara falla, la sesión debe poder finalizar y guardarse indicando ausencia de evidencia.
- **Sin duplicación de sesiones:** Una única acción de finalización de sesión no debe generar registros duplicados.
- **Almacenamiento de evidencia y metadatos:** Las fotografías capturadas se almacenan en **Firebase Storage** con acceso restringido, y **Cloud Firestore** almacena los metadatos y la referencia (`evidenciaUrl` / `estadoEvidencia`).
- **Privacidad y datos de prueba:** Se utilizarán exclusivamente datos ficticios en demostraciones. No se recopilarán fotografías ni datos personales reales de menores.
- **Seguridad de credenciales y repositorio:** Prohibido incluir archivos de servicio privados, contraseñas, tokens, keystores ni claves de firma en el repositorio. Se debe configurar `.gitignore` y resguardar el keystore fuera del control de versiones y de la entrega.

## 4. Elementos Fuera de Alcance (Futuras Iteraciones)
Quedan explícitamente fuera del alcance de este MVP:
- Escaneo de alimentos, evaluación nutricional o catálogo de colaciones.
- Citas odontológicas, servicios profesionales, pagos o suscripciones.
- Integración con CERN o notificaciones push.
- Sincronización offline avanzada o dashboard estadístico avanzado.
- Versiones web o iOS.

## 5. Requisitos Técnicos y de Distribución
- **Framework y lenguaje:** Flutter y Dart.
- **Backend:** Firebase Authentication, Cloud Firestore, Firebase Storage y Firebase Security Rules.
- **Cámara:** Plugin `camera` de Flutter (o alternativa técnicamente justificada que use la cámara real del dispositivo).
- **Control de versiones:** Git y GitHub con commits pequeños, frecuentes y descriptivos; etiqueta de versión (ej. `v1.0.0`) y GitHub Release con `app-release.apk`.
- **Empaquetado Android:**
  - APK release (`build/app/outputs/flutter-apk/app-release.apk`) instalado y probado en dispositivo Android.
  - Android App Bundle firmado (`build/app/outputs/bundle/release/app-release.aab`) generado con keystore propio y verificado.

## 6. Trazabilidad SDD
Cada requerimiento (`RF-01/02`, `RF-03`, `RF-05`, `RF-06`, `RF-07`, `RF-08`, `RF-26`) se vincula a una especificación en `specs/`, a tareas en `tasks/implementation-plan.md`, a casos de prueba en `tasks/test-plan.md` y a evidencias/commits verificables en el repositorio.
