# Modelo de Datos y Reglas de Seguridad — HappyBee MVP

## 1. Nota de Entorno y Plan de Firebase
- El proyecto opera bajo el **plan gratuito Spark de Firebase** (sin facturación Blaze), por lo que **Firebase Authentication** y **Cloud Firestore** están activos y operativos, mientras que **Cloud Storage** no está habilitado.
- Cuando se captura una fotografía durante una sesión activa y no existe almacenamiento en la nube disponible (o ocurre un fallo de cámara/permiso), la sesión igual se guarda en Cloud Firestore con `evidenciaUrl: null` y `estadoEvidencia` indicando el resultado (`"almacenada_local"`, `"permiso_denegado"` o `"error_camara"`).

## 2. Colecciones en Cloud Firestore

### 2.1 `users/{uid}`
| Campo | Tipo | Descripción |
| :--- | :--- | :--- |
| `nombre` | `String` | Nombre del apoderado registrado. |
| `email` | `String` | Correo electrónico de la cuenta. |
| `rol` | `String` | Valor fijo `"apoderado"`. |
| `createdAt` | `Timestamp` | Fecha y hora de registro. |

### 2.2 `children/{childId}`
| Campo | Tipo | Descripción |
| :--- | :--- | :--- |
| `apoderadoUid` | `String` | UID del apoderado propietario (`users/{uid}`). |
| `nombre` | `String` | Nombre o alias ficticio del niño/a (7 a 12 años). |
| `edad` | `int` | Edad del niño/a. |
| `avatar` | `String` | Identificador del avatar ilustrado de HappyBee. |
| `updatedAt` | `Timestamp` | Última modificación del perfil. |

### 2.3 `brushing_sessions/{sessionId}`
| Campo | Tipo | Descripción |
| :--- | :--- | :--- |
| `childId` | `String` | ID del perfil infantil (`children/{childId}`). |
| `apoderadoUid` | `String` | UID del apoderado propietario. |
| `fecha` | `Timestamp` | Fecha y hora de finalización de la sesión. |
| `duracion` | `int` | Duración registrada en segundos (objetivo: `120`). |
| `estado` | `String` | Estado de la sesión (`"completada"`). |
| `evidenciaUrl` | `String?` | URL remota o `null` en plan Spark / sin evidencia remota. |
| `estadoEvidencia` | `String` | `"almacenada_local"`, `"permiso_denegado"`, `"error_camara"` o `"error_subida"`. |

## 3. Reglas de Seguridad de Cloud Firestore

rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
    match /children/{childId} {
      allow read, update, delete: if request.auth != null
        && resource.data.apoderadoUid == request.auth.uid;
      allow create: if request.auth != null
        && request.resource.data.apoderadoUid == request.auth.uid;
    }
    match /brushing_sessions/{sessionId} {
      allow read, update, delete: if request.auth != null
        && resource.data.apoderadoUid == request.auth.uid;
      allow create: if request.auth != null
        && request.resource.data.apoderadoUid == request.auth.uid;
    }
  }
}