# 🔍 DIAGNÓSTICO RÁPIDO - Login Mobile vs Web

## 📊 Situación Actual

- ✅ **Web funciona**: Las credenciales funcionan correctamente
- ❌ **Mobile falla**: Error "Credenciales inválidas"
- 🔧 **Cambio realizado**: URL cambiada a `http://192.168.1.8:8000`

---

## 🎯 PRUEBA INMEDIATA

### **Paso 1: Abrir la App**

La app debería mostrar la pantalla de **Selección de Clínica**.

---

### **Paso 2: Seleccionar Clínica**

Elige cualquiera: **Norte**, **Sur**, **Este**, o **Centro**

---

### **Paso 3: Intentar Login**

Usa las **MISMAS credenciales que funcionan en web**:

```
Email: [el que usas en web]
Password: [el que usas en web]
```

---

### **Paso 4: Observar los LOGS**

#### **En la consola de Flutter (móvil)** deberías ver:

```
=== DEBUG LOGIN ===
Tenant guardado: norte
Email: tu.email@norte.com
Endpoint: /api/auth/login/

📤 Enviando datos de login:
  - email: tu.email@norte.com
  - subdomain: norte
  - password: *********

=== HTTP POST DEBUG ===
URL: http://192.168.1.8:8000/api/auth/login/
Headers: {Content-Type: application/json, Accept: application/json, X-Tenant-Subdomain: norte}
Body: {"email":"...","password":"...","subdomain":"norte"}

Response Status: [ESTO ES CLAVE]
Response Body: [ESTO TAMBIÉN]
```

#### **Analizar el Response Status:**

| Status | Significado | Causa |
|--------|-------------|-------|
| **200** | ✅ Login exitoso | Todo funciona, deberías entrar |
| **401** | ❌ Credenciales inválidas | Usuario/contraseña incorrectos O tenant incorrecto |
| **400** | ❌ Bad Request | Faltan datos o formato incorrecto |
| **500** | ❌ Error del servidor | Problema en Django |
| **Timeout** | ❌ Sin conexión | Django no accesible desde el móvil |

---

## 🔍 ESCENARIOS POSIBLES

### **ESCENARIO A: No aparece NADA en consola**

**Causa:** Los logs de depuración no se activaron.

**Solución:**
1. Detén la app (Ctrl+C)
2. Ejecuta: `flutter clean`
3. Ejecuta: `flutter run`
4. Intenta login nuevamente

---

### **ESCENARIO B: Aparece "Timeout" o "Connection refused"**

**Causa:** El móvil NO puede alcanzar el servidor Django.

**Verificar:**

1. **¿Django está corriendo con 0.0.0.0?**
   ```bash
   python manage.py runserver 0.0.0.0:8000
   ```

2. **¿Desde el navegador del móvil puedes abrir?**
   ```
   http://192.168.1.8:8000/api/health/
   ```
   
   - Si SÍ carga → Flutter configurado mal
   - Si NO carga → Problema de red/firewall

3. **¿Ambos en la misma WiFi?**
   - PC: 192.168.1.8
   - Móvil: 192.168.1.xxx (debe ser la misma red)

---

### **ESCENARIO C: Response Status 401**

**Causa:** La petición SÍ llega al servidor, pero las credenciales son rechazadas.

**Verificar en la consola de Django:**

¿Aparecen estos logs?
```
INFO views_auth 🔐 Petición de login recibida - IP: 192.168.1.xxx
INFO views_auth 📧 Intento de login para: tu.email@norte.com
INFO views_auth 🏢 Tenant: norte
ERROR views_auth ❌ Credenciales inválidas
```

**Si SÍ aparecen logs en Django:**
- El problema está en el backend
- Verifica que el usuario existe en ESA clínica (norte/sur/este/centro)
- Verifica la contraseña
- Verifica que el tenant es correcto

**Si NO aparecen logs en Django:**
- La petición no está llegando
- Django no está corriendo con 0.0.0.0:8000
- Firewall bloqueando

---

### **ESCENARIO D: Response Status 200**

**¡ÉXITO!** ✅

Deberías entrar a la app y ver la pantalla principal.

---

## 🐛 SOLUCIÓN SEGÚN CADA CASO

### **Si el problema es de CONEXIÓN (Timeout):**

**Opción 1: Usar la IP de producción temporalmente**

Edita `lib/config/app_config.dart`:
```dart
static const String baseUrl = 'https://notificct.dpdns.org';
```

Luego hot restart (R).

**Opción 2: Configurar red correctamente**

1. Firewall de Windows OFF:
   ```powershell
   Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled False
   ```

2. Django con 0.0.0.0:
   ```bash
   python manage.py runserver 0.0.0.0:8000
   ```

3. Verificar IP con:
   ```bash
   ipconfig
   ```

---

### **Si el problema es de CREDENCIALES (401):**

**Opción 1: Crear usuario de prueba**

En Django admin, crea un usuario específico para testing:
```
Email: test@norte.com
Password: test123
Clínica: Norte
```

**Opción 2: Verificar tenant**

El tenant debe coincidir:
- Usuario web en "Norte" → Selecciona "Norte" en mobile
- Usuario web en "Sur" → Selecciona "Sur" en mobile

---

## 📝 CHECKLIST FINAL

Antes de reportar el problema, verifica:

- [ ] Django corriendo con `python manage.py runserver 0.0.0.0:8000`
- [ ] Desde el navegador del móvil abre: `http://192.168.1.8:8000/api/health/`
- [ ] Ambos dispositivos en la misma red WiFi (192.168.1.x)
- [ ] Los logs de depuración aparecen en la consola de Flutter
- [ ] El `Response Status` es visible en los logs
- [ ] Si es 401, los logs aparecen en Django

---

## 🚀 SIGUIENTE PASO

**Ejecuta la app y copia EXACTAMENTE lo que sale en la consola cuando intentas hacer login.**

Específicamente necesito ver:
```
=== DEBUG LOGIN ===
...

=== HTTP POST DEBUG ===
...

Response Status: ???
Response Body: ???
```

Con esa información sabré exactamente cuál es el problema.

---

**Última actualización**: Octubre 15, 2025  
**Estado**: Esperando logs de depuración
