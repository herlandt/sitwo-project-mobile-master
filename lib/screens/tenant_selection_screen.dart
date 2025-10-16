import 'package:flutter/material.dart';
import 'dart:ui';
import '../config/app_config.dart';
import '../services/http_service.dart';
import '../utils/app_routes.dart';

class TenantSelectionScreen extends StatefulWidget {
  const TenantSelectionScreen({super.key});

  @override
  State<TenantSelectionScreen> createState() => _TenantSelectionScreenState();
}

class _TenantSelectionScreenState extends State<TenantSelectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tenantController = TextEditingController();
  final _httpService = HttpService();

  bool _isLoading = false;

  // Lista de clínicas predefinidas
  final List<Map<String, String>> _predefinedClinics = [
    {
      'name': 'Clínica Dental Norte',
      'subdomain': 'norte',
      'description': 'Zona Norte de la ciudad',
    },
    {
      'name': 'Clínica Dental Sur',
      'subdomain': 'sur',
      'description': 'Zona Sur de la ciudad',
    },
    {
      'name': 'Clínica Dental Este',
      'subdomain': 'este',
      'description': 'Zona Este de la ciudad',
    },
    {
      'name': 'Clínica Dental Centro',
      'subdomain': 'centro',
      'description': 'Zona Centro de la ciudad',
    },
  ];

  @override
  void initState() {
    super.initState();
    _checkSavedTenant();
  }

  @override
  void dispose() {
    _tenantController.dispose();
    super.dispose();
  }

  Future<void> _checkSavedTenant() async {
    final savedTenant = await _httpService.getTenantSubdomain();
    if (savedTenant != null && savedTenant.isNotEmpty) {
      // Si ya tiene un tenant guardado, ir directamente al login
      _navigateToLogin();
    }
  }

  Future<void> _selectTenant(String subdomain) async {
    setState(() => _isLoading = true);

    try {
      // Guardar el tenant seleccionado
      await _httpService.saveTenantSubdomain(subdomain);

      // Verificar que el backend responde correctamente con este tenant
      await _verifyTenantConnection(subdomain);

      _navigateToLogin();
    } catch (e) {
      _showError(
        'Error al conectar con la clínica seleccionada. Inténtalo de nuevo.',
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _selectCustomTenant() async {
    if (!_formKey.currentState!.validate()) return;

    final subdomain = _tenantController.text.trim().toLowerCase();
    await _selectTenant(subdomain);
  }

  Future<void> _verifyTenantConnection(String subdomain) async {
    try {
      // Hacer una petición simple para verificar conectividad
      await _httpService.get(AppConfig.healthEndpoint);
    } catch (e) {
      throw Exception('No se pudo conectar con la clínica');
    }
  }

  void _navigateToLogin() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.login);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildClinicCard(Map<String, String> clinic) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isLoading ? null : () => _selectTenant(clinic['subdomain']!),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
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
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF22D3EE), Color(0xFF06B6D4)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.local_hospital,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        clinic['name']!,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        clinic['description']!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Código: ${clinic['subdomain']}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF0891B2),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Color(0xFF0891B2),
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE0F7FA), // cyan-50
              Color(0xFFE1F5FE), // light-blue-50
              Color(0xFFF0F9FF), // blue-50
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24.0),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                  child: Container(
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(24.0),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Header
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF22D3EE), Color(0xFF06B6D4)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF06B6D4).withOpacity(0.4),
                                blurRadius: 15,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.business,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Selecciona tu Clínica',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Elige la clínica dental a la que perteneces',
                          style: TextStyle(
                            color: Color(0xFF4B5563),
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),

                        // Lista de clínicas predefinidas
                        ...(_predefinedClinics.map(
                          (clinic) => _buildClinicCard(clinic),
                        )),

                        const SizedBox(height: 24),

                        // Divider
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 1,
                                color: Colors.grey[300],
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'O',
                                style: TextStyle(
                                  color: Color(0xFF6B7280),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                height: 1,
                                color: Colors.grey[300],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Opción de código personalizado
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                            ),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'Código personalizado',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Ingresa el código proporcionado por tu clínica',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF6B7280),
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),

                              Form(
                                key: _formKey,
                                child: TextFormField(
                                  controller: _tenantController,
                                  autofocus: false,
                                  keyboardType: TextInputType.text,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Color(0xFF1F2937),
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Ej: miclinica',
                                    prefixIcon: const Padding(
                                      padding: EdgeInsets.only(
                                        left: 16,
                                        right: 12,
                                      ),
                                      child: Icon(
                                        Icons.code,
                                        color: Color(0xFF0891B2),
                                        size: 22,
                                      ),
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
                                        width: 1,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFF0891B2),
                                        width: 2,
                                      ),
                                    ),
                                    errorBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFEF4444),
                                        width: 1,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'El código de clínica es requerido';
                                    }
                                    if (!RegExp(
                                      r'^[a-z0-9-]+$',
                                    ).hasMatch(value.trim())) {
                                      return 'Solo letras minúsculas, números y guiones';
                                    }
                                    return null;
                                  },
                                ),
                              ),

                              const SizedBox(height: 16),

                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  onPressed:
                                      _isLoading ? null : _selectCustomTenant,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF06B6D4),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 0,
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
                                          : const Text(
                                            'Continuar',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // ======= BOTÓN DE TEST DE CONEXIÓN =======
                        const SizedBox(height: 16),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.of(context).pushNamed('/test-connection');
                          },
                          icon: const Icon(Icons.network_check, size: 18),
                          label: const Text('Probar Conexión al Servidor'),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF0891B2),
                          ),
                        ),
                        // ==========================================
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
