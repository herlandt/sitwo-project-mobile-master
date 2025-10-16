import 'package:flutter/material.dart';
import '../services/http_service.dart';
import '../utils/app_routes.dart';

class EnhancedScheduleAppointmentScreen extends StatefulWidget {
  const EnhancedScheduleAppointmentScreen({super.key});

  @override
  State<EnhancedScheduleAppointmentScreen> createState() =>
      _EnhancedScheduleAppointmentScreenState();
}

class _EnhancedScheduleAppointmentScreenState
    extends State<EnhancedScheduleAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _httpService = HttpService();
  final _observationsController = TextEditingController();

  bool _isLoading = false;
  bool _isDataLoading = true;

  List<Map<String, dynamic>> _odontologos = [];
  List<Map<String, dynamic>> _horarios = [];
  List<Map<String, dynamic>> _tiposConsulta = [];

  Map<String, dynamic>? _selectedOdontologo;
  Map<String, dynamic>? _selectedHorario;
  Map<String, dynamic>? _selectedTipoConsulta;
  DateTime? _selectedDate;

  final _dateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _observationsController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isDataLoading = true);

    try {
      final futures = await Future.wait([
        _httpService.get('/api/odontologos/'),
        _httpService.get('/api/horarios/'),
        _httpService.get('/api/tipos-consulta/'),
      ]);

      setState(() {
        _odontologos = List<Map<String, dynamic>>.from(
          futures[0]['results'] ?? [],
        );
        _horarios = List<Map<String, dynamic>>.from(
          futures[1]['results'] ?? [],
        );
        _tiposConsulta = List<Map<String, dynamic>>.from(
          futures[2]['results'] ?? [],
        );
        _isDataLoading = false;
      });
    } catch (e) {
      setState(() => _isDataLoading = false);
      _showMessage(
        'Error al cargar datos: ${e.toString().replaceFirst('Exception: ', '')}',
        false,
      );
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('es', 'ES'),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = '${picked.day}/${picked.month}/${picked.year}';
      });
    }
  }

  Future<void> _scheduleAppointment() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDate == null ||
        _selectedOdontologo == null ||
        _selectedHorario == null ||
        _selectedTipoConsulta == null) {
      _showMessage('Todos los campos son requeridos', false);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final patientId = await _httpService.getPatientId();
      if (patientId == null) {
        throw Exception('No se encontró información del paciente');
      }

      final appointmentData = {
        'codpaciente': patientId,
        'cododontologo': _selectedOdontologo!['codigo'],
        'fecha':
            '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}',
        'idhorario': _selectedHorario!['id'],
        'idtipoconsulta': _selectedTipoConsulta!['id'],
        'observaciones': _observationsController.text.trim(),
        'idestadoconsulta': 1, // 1 = Pendiente
      };

      final response = await _httpService.post('/api/consultas/', appointmentData);

      // El ID puede venir en diferentes campos según el backend
      final appointmentId = response['id'] ?? response['codigo'];
      final treatmentType =
          _selectedTipoConsulta!['nombreconsulta'] ?? 'General';

      if (mounted) {
        _showMessage('Cita agendada correctamente', true);

        // Solo mostrar diálogo de consentimiento si tenemos el ID de la cita
        if (appointmentId != null) {
          // Mostrar diálogo para firmar consentimiento
          final shouldSignConsent = await _showConsentDialog(treatmentType);

          if (shouldSignConsent) {
            // Navegar a pantalla de consentimiento
            final consentSigned = await Navigator.pushNamed(
              context,
              AppRoutes.digitalConsent,
              arguments: {
                'appointmentId': appointmentId,
                'treatmentType': treatmentType,
                'patientId': patientId, // ✅ Agregado
              },
            );

            if (consentSigned == true) {
              _showMessage('Consentimiento firmado exitosamente', true);
            }
          }
        }

        Navigator.of(context).pop();
      }
    } catch (e) {
      _showMessage(
        'Error al agendar cita: ${e.toString().replaceFirst('Exception: ', '')}',
        false,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<bool> _showConsentDialog(String treatmentType) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder:
              (context) => AlertDialog(
                title: const Text('Consentimiento Informado'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.description,
                      size: 48,
                      color: Color(0xFF06B6D4),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '¿Deseas firmar el consentimiento informado para el tratamiento de $treatmentType?',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Es recomendable firmarlo antes de tu cita.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Después'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF06B6D4),
                    ),
                    child: const Text('Firmar Ahora'),
                  ),
                ],
              ),
        ) ??
        false;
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

  Widget _buildDropdownField<T>({
    required String label,
    required T? value,
    required List<T> items,
    required String Function(T) getDisplayText,
    required void Function(T?) onChanged,
    required IconData prefixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: DropdownButtonFormField<T>(
            value: value,
            items:
                items.map((item) {
                  return DropdownMenuItem<T>(
                    value: item,
                    child: Text(getDisplayText(item)),
                  );
                }).toList(),
            onChanged: onChanged,
            decoration: InputDecoration(
              prefixIcon: Icon(prefixIcon, color: const Color(0xFF0891B2)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            validator:
                (value) => value == null ? 'Este campo es requerido' : null,
          ),
        ),
      ],
    );
  }

  Widget _buildDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fecha de la cita',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _dateController,
          readOnly: true,
          onTap: _selectDate,
          decoration: InputDecoration(
            hintText: 'Seleccionar fecha',
            prefixIcon: const Icon(
              Icons.calendar_today,
              color: Color(0xFF0891B2),
            ),
            filled: true,
            fillColor: Colors.white.withOpacity(0.8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
          ),
          validator:
              (value) =>
                  value == null || value.isEmpty
                      ? 'Selecciona una fecha'
                      : null,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Agendar Cita'),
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
        child:
            _isDataLoading
                ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: Color(0xFF06B6D4)),
                      SizedBox(height: 16),
                      Text(
                        'Cargando datos...',
                        style: TextStyle(color: Color(0xFF6B7280)),
                      ),
                    ],
                  ),
                )
                : SafeArea(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        // Header
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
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
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF22D3EE),
                                      Color(0xFF06B6D4),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.calendar_today,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 16),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Nueva Cita',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1F2937),
                                      ),
                                    ),
                                    Text(
                                      'Completa los datos para agendar',
                                      style: TextStyle(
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

                        const SizedBox(height: 24),

                        // Formulario
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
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
                              // Tipo de consulta
                              _buildDropdownField<Map<String, dynamic>>(
                                label: 'Tipo de Consulta',
                                value: _selectedTipoConsulta,
                                items: _tiposConsulta,
                                getDisplayText:
                                    (item) =>
                                        item['nombreconsulta'] ?? 'Sin nombre',
                                onChanged:
                                    (value) => setState(
                                      () => _selectedTipoConsulta = value,
                                    ),
                                prefixIcon: Icons.medical_services,
                              ),

                              const SizedBox(height: 20),

                              // Odontólogo
                              _buildDropdownField<Map<String, dynamic>>(
                                label: 'Odontólogo',
                                value: _selectedOdontologo,
                                items: _odontologos,
                                getDisplayText: (item) {
                                  final usuario =
                                      item['codusuario']
                                          as Map<String, dynamic>?;
                                  return '${usuario?['nombre'] ?? ''} ${usuario?['apellido'] ?? ''}'
                                      .trim();
                                },
                                onChanged:
                                    (value) => setState(
                                      () => _selectedOdontologo = value,
                                    ),
                                prefixIcon: Icons.person,
                              ),

                              const SizedBox(height: 20),

                              // Fecha
                              _buildDateField(),

                              const SizedBox(height: 20),

                              // Horario
                              _buildDropdownField<Map<String, dynamic>>(
                                label: 'Horario',
                                value: _selectedHorario,
                                items: _horarios,
                                getDisplayText:
                                    (item) => item['hora'] ?? 'Sin hora',
                                onChanged:
                                    (value) => setState(
                                      () => _selectedHorario = value,
                                    ),
                                prefixIcon: Icons.access_time,
                              ),

                              const SizedBox(height: 20),

                              // Observaciones
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Observaciones (opcional)',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF374151),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _observationsController,
                                    maxLines: 3,
                                    decoration: InputDecoration(
                                      hintText:
                                          'Describe síntomas o motivo de la consulta...',
                                      prefixIcon: const Icon(
                                        Icons.notes,
                                        color: Color(0xFF0891B2),
                                      ),
                                      filled: true,
                                      fillColor: Colors.white.withOpacity(0.8),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide.none,
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: Colors.grey[300]!,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Botón de agendar
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _scheduleAppointment,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF06B6D4),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 2,
                            ),
                            child:
                                _isLoading
                                    ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    )
                                    : const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.calendar_month),
                                        SizedBox(width: 8),
                                        Text(
                                          'Agendar Cita',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Información adicional
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF06B6D4).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF06B6D4).withOpacity(0.3),
                            ),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Color(0xFF0891B2),
                                size: 20,
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Recibirás notificaciones recordatorio 24h y 2h antes de tu cita.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF0891B2),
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
      ),
    );
  }
}
