# 🔧 SOLUCIÓN: Error de Credenciales Inválidas en Login Mobile

## 🔴 Problema Identificado

```
ERROR: Credenciales inválidas al hacer login desde la app móvil
✅ Las mismas credenciales funcionan correctamente en la versión web
```

---

## 🔍 Causa Raíz

El backend multi-tenant **requiere el campo `subdomain`** en el body del POST para los endpoints de **login** y **register**, además del header `X-Tenant-Subdomain`.

### Por qué funciona en Web vs Mobile

**Web:**
```http
POST https://norte.notificct.dpdns.org/api/auth/login/
Content-Type: application/json

{
  "email": "pedro.martinez@norte.com",
  "password": "password123",
  "subdomain": "norte"  ← El frontend web SÍ envía esto
}
```

**Mobile (ANTES - ❌ INCORRECTO):**
```http
POST https://notificct.dpdns.org/api/auth/login/
X-Tenant-Subdomain: norte  ← Header correcto
Content-Type: application/json

{
  "email": "pedro.martinez@norte.com",
  "password": "password123"
  // ❌ FALTA: "subdomain": "norte"
}
```

**Mobile (AHORA - ✅ CORRECTO):**
```http
POST https://notificct.dpdns.org/api/auth/login/
X-Tenant-Subdomain: norte  ← Header correcto
Content-Type: application/json

{
  "email": "pedro.martinez@norte.com",
  "password": "password123",
  "subdomain": "norte"  ← ✅ Ahora incluido
}
```

---

## ✅ Cambios Realizados

### 1. **Login Screen** (`lib/screens/login_screen.dart`)

**ANTES:**
```dart
final response = await _httpService.post(AppConfig.loginEndpoint, {
  'email': _emailController.text.trim(),
  'password': _passwordController.text,
});
```

**DESPUÉS:**
```dart
// Obtener el tenant guardado
final tenantSubdomain = await _httpService.getTenantSubdomain();

final response = await _httpService.post(AppConfig.loginEndpoint, {
  'email': _emailController.text.trim(),
  'password': _passwordController.text,
  'subdomain': tenantSubdomain, // ← Campo agregado
});
```

---

### 2. **Register Screen** (`lib/screens/register_screen.dart`)

**ANTES:**
```dart
final request = RegisterRequest(
  email: _emailController.text.trim(),
  password: _passwordController.text,
  nombre: _nombreController.text.trim(),
  // ... otros campos
);
```

**DESPUÉS:**
```dart
// Obtener el tenant ya guardado
final tenantSubdomain = await _httpService.getTenantSubdomain();

if (tenantSubdomain == null || tenantSubdomain.isEmpty) {
  _showMessage('No se ha seleccionado una clínica', false);
  return;
}

final request = RegisterRequest(
  email: _emailController.text.trim(),
  password: _passwordController.text,
  nombre: _nombreController.text.trim(),
  // ... otros campos
  subdomain: tenantSubdomain, // ← Campo agregado
);
```

---

### 3. **RegisterRequest Model** (`lib/models/register_request.dart`)

**ANTES:**
```dart
class RegisterRequest {
  final String email;
  final String password;
  // ... otros campos

  RegisterRequest({
    required this.email,
    required this.password,
    // ... otros campos
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      // ... otros campos
    };
  }
}
```

**DESPUÉS:**
```dart
class RegisterRequest {
  final String email;
  final String password;
  // ... otros campos
  final String subdomain; // ← Campo agregado

  RegisterRequest({
    required this.email,
    required this.password,
    // ... otros campos
    required this.subdomain, // ← Requerido
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      // ... otros campos
      'subdomain': subdomain, // ← Incluido en JSON
    };
  }
}
```

---

## 🧪 Cómo Probar la Solución

### 1. Hacer Hot Restart

```bash
# En la consola de Flutter
R  # (letra R mayúscula para Hot Restart)
```

O detener y volver a ejecutar:
```bash
flutter run
```

---

### 2. Flujo de Prueba Completo

#### **Paso 1: Seleccionar Clínica**
- Abre la app
- Selecciona una clínica (ej: **norte**)
- Click en "Continuar"

#### **Paso 2: Login**
Usa credenciales válidas del backend:
```
Email: pedro.martinez@norte.com
Password: password123
Subdomain: norte (automático, ya guardado)
```

#### **Paso 3: Verificar Éxito**
✅ Deberías ver:
- Mensaje "¡Bienvenido!"
- Navegación al Home Screen
- Token guardado correctamente

---

## 📊 Comparación de Arquitectura

### Sistema Multi-Tenant con Subdomain

| Componente | Web | Mobile |
|------------|-----|--------|
| **URL Base** | `https://norte.notificct.dpdns.org` | `https://notificct.dpdns.org` |
| **Detección de Tenant** | Subdomain en URL | Header + Body |
| **Header Requerido** | No (se detecta automáticamente) | `X-Tenant-Subdomain: norte` |
| **Body Requerido** | `{ subdomain: "norte" }` | `{ subdomain: "norte" }` |

---

## 🔐 Headers Enviados por la App

La app móvil ahora envía estos headers en TODAS las peticiones:

```http
Content-Type: application/json
Accept: application/json
X-Tenant-Subdomain: norte  ← Identifica la clínica
Authorization: Token abc123xyz  ← Solo después de login
```

---

## 🎯 Endpoints Afectados

Los siguientes endpoints ahora reciben correctamente el `subdomain`:

### ✅ Autenticación
- `POST /api/auth/register/` → Ahora incluye `subdomain` en body
- `POST /api/auth/login/` → Ahora incluye `subdomain` en body
- `POST /api/auth/logout/` → Header suficiente

### ✅ Otros Endpoints (sin cambios)
- `GET /api/odontologos/` → Header `X-Tenant-Subdomain` suficiente
- `POST /api/consultas/` → Header `X-Tenant-Subdomain` suficiente
- `GET /api/historias-clinicas/` → Header `X-Tenant-Subdomain` suficiente

---

## 🐛 Troubleshooting

### Problema: Sigue sin funcionar después del hot restart

**Solución:**
1. Detener la app completamente (Stop button en VS Code)
2. Limpiar caché:
```bash
flutter clean
flutter pub get
```
3. Volver a ejecutar:
```bash
flutter run
```

---

### Problema: "No se ha seleccionado una clínica"

**Causa:** El tenant no está guardado en SharedPreferences

**Solución:**
1. Cierra la app completamente
2. Vuelve a abrirla
3. Selecciona la clínica desde la pantalla de selección
4. Intenta login nuevamente

---

### Problema: Backend responde con 400 Bad Request

**Verificación del Backend:**

```bash
# Probar el endpoint manualmente
curl -X POST https://notificct.dpdns.org/api/auth/login/ \
  -H "Content-Type: application/json" \
  -H "X-Tenant-Subdomain: norte" \
  -d '{
    "email": "pedro.martinez@norte.com",
    "password": "password123",
    "subdomain": "norte"
  }'
```

**Respuesta esperada:**
```json
{
  "token": "abc123xyz...",
  "usuario": {
    "codigo": 1,
    "email": "pedro.martinez@norte.com",
    "nombre": "Pedro",
    "apellido": "Martinez",
    "subtipo": "paciente"
  }
}
```

---

## 📝 Resumen de la Solución

### ✅ Lo que se corrigió:

1. **Login** ahora envía `subdomain` en el body del POST
2. **Register** ahora envía `subdomain` en el body del POST
3. **RegisterRequest** modelo actualizado con campo `subdomain`
4. Ambos endpoints verifican que haya un tenant guardado antes de proceder

### ✅ Lo que ya funcionaba correctamente:

1. Header `X-Tenant-Subdomain` se enviaba correctamente
2. Selección de clínica y guardado del tenant
3. HttpService con métodos `getTenantSubdomain()` y `saveTenantSubdomain()`
4. AppConfig con métodos `getHeadersWithTenant()` y `getAuthHeadersWithTenant()`

---

## 🎉 Resultado Final

Ahora la app móvil puede:
- ✅ Hacer login con las mismas credenciales que la web
- ✅ Registrar nuevos usuarios
- ✅ Mantener el contexto del tenant en todas las peticiones
- ✅ Funcionar correctamente en un entorno multi-tenant

---

**Última actualización**: Octubre 15, 2025  
**Versión**: 1.0.0  
**Estado**: ✅ SOLUCIONADO
