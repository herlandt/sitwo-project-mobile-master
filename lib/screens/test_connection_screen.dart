import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../services/http_service.dart';

class TestConnectionScreen extends StatefulWidget {
  const TestConnectionScreen({super.key});

  @override
  State<TestConnectionScreen> createState() => _TestConnectionScreenState();
}

class _TestConnectionScreenState extends State<TestConnectionScreen> {
  final _httpService = HttpService();
  String _result = 'Presiona el botón para probar la conexión...';
  bool _isLoading = false;

  Future<void> _testConnection() async {
    setState(() {
      _isLoading = true;
      _result = 'Probando conexión...';
    });

    try {
      print('🔍 Probando conexión a: ${AppConfig.baseUrl}');
      
      // Test 1: Health endpoint
      final response = await _httpService.get('/api/health/');
      
      setState(() {
        _result = '''
✅ CONEXIÓN EXITOSA

URL: ${AppConfig.baseUrl}
Respuesta: $response

El backend está accesible desde el móvil.
        ''';
      });
      
      print('✅ Conexión exitosa: $response');
    } catch (e) {
      setState(() {
        _result = '''
❌ ERROR DE CONEXIÓN

URL: ${AppConfig.baseUrl}
Error: $e

Posibles causas:
1. El servidor Django no está corriendo
2. Usa 127.0.0.1 en lugar de 0.0.0.0
3. Firewall bloqueando la conexión
4. Dispositivos en diferentes redes WiFi

Solución:
- Ejecuta en Django: python manage.py runserver 0.0.0.0:8000
- Verifica que ambos dispositivos estén en la misma red WiFi
        ''';
      });
      
      print('❌ Error de conexión: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test de Conexión'),
        backgroundColor: const Color(0xFF06B6D4),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Configuración Actual:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'URL Base: ${AppConfig.baseUrl}',
                    style: const TextStyle(fontFamily: 'monospace'),
                  ),
                  Text(
                    'Endpoint: ${AppConfig.healthEndpoint}',
                    style: const TextStyle(fontFamily: 'monospace'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _testConnection,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF06B6D4),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Probar Conexión',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _result,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
