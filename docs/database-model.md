# Modelo de Datos y Reglas de Seguridad — HappyBee MVP

## 1. Colecciones en Cloud Firestore

### 1.1 `users/{uid}`
| Campo | Tipo | Descripción |
| :--- | :--- | :--- |
| `nombre` | `String` | Nombre del apoderado registrado. |
| `email` | `String` | Correo electrónico de la cuenta. |
| `rol` | `String` | Valor fijo `"apoderado"`. |
| `createdAt` | `Timestamp` | Fecha y hora de registro. |

### 1.2 `children/{childId}`
| Campo | Tipo | Descripción |
| :--- | :--- | :--- |
| `apoderadoUid` | `String` | UID del apoderado propietario (`users/{uid}`). |
| `nombre` | `String` | Nombre o alias ficticio del niño/a (7 a 12 años). |
| `edad` | `int` | Edad del niño/a. |
| `avatar` | `String` | Identificador del avatar ilustrado de HappyBee. |
| `updatedAt` | `Timestamp` | Última modificación del perfil. |

### 1.3 `brushing_sessions/{sessionId}`
| Campo | Tipo | Descripción |
| :--- | :--- | :--- |
| `childId` | `String` | ID del perfil infantil (`children/{childId}`). |
| `apoderadoUid` | `String` | UID del apoderado propietario. |
| `fecha` | `Timestamp` | Fecha y hora de finalización de la sesión. |
| `duracion` | `int` | Duración registrada en segundos (objetivo: `120`). |
| `estado` | `String` | Estado de la sesión (`"completada"`). |
| `evidenciaUrl` | `String?` | URL de descarga en Firebase Storage o `null`. |
| `estadoEvidencia` | `String` | `"capturada"`, `"permiso_denegado"`, `"error_camara"` o `"error_subida"`. |

## 2. Estructura en Firebase Storage
```text
evidencias/{apoderadoUid}/{sessionId}.jpg

3. Firebase Security Rules

3.1 Cloud Firestore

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

3.2 Firebase Storage

rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /evidencias/{apoderadoUid}/{fileName} {
      allow read, write: if request.auth != null
        && request.auth.uid == apoderadoUid;
    }
  }
}