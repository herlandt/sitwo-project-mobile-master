# Fix Consentimiento Digital - ID de Consulta Faltante

## ❌ Problema Identificado

Cuando se crea una cita exitosamente (POST `/api/consultas/`), el **backend NO devuelve el ID de la consulta creada**.

### Respuesta Actual del Backend:
```json
{
  "fecha": "2025-10-17",
  "codpaciente": 1,
  "cododontologo": 3,
  "idhorario": 3,
  "idtipoconsulta": 4,
  "idestadoconsulta": 1,
  "codrecepcionista": null
}
```

### Respuesta Esperada:
```json
{
  "id": 123,  // ← FALTA ESTE CAMPO
  "codigo": 123,  // O este (dependiendo del modelo)
  "fecha": "2025-10-17",
  "codpaciente": 1,
  "cododontologo": 3,
  "idhorario": 3,
  "idtipoconsulta": 4,
  "idestadoconsulta": 1,
  "codrecepcionista": null
}
```

## 🔧 Solución Temporal Aplicada en Mobile

He modificado el código móvil para que:

1. **No falle si el ID es null**:
```dart
final appointmentId = response['id'] ?? response['codigo'];
```

2. **Solo muestre el diálogo de consentimiento si hay ID**:
```dart
if (appointmentId != null) {
  // Mostrar diálogo de consentimiento
}
```

3. **DigitalConsentScreen acepta appointmentId nullable**:
```dart
final int? appointmentId;  // Ahora puede ser null
```

4. **Validación antes de enviar**:
```dart
if (widget.appointmentId == null) {
  throw Exception('No se pudo obtener el ID de la cita...');
}
```

## ✅ Solución Definitiva - Necesita Hacerse en Backend

### Opción 1: Modificar el Serializer de Consulta

En el backend, el serializer de Consulta debe incluir el campo `id` o `codigo` en la respuesta:

```python
# api/serializers.py o archivo correspondiente

class ConsultaSerializer(serializers.ModelSerializer):
    class Meta:
        model = Consulta
        fields = [
            'id',  # ← AGREGAR ESTE CAMPO
            # o 'codigo' si ese es el campo primario
            'fecha',
            'codpaciente',
            'cododontologo',
            'idhorario',
            'idtipoconsulta',
            'idestadoconsulta',
            'codrecepcionista',
        ]
        # O simplemente:
        # fields = '__all__'
```

### Opción 2: Modificar la Vista que Crea Consultas

Si no usas serializer, asegúrate de incluir el ID en la respuesta:

```python
# En la vista que maneja POST /api/consultas/

consulta = Consulta.objects.create(**datos)

return Response({
    'id': consulta.id,  # o consulta.codigo
    'fecha': consulta.fecha,
    # ... resto de campos
}, status=status.HTTP_201_CREATED)
```

## 🧪 Cómo Verificar la Corrección

1. **Desde el móvil**, crear una cita
2. **Revisar los logs** del backend y móvil:

**Backend (Django) debería mostrar**:
```
"POST /api/consultas/ HTTP/1.1" 201 200  # ← Más bytes en respuesta
```

**Mobile (Flutter) debería mostrar**:
```
Response Body: {"id":123,"fecha":"2025-10-17",...}
                 ^^^^^^^^ ← Ahora incluye ID
```

3. **Verificar que se muestra el diálogo** de consentimiento digital
4. **Firmar el consentimiento** sin errores

## 📁 Archivos Modificados en Mobile (Temporalmente)

- `lib/screens/enhanced_schedule_appointment_screen.dart` - Manejo de ID nullable
- `lib/screens/digital_consent_screen.dart` - Aceptar appointmentId opcional
- `lib/utils/app_routes.dart` - Sin cambios (ya maneja correctamente)

## ⚠️ Estado Actual

- ✅ Crear cita funciona
- ✅ DatePicker funciona en español
- ✅ No crashea si falta el ID
- ❌ **Consentimiento digital NO se muestra** (falta ID del backend)
- ⏳ **Pendiente**: Backend debe devolver el ID de la consulta creada

## 🎯 Próximos Pasos

1. **Modificar backend** para incluir `id` en respuesta de POST `/api/consultas/`
2. **Probar** crear cita desde móvil
3. **Verificar** que se muestre diálogo de consentimiento
4. **Firmar consentimiento** digital exitosamente
