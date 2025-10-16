# 🔧 Configuración para Desarrollo Local

## 📱 Configuración Actual

La app móvil ahora está configurada para conectarse a tu servidor Django local:

```
URL Base: http://192.168.1.8:8000
IP de tu PC: 192.168.1.8
Red WiFi: 192.168.1.x
```

---

## ✅ Checklist Antes de Probar

### 1. **Servidor Django Debe Estar Corriendo**

En la terminal del backend Django, ejecuta:

```bash
python manage.py runserver 0.0.0.0:8000
```

⚠️ **IMPORTANTE**: Usa `0.0.0.0:8000` **NO** `127.0.0.1:8000`

**¿Por qué?**
- `127.0.0.1` = Solo accesible desde la misma PC
- `0.0.0.0` = Accesible desde cualquier dispositivo en la red local

---

### 2. **Configuración de Django Settings**

En tu `settings.py` del backend, verifica:

```python
# Permitir conexiones desde cualquier host en desarrollo
ALLOWED_HOSTS = [
    'localhost',
    '127.0.0.1',
    '192.168.1.8',      # ← Tu IP local
    '192.168.1.*',      # ← Toda tu red local
    '*',                # ← Cualquier host (solo para desarrollo)
]

# CORS (si usas django-cors-headers)
CORS_ALLOWED_ORIGINS = [
    "http://localhost:3000",
    "http://127.0.0.1:3000",
    "http://192.168.1.8:8000",
]

# O permitir todos en desarrollo:
CORS_ALLOW_ALL_ORIGINS = True  # Solo para desarrollo
```

---

### 3. **Firewall de Windows**

Si el firewall bloquea la conexión, agrega una regla:

**Opción A: Desactivar temporalmente (más fácil)**
```powershell
# En PowerShell como Administrador
Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled False
```

**Opción B: Agregar regla específica (recomendado)**
```powershell
# En PowerShell como Administrador
New-NetFirewallRule -DisplayName "Django Dev Server" -Direction Inbound -Protocol TCP -LocalPort 8000 -Action Allow
```

---

### 4. **Ambos Dispositivos en la Misma Red WiFi**

Verifica que:
- ✅ Tu PC está conectado a WiFi: **192.168.1.8**
- ✅ Tu teléfono está conectado a la **misma red WiFi**
- ✅ El teléfono tiene una IP como: **192.168.1.xxx**

**Para verificar la IP del teléfono:**
- Android: Settings → About Phone → Status → IP Address
- iOS: Settings → WiFi → (i) → IP Address

---

## 🚀 Pasos para Probar

### 1. **Iniciar el Servidor Django**

```bash
cd C:\Users\asus\Documents\Nueva carpeta (5)\sitwo-project-mobile-master\..\..\backend
python manage.py runserver 0.0.0.0:8000
```

Deberías ver:
```
Django version 5.1.2, using settings 'dental_clinic.settings'
Starting development server at http://0.0.0.0:8000/
Quit the server with CTRL-BREAK.
```

---

### 2. **Verificar Conectividad desde el Teléfono**

Abre el navegador en tu teléfono y ve a:
```
http://192.168.1.8:8000/api/health/
```

**Resultado esperado:**
```json
{
  "status": "ok",
  "environment": "development"
}
```

Si ves esto, ✅ **la conexión funciona**.

---

### 3. **Hot Reload de la App Flutter**

En la terminal donde está corriendo Flutter:

```
r  ← Presiona 'r' para hot reload
```

O para reiniciar completamente:

```
R  ← Presiona 'R' para hot restart
```

---

### 4. **Intentar Login**

En la app móvil:
1. Selecciona clínica: **norte**
2. Ingresa credenciales:
   ```
   Email: juan.perez@norte.com
   Password: norte123
   ```
3. Click en "Iniciar Sesión"

---

## 📊 Lo Que Deberías Ver

### En la Terminal del Backend Django:

```
=== DEBUG LOGIN ===
Tenant guardado: norte
Email: juan.perez@norte.com
Endpoint: /api/auth/login/

📤 Enviando datos de login:
  - email: juan.perez@norte.com
  - subdomain: norte
  - password: *********

=== HTTP POST DEBUG ===
URL: http://192.168.1.8:8000/api/auth/login/
Headers: {Content-Type: application/json, Accept: application/json, X-Tenant-Subdomain: norte}
Body: {"email":"juan.perez@norte.com","password":"norte123","subdomain":"norte"}

INFO 2025-10-15 21:30:00,123 views_auth 🔐 Petición de login recibida - IP: 192.168.1.100
INFO 2025-10-15 21:30:00,125 views_auth 📧 Intento de login para: juan.perez@norte.com
INFO 2025-10-15 21:30:00,130 views_auth 🏢 Tenant: norte
INFO 2025-10-15 21:30:00,135 views_auth ✅ Login exitoso - Usuario: juan.perez@norte.com
```

### En la Terminal de Flutter:

```
Response Status: 200
Response Body: {"token":"abc123xyz...","usuario":{...}}
✅ Respuesta recibida: [token, usuario]
```

---

## 🐛 Troubleshooting

### Problema: "Connection refused" o "Failed to connect"

**Causa:** El servidor Django no está corriendo o no es accesible.

**Solución:**
1. Verifica que Django esté corriendo con `0.0.0.0:8000`
2. Verifica firewall
3. Prueba desde el navegador del teléfono: `http://192.168.1.8:8000/api/health/`

---

### Problema: "Network unreachable"

**Causa:** Dispositivos en diferentes redes WiFi.

**Solución:**
1. Conecta ambos a la misma red WiFi
2. Verifica IPs con `ipconfig` (PC) y Settings (teléfono)

---

### Problema: Sigue sin aparecer logs en Django

**Causa:** La IP cambió.

**Solución:**
1. Ejecuta `ipconfig` nuevamente
2. Si la IP cambió, actualiza `app_config.dart`
3. Hot reload en Flutter

---

## 🔄 Cambiar Entre Desarrollo y Producción

### Desarrollo Local (Ahora):
```dart
static const String baseUrl = 'http://192.168.1.8:8000';
```

### Producción (Cuando despliegues):
```dart
static const String baseUrl = 'https://notificct.dpdns.org';
```

---

## 📝 Notas Importantes

- ⚠️ **NUNCA** uses `http://127.0.0.1:8000` en la app móvil (solo funciona en emulador Android con `10.0.2.2`)
- ✅ **SIEMPRE** usa la IP local real cuando pruebes en dispositivo físico
- 🔒 Para producción, **SIEMPRE** usa HTTPS

---

**Última actualización**: Octubre 15, 2025  
**Versión**: 1.0.0 (Desarrollo Local)  
**Estado**: ✅ Configurado para desarrollo local
