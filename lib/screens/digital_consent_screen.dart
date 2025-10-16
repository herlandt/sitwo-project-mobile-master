import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:signature/signature.dart';
import '../services/http_service.dart';

class DigitalConsentScreen extends StatefulWidget {
  final int? appointmentId;
  final String treatmentType;
  final int patientId; // ✅ Cambiado a requerido

  const DigitalConsentScreen({
    super.key,
    this.appointmentId,
    required this.treatmentType,
    required this.patientId, // ✅ Agregado como requerido
  });

  @override
  State<DigitalConsentScreen> createState() => _DigitalConsentScreenState();
}

class _DigitalConsentScreenState extends State<DigitalConsentScreen> {
  final _httpService = HttpService();
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  bool _hasReadConsent = false;
  bool _acceptsConsent = false;
  bool _isLoading = false;

  // Texto del consentimiento por tipo de tratamiento
  Map<String, String> _consentTexts = {
    'limpieza': '''
CONSENTIMIENTO INFORMADO PARA LIMPIEZA DENTAL

Yo, como paciente, he sido informado(a) sobre el procedimiento de limpieza dental (profilaxis) que se realizará, incluyendo:

1. PROCEDIMIENTO: La limpieza dental incluye la remoción de placa bacteriana, sarro y manchas superficiales de los dientes.

2. BENEFICIOS: Mejora la salud gingival, previene enfermedades periodontales y mantiene la higiene oral.

3. RIESGOS Y COMPLICACIONES: 
   - Sensibilidad dental temporal
   - Sangrado leve de encías
   - Molestias menores durante el procedimiento

4. ALTERNATIVAS: No realizar el tratamiento puede resultar en acumulación de placa y desarrollo de enfermedades gingivales.

5. CUIDADOS POST-TRATAMIENTO: Se recomienda evitar alimentos muy calientes o fríos las primeras 24 horas.

He tenido la oportunidad de hacer preguntas y todas han sido respondidas satisfactoriamente.
    ''',
    'extraccion': '''
CONSENTIMIENTO INFORMADO PARA EXTRACCIÓN DENTAL

Yo, como paciente, he sido informado(a) sobre el procedimiento de extracción dental que se realizará, incluyendo:

1. PROCEDIMIENTO: Extracción de pieza dental mediante técnicas quirúrgicas apropiadas bajo anestesia local.

2. BENEFICIOS: Eliminación de dolor, infección o problemas relacionados con la pieza dental afectada.

3. RIESGOS Y COMPLICACIONES:
   - Sangrado prolongado
   - Infección en el sitio de extracción
   - Dolor e inflamación
   - Daño a estructuras adyacentes
   - Alveolitis seca
   - Fractura de raíz o mandíbula (raro)

4. ALTERNATIVAS: Tratamientos conservadores como endodoncia, según el caso.

5. CUIDADOS POST-OPERATORIOS:
   - No enjuagar vigorosamente las primeras 24 horas
   - Aplicar hielo para reducir inflamación
   - Tomar medicamentos según prescripción
   - Evitar fumar y succionar

He tenido la oportunidad de hacer preguntas y todas han sido respondidas satisfactoriamente.
    ''',
    'endodoncia': '''
CONSENTIMIENTO INFORMADO PARA TRATAMIENTO DE ENDODONCIA

Yo, como paciente, he sido informado(a) sobre el tratamiento de endodoncia (tratamiento de conducto) que se realizará, incluyendo:

1. PROCEDIMIENTO: Remoción del tejido pulpar infectado o dañado, limpieza y sellado de los conductos radiculares.

2. BENEFICIOS: Conservación del diente natural, eliminación del dolor y la infección.

3. RIESGOS Y COMPLICACIONES:
   - Fractura de instrumentos dentro del conducto
   - Perforación de la raíz
   - Dolor post-operatorio
   - Necesidad de retratamiento
   - Fractura del diente durante o después del tratamiento
   - Falla del tratamiento

4. ALTERNATIVAS: Extracción del diente y reemplazo con implante, puente o prótesis.

5. SEGUIMIENTO: Se requiere una corona o restauración posterior para proteger el diente tratado.

He tenido la oportunidad de hacer preguntas y todas han sido respondidas satisfactoriamente.
    ''',
  };

  @override
  void dispose() {
    _signatureController.dispose();
    super.dispose();
  }

  String _getConsentText() {
    return _consentTexts[widget.treatmentType.toLowerCase()] ??
        _consentTexts['limpieza']!;
  }

  Future<void> _submitConsent() async {
    if (!_acceptsConsent || _signatureController.isEmpty) {
      _showMessage(
        'Debes aceptar el consentimiento y firmar para continuar',
        false,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Validar que tengamos el ID de la cita
      if (widget.appointmentId == null) {
        throw Exception(
          'No se pudo obtener el ID de la cita. Por favor, intenta nuevamente.',
        );
      }

      // Convertir firma a base64
      final Uint8List? signatureBytes = await _signatureController.toPngBytes();
      if (signatureBytes == null) {
        throw Exception('Error al procesar la firma');
      }
      final String signatureBase64 = base64Encode(signatureBytes);

      // Enviar con los campos que espera el backend
      await _httpService.post('/api/consentimientos/', {
        'paciente': widget.patientId, // ✅ Usar el ID que viene como parámetro
        'titulo': 'Consentimiento para ${widget.treatmentType}',
        'texto_contenido': _getConsentText(),
        'firma_base64': signatureBase64,
      });

      if (mounted) {
        _showMessage('Consentimiento firmado exitosamente', true);
        Navigator.of(context).pop(true); // Retornar true para indicar éxito
      }
    } catch (e) {
      _showMessage(
        'Error al firmar el consentimiento: ${e.toString().replaceFirst('Exception: ', '')}',
        false,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showMessage(String message, bool isSuccess) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle : Icons.error,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor:
            isSuccess ? const Color(0xFF10B981) : const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consentimiento Informado'),
        backgroundColor: const Color(0xFF06B6D4),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF06B6D4), Color(0xFFF8FAFC)],
            stops: [0.0, 0.3],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header con información del tratamiento
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFF06B6D4).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.description,
                        color: Color(0xFF0891B2),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Consentimiento Informado',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          Text(
                            'Tratamiento: ${widget.treatmentType}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Contenido del consentimiento
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Checkbox para confirmar lectura
                      CheckboxListTile(
                        title: const Text(
                          'He leído completamente el consentimiento informado',
                          style: TextStyle(fontSize: 14),
                        ),
                        value: _hasReadConsent,
                        onChanged: (value) {
                          setState(() => _hasReadConsent = value ?? false);
                        },
                        activeColor: const Color(0xFF06B6D4),
                        controlAffinity: ListTileControlAffinity.leading,
                      ),

                      // Texto del consentimiento
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: SingleChildScrollView(
                            child: Text(
                              _getConsentText(),
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.5,
                                color: Color(0xFF374151),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Checkbox de aceptación
                      CheckboxListTile(
                        title: const Text(
                          'Acepto el tratamiento y he comprendido completamente la información proporcionada',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        value: _acceptsConsent,
                        onChanged:
                            _hasReadConsent
                                ? (value) {
                                  setState(
                                    () => _acceptsConsent = value ?? false,
                                  );
                                }
                                : null,
                        activeColor: const Color(0xFF06B6D4),
                        controlAffinity: ListTileControlAffinity.leading,
                      ),

                      const SizedBox(height: 16),

                      // Firma dibujada
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Firma Digital',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF374151),
                                ),
                              ),
                              if (_acceptsConsent)
                                TextButton.icon(
                                  onPressed: () {
                                    _signatureController.clear();
                                  },
                                  icon: const Icon(Icons.clear, size: 18),
                                  label: const Text('Limpiar'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: const Color(0xFF06B6D4),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            height: 150,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color:
                                    _acceptsConsent
                                        ? const Color(0xFF06B6D4)
                                        : Colors.grey[300]!,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              color:
                                  _acceptsConsent
                                      ? Colors.white
                                      : Colors.grey[100],
                            ),
                            child:
                                _acceptsConsent
                                    ? ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Signature(
                                        controller: _signatureController,
                                        backgroundColor: Colors.white,
                                      ),
                                    )
                                    : Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.draw,
                                            size: 48,
                                            color: Colors.grey[400],
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            'Acepta el consentimiento para firmar',
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                          ),
                          if (_acceptsConsent)
                            const Padding(
                              padding: EdgeInsets.only(top: 8.0),
                              child: Text(
                                'Dibuja tu firma con el dedo o stylus',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF6B7280),
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Botones de acción
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed:
                            _isLoading
                                ? null
                                : () => Navigator.of(context).pop(false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF6B7280),
                          side: const BorderSide(color: Color(0xFF6B7280)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          minimumSize: const Size(0, 48),
                        ),
                        child: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed:
                            (_acceptsConsent &&
                                    _signatureController.isNotEmpty &&
                                    !_isLoading)
                                ? _submitConsent
                                : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF06B6D4),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          minimumSize: const Size(0, 48),
                        ),
                        child:
                            _isLoading
                                ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                                : const Text(
                                  'Firmar Consentimiento',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
