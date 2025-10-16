# 🦷 Smile Studio - Aplicación Móvil

## 📱 Descripción

Aplicación móvil desarrollada en **Flutter** para la gestión de citas dentales en un sistema multi-tenant. Permite a los pacientes agendar, confirmar, reprogramar y cancelar citas, así como consultar su historial clínico y firmar consentimientos digitales.

## ✨ Características Principales

### 🔐 Sistema Multi-Tenant
- **Selección de Clínica**: Pantalla inicial para elegir la clínica dental
- **Gestión por Subdomain**: Cada clínica tiene su propio subdomain
- **Datos Aislados**: Información completamente separada entre clínicas

### 👤 Gestión de Usuarios
- **CU01**: Registro de pacientes
- **CU02**: Inicio de sesión con validación multi-tenant
- **CU04**: Edición de perfil personal
- **CU05**: Cierre de sesión seguro
- **CU06**: Recuperación de contraseña
- **CU07**: Configuración de preferencias de notificación

### 📅 Gestión de Citas
- **CU14**: Programar cita (con integración de consentimiento digital)
- **CU15**: Confirmar o reprogramar cita
- **CU16**: Cancelar cita
- **CU17**: Recordatorios automáticos (24h y 2h antes)

### 🏥 Gestión Clínica
- **CU12**: Consultar historial clínico
- **CU13**: Firmar consentimiento digital

### 🔔 Notificaciones Push
- Integración con **Firebase Cloud Messaging (FCM)**
- Notificaciones locales con `flutter_local_notifications`
- Recordatorios automáticos de citas
- Gestión de dispositivos

## 🏗️ Arquitectura

```
lib/
├── config/
│   └── app_config.dart              # Configuración global
├── models/
│   ├── consulta.dart                # Modelo de cita
│   ├── horario.dart                 # Modelo de horario
│   ├── odontologo.dart              # Modelo de odontólogo
│   ├── paciente_mini.dart           # Modelo de paciente
│   ├── register_request.dart        # Modelo de registro
│   └── tipo_consulta.dart           # Modelo de tipo de consulta
├── screens/
│   ├── tenant_selection_screen.dart          # CU00: Selección de clínica
│   ├── login_screen.dart                     # CU02: Login
│   ├── register_screen.dart                  # CU01: Registro
│   ├── forgot_password_screen.dart           # CU06: Recuperar contraseña
│   ├── home_screen.dart                      # Dashboard principal
│   ├── profile_screen.dart                   # CU04: Editar perfil
│   ├── enhanced_schedule_appointment_screen.dart  # CU14: Agendar cita
│   ├── enhanced_my_appointments_screen.dart       # CU15/CU16: Mis citas
│   ├── medical_history_screen.dart           # CU12: Historial clínico
│   ├── digital_consent_screen.dart           # CU13: Consentimiento
│   ├── notification_settings_screen.dart     # CU07: Config. notificaciones
│   └── receptionist_dashboard_screen.dart    # Dashboard recepcionista
├── services/
│   ├── http_service.dart            # Cliente HTTP con multi-tenant
│   ├── auth/
│   │   └── auth_token_provider.dart # Proveedor de token JWT
│   └── notifications/
│       ├── fcm_initializer.dart     # Inicializador FCM
│       └── device_registry.dart     # Registro de dispositivos
├── utils/
│   └── app_routes.dart              # Rutas de navegación
└── widgets/
    ├── appointment_card.dart        # Card de cita
    └── custom_text_field.dart       # Campo de texto custom
```

## 🔧 Tecnologías

- **Framework**: Flutter 3.7.2+
- **Lenguaje**: Dart
- **Backend**: Django REST Framework
- **Notificaciones**: Firebase Cloud Messaging
- **Base de datos local**: SharedPreferences
- **HTTP**: package:http
- **Internacionalización**: intl

## 📦 Dependencias Principales

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  intl: ^0.19.0
  http: ^1.5.0
  shared_preferences: ^2.2.2
  url_launcher: ^6.3.2
  firebase_core: ^4.1.1
  firebase_messaging: ^16.0.2
  flutter_local_notifications: ^19.4.2
```

## 🚀 Instalación y Configuración

### Prerequisitos

- Flutter SDK 3.7.2 o superior
- Android Studio / Xcode (para desarrollo)
- Cuenta de Firebase

### Pasos de Instalación

1. **Clonar el repositorio**
```bash
git clone <repository-url>
cd sitwo-project-mobile-master
```

2. **Instalar dependencias**
```bash
flutter pub get
```

3. **Configurar Firebase**
   - Crear proyecto en Firebase Console
   - Agregar aplicación Android/iOS
   - Descargar `google-services.json` (Android) y `GoogleService-Info.plist` (iOS)
   - Colocar en las carpetas correspondientes

4. **Configurar el backend**

Editar `lib/config/app_config.dart`:

```dart
static const String baseUrl = 'https://tu-backend.com';
```

5. **Ejecutar la aplicación**
```bash
flutter run
```

## 🌐 Configuración Multi-Tenant

### Estructura de Tenants

El sistema soporta múltiples clínicas mediante subdomains:

- `norte` → Clínica Dental Norte
- `sur` → Clínica Dental Sur
- `este` → Clínica Dental Este
- `centro` → Clínica Dental Centro

### Headers HTTP

Todas las peticiones incluyen:

```dart
{
  'Content-Type': 'application/json',
  'X-Tenant-Subdomain': 'norte',
  'Authorization': 'Token <token>'
}
```

## 📱 Funcionalidades Detalladas

### 1. Selección de Clínica (CU00)

Al iniciar la app, el usuario selecciona la clínica:

- Lista de clínicas predefinidas
- Opción de código personalizado
- Validación de conectividad
- Almacenamiento del subdomain

### 2. Registro (CU01)

Formulario de 2 páginas:
- **Página 1**: Email, contraseña, confirmación
- **Página 2**: Datos personales (nombre, CI, fecha nacimiento, dirección)

Validaciones:
- Email único
- Contraseña mínimo 8 caracteres
- Formato de email válido
- Carnet de identidad único

### 3. Login (CU02)

- Verificación de subdomain seleccionado
- Autenticación con token JWT
- Registro automático de dispositivo FCM
- Navegación según rol de usuario

### 4. Agendar Cita (CU14)

Proceso completo:
1. Selección de tipo de consulta
2. Selección de odontólogo
3. Selección de fecha (DatePicker)
4. Selección de horario disponible
5. Observaciones opcionales
6. **Nuevo**: Opción de firmar consentimiento inmediatamente

### 5. Mis Citas (CU15 y CU16)

Dos pestañas:
- **Próximas**: Citas futuras con acciones
- **Historial**: Citas pasadas

Acciones disponibles:
- ✅ **Confirmar**: Cambiar estado a "Confirmada"
- 🔄 **Reprogramar**: Cambiar fecha y hora
- ❌ **Cancelar**: Con advertencia de penalización

Estados de cita:
- 🔵 Agendada
- 🟢 Confirmada
- 🟣 Atendida
- 🔴 Cancelada
- 🟡 Reprogramada

### 6. Historial Clínico (CU12)

Visualización de:
- Episodios clínicos
- Motivo de consulta
- Diagnóstico
- Tratamiento
- Examen bucal
- Receta médica

### 7. Consentimiento Digital (CU13)

Tipos de consentimiento:
- Limpieza dental
- Extracción dental
- Endodoncia

Proceso:
1. Lectura del consentimiento informado
2. Checkbox de aceptación
3. Firma digital (nombre completo)
4. Envío al backend

### 8. Notificaciones Push (CU17)

Sistema automático:
- **24h antes**: Primer recordatorio
- **2h antes**: Segundo recordatorio
- **Reprogramación**: Notificación de cambio
- **Cancelación**: Confirmación

## 🔒 Seguridad

### Almacenamiento de Tokens

```dart
// Uso de SharedPreferences para almacenamiento seguro
await _httpService.saveToken(token);
await _httpService.saveTenantSubdomain(subdomain);
```

### Validación de Sesión

```dart
// Verificación en cada pantalla protegida
final token = await _httpService._getToken();
if (token == null) {
  AppRoutes.navigateToTenantSelection(context);
}
```

### Limpieza de Sesión

```dart
// Logout completo
await _httpService.clearSession(); // Token + Tenant + Role + Patient
AppRoutes.navigateToTenantSelection(context);
```

## 🎨 Diseño UI/UX

### Paleta de Colores

- **Primary**: `#06B6D4` (Cyan)
- **Success**: `#10B981` (Green)
- **Warning**: `#F59E0B` (Yellow)
- **Error**: `#EF4444` (Red)
- **Info**: `#3B82F6` (Blue)

### Componentes Reutilizables

- `AppointmentCard`: Card de cita con estado
- `CustomTextField`: Campo de texto estilizado
- Gradientes de fondo en pantallas principales
- Iconos con badges de estado

## 📊 Integración con Backend

### Endpoints Principales

```
POST   /api/auth/login/
POST   /api/auth/register/
GET    /api/auth/user/
POST   /api/auth/logout/

GET    /api/odontologos/
GET    /api/horarios/
GET    /api/tipos-consulta/
GET    /api/consultas/
POST   /api/consultas/
PATCH  /api/consultas/{id}/
DELETE /api/consultas/{id}/
PATCH  /api/consultas/{id}/reprogramar/

GET    /api/historias-clinicas/
POST   /api/consentimientos/

POST   /api/mobile-notif/register-device/
GET    /api/mobile-notif/health/
```

### Formato de Respuestas

```json
{
  "count": 150,
  "next": "https://api.example.com/consultas/?page=2",
  "previous": null,
  "results": [...]
}
```

## 🧪 Testing

```bash
# Ejecutar tests
flutter test

# Ejecutar con coverage
flutter test --coverage
```

## 📱 Build y Deploy

### Android

```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# App Bundle (recomendado para Google Play)
flutter build appbundle --release
```

### iOS

```bash
# Debug
flutter build ios --debug

# Release
flutter build ios --release
```

## 🐛 Troubleshooting

### Problema: Firebase no inicializa

**Solución**: Verificar que `google-services.json` esté en `android/app/`

### Problema: Token FCM null

**Solución**: 
```dart
await FirebaseMessaging.instance.requestPermission();
final token = await FirebaseMessaging.instance.getToken();
```

### Problema: Error de multi-tenant

**Solución**: Verificar que el header `X-Tenant-Subdomain` se esté enviando

## 📝 Casos de Uso Implementados

- ✅ **CU01**: Registrar usuario
- ✅ **CU02**: Iniciar sesión
- ✅ **CU04**: Editar perfil de usuario
- ✅ **CU05**: Cerrar sesión
- ✅ **CU06**: Recuperar contraseña
- ✅ **CU07**: Configurar preferencias de notificación
- ✅ **CU12**: Consultar historial clínico
- ✅ **CU13**: Firmar consentimiento digital
- ✅ **CU14**: Programar cita
- ✅ **CU15**: Confirmar o reprogramar cita
- ✅ **CU16**: Cancelar cita
- ✅ **CU17**: Enviar recordatorio automático

## 🤝 Contribución

1. Fork el proyecto
2. Crear rama feature (`git checkout -b feature/AmazingFeature`)
3. Commit cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abrir Pull Request

## 📄 Licencia

Este proyecto es privado y confidencial.

## 👥 Equipo de Desarrollo

- **Desarrollador Mobile**: [Tu Nombre]
- **Backend**: [Nombre del equipo backend]
- **Diseño UI/UX**: [Nombre del diseñador]

## 📞 Contacto

- **Email**: support@smilestudio.com
- **Website**: https://smilestudio.com

---

**Versión**: 1.0.0  
**Última actualización**: Octubre 2025  
**Estado**: ✅ Producción
