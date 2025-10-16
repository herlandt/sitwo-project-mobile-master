import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/http_service.dart';
import '../utils/app_routes.dart';

class EnhancedMyAppointmentsScreen extends StatefulWidget {
  const EnhancedMyAppointmentsScreen({super.key});

  @override
  State<EnhancedMyAppointmentsScreen> createState() =>
      _EnhancedMyAppointmentsScreenState();
}

class _EnhancedMyAppointmentsScreenState
    extends State<EnhancedMyAppointmentsScreen>
    with SingleTickerProviderStateMixin {
  final _httpService = HttpService();

  List<Map<String, dynamic>> _upcomingAppointments = [];
  List<Map<String, dynamic>> _pastAppointments = [];
  bool _isLoading = true;
  String? _errorMessage;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAppointments();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAppointments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final patientId = await _httpService.getPatientId();
      if (patientId == null) {
        throw Exception('No se encontró información del paciente');
      }

      final response = await _httpService.get(
        '/api/consultas/?codpaciente=$patientId',
      );
      final appointments = List<Map<String, dynamic>>.from(
        response['results'] ?? [],
      );

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      final upcoming = <Map<String, dynamic>>[];
      final past = <Map<String, dynamic>>[];

      for (var appointment in appointments) {
        final appointmentDate = DateTime.parse(appointment['fecha']);
        final appointmentDay = DateTime(
          appointmentDate.year,
          appointmentDate.month,
          appointmentDate.day,
        );

        if (appointmentDay.isBefore(today)) {
          past.add(appointment);
        } else {
          upcoming.add(appointment);
        }
      }

      // Ordenar: próximas de más cercana a más lejana, pasadas de más reciente a más antigua
      upcoming.sort(
        (a, b) =>
            DateTime.parse(a['fecha']).compareTo(DateTime.parse(b['fecha'])),
      );
      past.sort(
        (a, b) =>
            DateTime.parse(b['fecha']).compareTo(DateTime.parse(a['fecha'])),
      );

      setState(() {
        _upcomingAppointments = upcoming;
        _pastAppointments = past;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final format = DateFormat('EEEE, d MMMM yyyy', 'es_ES');
      return format.format(date);
    } catch (e) {
      return dateStr;
    }
  }

  String _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'agendada':
        return '0xFF3B82F6'; // Blue
      case 'confirmada':
        return '0xFF10B981'; // Green
      case 'atendida':
        return '0xFF8B5CF6'; // Purple
      case 'cancelada':
        return '0xFFEF4444'; // Red
      case 'reprogramada':
        return '0xFFF59E0B'; // Yellow
      default:
        return '0xFF6B7280'; // Gray
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'agendada':
        return Icons.schedule;
      case 'confirmada':
        return Icons.check_circle;
      case 'atendida':
        return Icons.medical_services;
      case 'cancelada':
        return Icons.cancel;
      case 'reprogramada':
        return Icons.update;
      default:
        return Icons.info;
    }
  }

  Future<void> _confirmAppointment(int appointmentId) async {
    try {
      await _httpService.patch('/api/consultas/$appointmentId/', {
        'idestadoconsulta': 2, // 2 = Confirmada
      });

      _showMessage('Cita confirmada exitosamente', true);
      _loadAppointments();
    } catch (e) {
      _showMessage(
        'Error al confirmar la cita: ${e.toString().replaceFirst('Exception: ', '')}',
        false,
      );
    }
  }

  Future<void> _cancelAppointment(int appointmentId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Cancelar Cita'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 48,
                  color: Color(0xFFF59E0B),
                ),
                const SizedBox(height: 16),
                const Text(
                  '¿Estás seguro que deseas cancelar esta cita?',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Recuerda que cancelar con menos de 24 horas de anticipación puede generar penalizaciones.',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('No'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444),
                ),
                child: const Text('Sí, Cancelar'),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      try {
        await _httpService.patch('/api/consultas/$appointmentId/', {
          'idestadoconsulta': 4, // 4 = Cancelada
        });

        _showMessage('Cita cancelada exitosamente', true);
        _loadAppointments();
      } catch (e) {
        _showMessage(
          'Error al cancelar la cita: ${e.toString().replaceFirst('Exception: ', '')}',
          false,
        );
      }
    }
  }

  Future<void> _rescheduleAppointment(Map<String, dynamic> appointment) async {
    // Mostrar diálogo para seleccionar nueva fecha y hora
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder:
          (context) => RescheduleDialog(
            currentDate: DateTime.parse(appointment['fecha']),
            currentTime: appointment['idhorario']['hora'],
          ),
    );

    if (result != null) {
      try {
        await _httpService.patch(
          '/api/consultas/${appointment['id']}/reprogramar/',
          {'nueva_fecha': result['date'], 'nueva_hora': result['time']},
        );

        _showMessage('Cita reprogramada exitosamente', true);
        _loadAppointments();
      } catch (e) {
        _showMessage(
          'Error al reprogramar la cita: ${e.toString().replaceFirst('Exception: ', '')}',
          false,
        );
      }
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

  Widget _buildAppointmentCard(
    Map<String, dynamic> appointment,
    bool isUpcoming,
  ) {
    final status = appointment['idestadoconsulta']['estado'] ?? 'Agendada';
    final isAgendada = status.toLowerCase() == 'agendada';
    final isConfirmada = status.toLowerCase() == 'confirmada';
    final isCancelled = status.toLowerCase() == 'cancelada';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Color(int.parse(_getStatusColor(status))).withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            // Header con estado
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Color(
                  int.parse(_getStatusColor(status)),
                ).withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  topRight: Radius.circular(14),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _getStatusIcon(status),
                    color: Color(int.parse(_getStatusColor(status))),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    status,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(int.parse(_getStatusColor(status))),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '#${appointment['id']}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Fecha y hora
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF06B6D4).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.calendar_today,
                          color: Color(0xFF0891B2),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _formatDate(appointment['fecha']),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1F2937),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  size: 16,
                                  color: Color(0xFF6B7280),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  appointment['idhorario']['hora'] ??
                                      'Sin hora',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Odontólogo
                  _buildInfoRow(
                    Icons.person,
                    'Odontólogo',
                    '${appointment['cododontologo']['codusuario']['nombre']} ${appointment['cododontologo']['codusuario']['apellido']}',
                  ),

                  const SizedBox(height: 12),

                  // Tipo de consulta
                  _buildInfoRow(
                    Icons.medical_services,
                    'Tipo de Consulta',
                    appointment['idtipoconsulta']['nombreconsulta'] ??
                        'General',
                  ),

                  // Observaciones si existen
                  if (appointment['observaciones'] != null &&
                      appointment['observaciones'].toString().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      Icons.notes,
                      'Observaciones',
                      appointment['observaciones'],
                    ),
                  ],

                  // Botones de acción solo para citas próximas
                  if (isUpcoming && !isCancelled) ...[
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        // Botón confirmar (solo si está agendada)
                        if (isAgendada)
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed:
                                  () => _confirmAppointment(appointment['id']),
                              icon: const Icon(
                                Icons.check_circle_outline,
                                size: 18,
                              ),
                              label: const Text('Confirmar'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF10B981),
                                side: const BorderSide(
                                  color: Color(0xFF10B981),
                                ),
                              ),
                            ),
                          ),

                        if (isAgendada || isConfirmada) ...[
                          if (isAgendada) const SizedBox(width: 8),

                          // Botón reprogramar
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed:
                                  () => _rescheduleAppointment(appointment),
                              icon: const Icon(Icons.update, size: 18),
                              label: const Text('Reprogramar'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF3B82F6),
                                side: const BorderSide(
                                  color: Color(0xFF3B82F6),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 8),

                          // Botón cancelar
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed:
                                  () => _cancelAppointment(appointment['id']),
                              icon: const Icon(Icons.cancel_outlined, size: 18),
                              label: const Text('Cancelar'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFEF4444),
                                side: const BorderSide(
                                  color: Color(0xFFEF4444),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: const Color(0xFF6B7280)),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6B7280),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF1F2937),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: const Color(0xFF9CA3AF)),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Mis Citas'),
        backgroundColor: const Color(0xFF06B6D4),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              await Navigator.pushNamed(context, AppRoutes.scheduleAppointment);
              _loadAppointments();
            },
            tooltip: 'Nueva Cita',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [Tab(text: 'Próximas'), Tab(text: 'Historial')],
        ),
      ),
      body:
          _isLoading
              ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF06B6D4)),
              )
              : _errorMessage != null
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Color(0xFFEF4444),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _loadAppointments,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF06B6D4),
                      ),
                    ),
                  ],
                ),
              )
              : TabBarView(
                controller: _tabController,
                children: [
                  // Tab 1: Próximas citas
                  RefreshIndicator(
                    onRefresh: _loadAppointments,
                    color: const Color(0xFF06B6D4),
                    child:
                        _upcomingAppointments.isEmpty
                            ? _buildEmptyState(
                              'No tienes citas próximas',
                              Icons.calendar_today_outlined,
                            )
                            : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _upcomingAppointments.length,
                              itemBuilder: (context, index) {
                                return _buildAppointmentCard(
                                  _upcomingAppointments[index],
                                  true,
                                );
                              },
                            ),
                  ),

                  // Tab 2: Historial
                  RefreshIndicator(
                    onRefresh: _loadAppointments,
                    color: const Color(0xFF06B6D4),
                    child:
                        _pastAppointments.isEmpty
                            ? _buildEmptyState(
                              'No tienes citas en el historial',
                              Icons.history,
                            )
                            : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _pastAppointments.length,
                              itemBuilder: (context, index) {
                                return _buildAppointmentCard(
                                  _pastAppointments[index],
                                  false,
                                );
                              },
                            ),
                  ),
                ],
              ),
    );
  }
}

// Diálogo para reprogramar cita
class RescheduleDialog extends StatefulWidget {
  final DateTime currentDate;
  final String currentTime;

  const RescheduleDialog({
    super.key,
    required this.currentDate,
    required this.currentTime,
  });

  @override
  State<RescheduleDialog> createState() => _RescheduleDialogState();
}

class _RescheduleDialogState extends State<RescheduleDialog> {
  final _httpService = HttpService();
  DateTime? _selectedDate;
  String? _selectedTime;
  List<Map<String, dynamic>> _availableTimes = [];
  bool _isLoadingTimes = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.currentDate;
    _selectedTime = widget.currentTime;
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('es', 'ES'),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
      _loadAvailableTimes();
    }
  }

  Future<void> _loadAvailableTimes() async {
    setState(() => _isLoadingTimes = true);

    try {
      final response = await _httpService.get('/api/horarios/');
      setState(() {
        _availableTimes = List<Map<String, dynamic>>.from(
          response['results'] ?? [],
        );
        _isLoadingTimes = false;
      });
    } catch (e) {
      setState(() => _isLoadingTimes = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reprogramar Cita'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.calendar_today, color: Color(0xFF06B6D4)),
            title: Text(
              _selectedDate != null
                  ? DateFormat('dd/MM/yyyy').format(_selectedDate!)
                  : 'Seleccionar fecha',
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: _selectDate,
          ),

          if (_availableTimes.isNotEmpty) ...[
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedTime,
              decoration: const InputDecoration(
                labelText: 'Hora',
                border: OutlineInputBorder(),
              ),
              items:
                  _availableTimes.map((time) {
                    return DropdownMenuItem<String>(
                      value: time['hora'],
                      child: Text(time['hora']),
                    );
                  }).toList(),
              onChanged: (value) {
                setState(() => _selectedTime = value);
              },
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed:
              (_selectedDate != null && _selectedTime != null)
                  ? () {
                    Navigator.of(context).pop({
                      'date':
                          '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}',
                      'time': _selectedTime,
                    });
                  }
                  : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF06B6D4),
          ),
          child: const Text('Confirmar'),
        ),
      ],
    );
  }
}
