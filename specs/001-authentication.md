# Especificación 001: Autenticación y Gestión de Sesión del Apoderado

## 1. Identificación
- **Identificador:** SPEC-001
- **Nombre:** Autenticación y Gestión de Sesión del Apoderado
- **Versión:** 1.0.0
- **Estado:** Aprobada
- **Requerimientos asociados:** RF-01 / RF-02

## 2. Objetivo y Descripción
Permitir que un apoderado registre una cuenta nueva, inicie sesión y cierre sesión utilizando **Firebase Authentication** (correo electrónico y contraseña), creando además su documento base en `users/{uid}` y restringiendo el acceso a las pantallas privadas de la aplicación cuando no exista una sesión activa.

## 3. Actor Involucrado
- **Apoderado:** Único rol habilitado en el MVP para administrar cuentas, perfiles infantiles y visualizar historial de cepillado.

## 4. Precondiciones y Dependencias
- Proyecto configurado en Firebase con **Firebase Authentication** habilitado (proveedor Correo/Contraseña activo).
- Dependencias Flutter `firebase_core`, `firebase_auth` y `cloud_firestore` instaladas y configuradas.
- Conexión a Internet disponible para validar credenciales contra Firebase.

## 5. Flujos de Ejecución
### 5.1 Flujo Principal (Registro e Inicio de Sesión)
1. El usuario abre la aplicación HappyBee.
2. El sistema verifica el estado de sesión en Firebase Authentication (`authStateChanges`).
3. Si no hay sesión activa, presenta la pantalla de **Inicio de Sesión** con opción de ir a **Registro**.
4. En **Registro**, el apoderado ingresa nombre completo, correo electrónico y contraseña (mínimo 6 caracteres) y presiona *Crear cuenta*.
5. Firebase Authentication crea el usuario y devuelve su `uid`.
6. El sistema registra el documento `users/{uid}` en Cloud Firestore con `{ nombre, email, rol: "apoderado" }`.
7. El sistema redirige al **Panel del Apoderado**.
8. En **Inicio de Sesión**, el apoderado ingresa correo y contraseña válidos, Firebase autentica las credenciales y redirige al Panel del Apoderado.
9. En **Cierre de Sesión**, el apoderado presiona *Cerrar sesión*, Firebase invalida la sesión local y la app vuelve a la pantalla de Inicio de Sesión.

### 5.2 Flujos Alternativos y de Error
- **Campos vacíos o formato inválido:** El formulario valida localmente antes de llamar a Firebase y muestra mensajes claros junto a cada campo.
- **Credenciales incorrectas (`wrong-password`, `user-not-found`, `invalid-credential`):** El sistema captura `FirebaseAuthException` y muestra un mensaje comprensible en español sin bloquear la interfaz.
- **Correo ya registrado (`email-already-in-use`):** Se informa al usuario que el correo ya posee una cuenta registrada.
- **Sin conexión a Internet (`network-request-failed`):** Se informa el problema de conectividad y se permite reintentar.

## 6. Reglas de Negocio y Restricciones
- El único rol permitido en el MVP es `apoderado`.
- Las contraseñas nunca se almacenan en Firestore ni en almacenamiento local plano; las gestiona exclusivamente Firebase Authentication.
- Ninguna ruta interna (perfil infantil, sesión de cepillado o panel) es accesible sin sesión autenticada válida.

## 7. Criterios de Aceptación Verificables
- **CA-001.1:** Un apoderado puede crear una cuenta nueva con correo y contraseña válidos y queda registrado en Firebase Authentication y en `users/{uid}`.
- **CA-001.2:** Un apoderado registrado puede iniciar sesión con credenciales válidas y acceder al Panel del Apoderado.
- **CA-001.3:** Ante credenciales inválidas o campos erróneos, la app rechaza el acceso y muestra un mensaje comprensible en español.
- **CA-001.4:** Al cerrar y volver a abrir la aplicación sin cerrar sesión, la sesión activa se mantiene automáticamente.
- **CA-001.5:** Al cerrar sesión explícitamente, el usuario regresa al login y no puede volver atrás hacia pantallas protegidas.

## 8. Casos de Prueba Relacionados
- **P-01:** Registro con datos válidos.
- **P-02:** Inicio de sesión con credenciales válidas.
- **P-03:** Inicio de sesión con credenciales inválidas.
- **P-05:** Cerrar y volver a abrir la aplicación (persistencia de sesión).
