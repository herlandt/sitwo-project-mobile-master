# 🔧 Troubleshooting - Solución de Problemas

## Logs y Advertencias Comunes

### ✅ La aplicación funciona correctamente

Si ves estos mensajes en la consola, **NO TE PREOCUPES**, son normales:

---

## 1. Errores de Gralloc (Android)

```
E/gralloc4(31886): ERROR: Format allocation info not found for format: 38
E/GraphicBufferAllocator(31886): Failed to allocate (4 x 4) layerCount 1 format 56
E/AHardwareBuffer(31886): GraphicBuffer(w=4, h=4, lc=1) failed (Unknown error -5)
```

**¿Qué significa?**
- Son errores del sistema gráfico de Android (específicamente de dispositivos Xiaomi/MIUI)
- Flutter está intentando usar ciertos formatos de buffer gráfico que el hardware no soporta
- **NO afectan la funcionalidad de la app**

**Solución:**
- Ignorar estos mensajes
- No requieren ninguna acción

---

## 2. Warning de OnBackInvokedCallback

```
W/OnBackInvokedCallback(31886): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback(31886): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
```

**¿Qué significa?**
- Android 13+ introdujo un nuevo sistema para manejar el botón "atrás"
- La app necesita habilitarlo explícitamente

**Solución:** ✅ YA SOLUCIONADO
Se agregó `android:enableOnBackInvokedCallback="true"` en el `AndroidManifest.xml`

---

## 3. Skipped Frames (Frames saltados)

```
I/Choreographer(31886): Skipped 167 frames! The application may be doing too much work on its main thread.
```

**¿Qué significa?**
- La app está haciendo trabajo pesado al iniciar (inicializar Firebase, cargar recursos, etc.)
- Es **NORMAL** al inicio de la aplicación

**Solución:**
- Si aparece solo al inicio: IGNORAR
- Si aparece constantemente durante el uso: optimizar el código

---

## 4. PerfMonitor (Monitor de rendimiento)

```
W/Looper(31886): PerfMonitor looperActivity : time=48ms latency=788ms
```

**¿Qué significa?**
- Sistema de monitoreo de rendimiento de MIUI
- Reporta tiempos de respuesta de la aplicación

**Solución:**
- Informativo, no requiere acción

---

## 5. Kotlin Version Warning

```
Warning: Flutter support for your project's Kotlin version (1.8.22) will soon be dropped.
Please upgrade your Kotlin version to a version of at least 2.1.0 soon.
```

**¿Qué significa?**
- La versión de Kotlin del proyecto está desactualizada
- Flutter dejará de soportarla en futuras versiones

**Solución:**
Editar `android/settings.gradle.kts` y actualizar la versión de Kotlin:

```kotlin
plugins {
    id("org.jetbrains.kotlin.android") version "2.1.0" apply false
}
```

---

## 6. Paquetes con Versiones Nuevas

```
Got dependencies!
16 packages have newer versions incompatible with dependency constraints.
Try `flutter pub outdated` for more information.
```

**¿Qué significa?**
- Hay versiones más nuevas de algunos paquetes disponibles
- Las versiones actuales funcionan correctamente

**Solución:**
Para ver qué paquetes tienen actualizaciones:
```bash
flutter pub outdated
```

Para actualizar (CUIDADO: puede romper código):
```bash
flutter pub upgrade
```

---

## 7. FCM Background Executor

```
I/FLTFireBGExecutor(31886): Creating background FlutterEngine instance
I/FLTFireMsgService(31886): FlutterFirebaseMessagingBackgroundService started!
```

**¿Qué significa?**
- Firebase Cloud Messaging está creando un servicio en segundo plano
- **Esto es CORRECTO y esperado**

**Solución:**
- No requiere acción, funciona correctamente

---

## Problemas Reales y Soluciones

### ❌ Problema: El teclado aparece automáticamente al iniciar

**Causa:** Los campos de texto tienen `autofocus: true` por defecto

**Solución:** ✅ YA SOLUCIONADO
Se agregó `autofocus: false` a todos los TextFormField

---

### ❌ Problema: Error de conexión con el backend

```
Error al conectar con la clínica seleccionada
```

**Causas posibles:**
1. Backend no está ejecutándose
2. URL incorrecta en `app_config.dart`
3. Problema de red/internet
4. Subdomain incorrecto

**Solución:**
1. Verificar que el backend esté corriendo
2. Revisar `lib/config/app_config.dart`:
```dart
static const String baseUrl = 'https://notificct.dpdns.org';
```
3. Verificar conexión a internet
4. Usar uno de los subdomains válidos: norte, sur, este, centro

---

### ❌ Problema: Token FCM es null

```
I/flutter (31886): FCM TOKEN: null
```

**Causas:**
1. Firebase no está configurado correctamente
2. Permisos de notificaciones no otorgados

**Solución:**
1. Verificar que `google-services.json` esté en `android/app/`
2. Verificar que Firebase esté inicializado en `main.dart`
3. Otorgar permisos de notificaciones al abrir la app

---

### ❌ Problema: Error al hacer login

**Síntomas:**
- No se puede iniciar sesión
- Error de autenticación

**Solución:**
1. Verificar que el subdomain esté seleccionado
2. Verificar credenciales (email y contraseña)
3. Revisar que el backend esté respondiendo:
```bash
curl https://notificct.dpdns.org/api/mobile-notif/health/
```

---

## Comandos Útiles

### Limpiar y Reconstruir

```bash
# Limpiar cache de Flutter
flutter clean

# Obtener dependencias nuevamente
flutter pub get

# Reconstruir la app
flutter run
```

### Ver errores en tiempo real

```bash
# Ver logs de Android
flutter logs

# O usar adb directamente
adb logcat
```

### Hot Reload vs Hot Restart

- **Hot Reload (r)**: Recarga cambios sin reiniciar la app (mantiene el estado)
- **Hot Restart (R)**: Reinicia la app completamente (pierde el estado)

---

## Estado de la Aplicación

### ✅ Funcionando Correctamente

- Firebase Cloud Messaging inicializado
- Token FCM obtenido correctamente
- Navegación entre pantallas
- Selección de clínicas
- Sistema multi-tenant activo

### 🔄 Configuración Necesaria

Antes de usar en producción:

1. **Actualizar URL del backend** (si es diferente)
   - Archivo: `lib/config/app_config.dart`
   
2. **Configurar Firebase** para tu proyecto
   - Descargar `google-services.json` de Firebase Console
   - Colocar en `android/app/`

3. **Actualizar Kotlin** (opcional pero recomendado)
   - Archivo: `android/settings.gradle.kts`
   - Cambiar a versión 2.1.0+

---

## Contacto y Soporte

Si encuentras un error que no está listado aquí:

1. Revisar los logs completos con `flutter logs`
2. Verificar la conexión con el backend
3. Consultar la documentación de Flutter: https://flutter.dev/docs

---

**Última actualización**: Octubre 2025  
**Versión de la app**: 1.0.0
