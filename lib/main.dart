import 'package:flutter/material.dart';

void main() => runApp(const NuclearPlantApp());

class NuclearPlantApp extends StatelessWidget {
  const NuclearPlantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Central Nuclear - IHC',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF2563EB),
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        fontFamily: 'Roboto',
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          headlineMedium: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
          bodyLarge: TextStyle(
            fontSize: 18,
            color: Color(0xFFCBD5E1),
          ),
          bodyMedium: TextStyle(
            fontSize: 16,
            color: Color(0xFF94A3B8),
          ),
        ),
      ),
      home: const NuclearPlantScreen(),
    );
  }
}

class NuclearPlantScreen extends StatefulWidget {
  const NuclearPlantScreen({super.key});

  @override
  _NuclearPlantScreenState createState() => _NuclearPlantScreenState();
}

class _NuclearPlantScreenState extends State<NuclearPlantScreen> {
  // Estado del reactor
  double _temperature = 385.0;
  double _waterLevel = 65.0;
  double _energyOutput = 850.0;
  int _currentStep = 0;
  int _timeRemaining = 30;
  int _errors = 0;
  int _tasksCompleted = 0;
  bool _isActive = true;
  bool _isEmergencyAvailable = false;

  // Lista de protocolos
  final List<Map<String, dynamic>> _protocols = [
    {'step': 1, 'title': 'Detener turbinas de generación', 'completed': false},
    {'step': 2, 'title': 'Ventilar contenido radioactivo', 'completed': false},
    {'step': 3, 'title': 'Evacuar agua caliente / Ingresar fría', 'completed': false},
    {'step': 4, 'title': 'Apagar reactor nuclear', 'completed': false},
    {'step': 5, 'title': 'Botón de emergencia final', 'completed': false},
  ];

  @override
  void initState() {
    super.initState();
    // Iniciar temporizador
    _startTimer();
  }

  void _startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (_isActive && _timeRemaining > 0) {
        setState(() {
          _timeRemaining--;
          if (_currentStep < 4) {
            _temperature = (_temperature + 1).clamp(0.0, 600.0);
          }
          // Actualizar energía basada en temperatura
          _energyOutput = (_temperature * 2.2).clamp(0.0, 1000.0);
          
          if (_timeRemaining == 0) {
            _showAlert('Tiempo Agotado', 
                'No completó el protocolo a tiempo. El reactor ha sufrido una fusión del núcleo.');
            _isActive = false;
          }
        });
        _startTimer();
      }
    });
  }

  void _updateDisplay() {
    setState(() {
      // Actualizar estado de protocolos
      for (int i = 0; i < _protocols.length; i++) {
        _protocols[i]['completed'] = i < _currentStep;
      }
      
      // Verificar si emergencia está disponible
      _isEmergencyAvailable = _currentStep == 5;
      
      // Actualizar métricas
      _tasksCompleted = _currentStep;
    });
  }

  void _showAlert(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: Text(title, style: const TextStyle(color: Color(0xFF60A5FA))),
        content: Text(message, style: const TextStyle(color: Color(0xFFCBD5E1))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Aceptar', style: TextStyle(color: Color(0xFF3B82F6))),
          ),
        ],
      ),
    );
  }

  void _handleWrongAction() {
    setState(() {
      _errors++;
    });
    _showAlert('Error de Secuencia', 
        'Ha realizado una acción en el orden incorrecto. Revise el protocolo.');
  }

  void _stopTurbines() {
    if (!_isActive) return;
    if (_currentStep != 0) return _handleWrongAction();
    
    setState(() {
      _energyOutput = 0;
      _currentStep++;
    });
    _updateDisplay();
  }

  void _ventilate() {
    if (!_isActive) return;
    if (_currentStep != 1) return _handleWrongAction();
    
    setState(() {
      _temperature = (_temperature - 20).clamp(0.0, 600.0);
      _currentStep++;
    });
    _updateDisplay();
  }

  void _addWater() {
    if (!_isActive) return;
    if (_currentStep != 2) return _handleWrongAction();
    
    setState(() {
      _waterLevel = (_waterLevel + 10).clamp(0.0, 100.0);
      _temperature = (_temperature - 15).clamp(0.0, 600.0);
      _currentStep++;
    });
    _updateDisplay();
  }

  void _shutdownReactor() {
    if (!_isActive) return;
    if (_currentStep != 3) return _handleWrongAction();
    
    setState(() {
      _temperature = (_temperature - 100).clamp(0.0, 600.0);
      _currentStep++;
    });
    _updateDisplay();
  }

  void _emergencyShutdown() {
    if (!_isActive) return;
    if (_currentStep != 4) return _handleWrongAction();
    
    setState(() {
      _currentStep++;
      _isActive = false;
    });
    _updateDisplay();
    _showAlert('Éxito del Protocolo', 
        '¡Reactor apagado correctamente! Ha evitado la catástrofe nuclear.');
  }

  Color _getProgressColor(double value, String type) {
    switch (type) {
      case 'temp':
        if (value > 450) return Colors.red;
        if (value > 400) return Colors.orange;
        return const Color(0xFF3B82F6);
      case 'water':
        if (value < 30) return Colors.red;
        if (value < 50) return Colors.orange;
        return const Color(0xFF06B6D4);
      case 'energy':
        return const Color(0xFF10B981);
      default:
        return const Color(0xFF3B82F6);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Central Nuclear - Feria de Ciencia',
                      style: Theme.of(context).textTheme.headlineLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Simulación educativa - Interacción Hombre Computador',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Warning Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF991B1B).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFDC2626)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning, color: Color(0xFFF87171)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'ESCENARIO DE EMERGENCIA: Tienes $_timeRemaining segundos para apagar el reactor',
                        style: const TextStyle(
                          color: Color(0xFFFECACA),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Main Content
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Panel - Operator Info
                  Expanded(
                    flex: 2,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFF60A5FA), width: 2),
                            ),
                            child: const Icon(Icons.person, size: 40, color: Colors.white),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Personal de Limpieza',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Operador en situación de emergencia',
                            style: TextStyle(color: Color(0xFF94A3B8)),
                          ),
                          
                          const SizedBox(height: 24),
                          const Divider(color: Color(0xFF475569)),
                          const SizedBox(height: 16),
                          
                          // Metrics
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.timer, size: 20, color: Color(0xFF60A5FA)),
                                  SizedBox(width: 8),
                                  Text('Métricas del Sistema', 
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF60A5FA),
                                      )),
                                ],
                              ),
                              const SizedBox(height: 16),
                              
                              _buildMetricRow('Tiempo restante:', '$_timeRemaining s'),
                              _buildMetricRow('Tareas completadas:', '$_tasksCompleted/5'),
                              _buildMetricRow('Errores cometidos:', '$_errors'),
                              _buildMetricRow('Estado del reactor:', 
                                  _isActive ? 'Operativo' : 'Apagado',
                                  color: _isActive ? const Color(0xFF10B981) : const Color(0xFFDC2626)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(width: 16),
                  
                  // Center Panel - Controls
                  Expanded(
                    flex: 5,
                    child: Column(
                      children: [
                        // Temperature Card
                        _buildControlCard(
                          context,
                          title: '🌡️ Temperatura del Agua Refrigerante',
                          value: '${_temperature.toStringAsFixed(1)} °C',
                          progress: _temperature / 600,
                          progressColor: _getProgressColor(_temperature, 'temp'),
                          showWarning: _temperature > 400,
                          warningText: _temperature > 450 
                              ? '🚨 PELIGRO: Temperatura extremadamente crítica!'
                              : '⚠ Temperatura crítica (>400 °C)',
                          buttons: [
                            _buildButton(
                              '💧 Añadir agua fría',
                              const Color(0xFF2563EB),
                              _addWater,
                            ),
                            _buildButton(
                              '💨 Ventilar sistema',
                              const Color(0xFF475569),
                              _ventilate,
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Water Level Card
                        _buildControlCard(
                          context,
                          title: '💧 Nivel de Agua en el Sistema',
                          value: '${_waterLevel.toStringAsFixed(1)} %',
                          progress: _waterLevel / 100,
                          progressColor: _getProgressColor(_waterLevel, 'water'),
                          showWarning: false,
                          buttons: [],
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Energy Card
                        _buildControlCard(
                          context,
                          title: '⚡ Energía Generada',
                          value: '${_energyOutput.toStringAsFixed(0)} MWe',
                          progress: _energyOutput / 1000,
                          progressColor: _getProgressColor(_energyOutput, 'energy'),
                          showWarning: false,
                          buttons: [
                            _buildButton(
                              '⚡ Detener turbinas',
                              const Color(0xFF2563EB),
                              _stopTurbines,
                            ),
                            _buildButton(
                              '🔴 Apagar reactor',
                              const Color(0xFFDC2626),
                              _shutdownReactor,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(width: 16),
                  
                  // Right Panel - Protocol
                  Expanded(
                    flex: 3,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.list_alt, color: Color(0xFF60A5FA)),
                              const SizedBox(width: 8),
                              Text(
                                '📋 Protocolo de Emergencia',
                                style: Theme.of(context).textTheme.headlineMedium,
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 8),
                          Text(
                            'Complete en orden antes de 30 segundos',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          
                          const SizedBox(height: 20),
                          
                          // Protocol Steps
                          Expanded(
                            child: ListView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _protocols.length,
                              itemBuilder: (context, index) {
                                final protocol = _protocols[index];
                                final isCompleted = protocol['completed'] as bool;
                                final isCurrent = index == _currentStep;
                                
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: isCompleted
                                        ? const Color(0xFF10B981).withOpacity(0.1)
                                        : isCurrent
                                            ? const Color(0xFF3B82F6).withOpacity(0.1)
                                            : const Color(0xFF334155).withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isCompleted
                                          ? const Color(0xFF10B981)
                                          : isCurrent
                                              ? const Color(0xFF3B82F6)
                                              : Colors.transparent,
                                      width: 2,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color: isCompleted
                                              ? const Color(0xFF10B981)
                                              : isCurrent
                                                  ? const Color(0xFF3B82F6)
                                                  : const Color(0xFF475569),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(
                                            '${protocol['step']}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          protocol['title'] as String,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                            color: isCompleted
                                                ? const Color(0xFFA7F3D0)
                                                : isCurrent
                                                    ? const Color(0xFFBFDBFE)
                                                    : const Color(0xFFCBD5E1),
                                          ),
                                        ),
                                      ),
                                      if (isCompleted)
                                        const Icon(Icons.check_circle, color: Color(0xFF10B981), size: 20),
                                      if (isCurrent)
                                        const Icon(Icons.arrow_forward, color: Color(0xFF60A5FA), size: 20),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          
                          const SizedBox(height: 20),
                          
                          // Emergency Button
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF991B1B).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFDC2626)),
                            ),
                            child: Column(
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.emergency, color: Color(0xFFF87171)),
                                    SizedBox(width: 8),
                                    Text(
                                      '🚨 Control de Emergencia',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFFF87171),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _isEmergencyAvailable
                                      ? 'Protocolo completado. Listo para emergencia.'
                                      : 'Solo disponible después de completar el protocolo',
                                  style: const TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  height: 60,
                                  child: ElevatedButton(
                                    onPressed: _isEmergencyAvailable ? _emergencyShutdown : null,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFDC2626),
                                      disabledBackgroundColor: const Color(0xFF475569),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.emergency, size: 24),
                                        SizedBox(width: 12),
                                        Text(
                                          'DETENCIÓN DE EMERGENCIA',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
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
                ],
              ),
              
              const SizedBox(height: 20),
              
              // Footer
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Text(
                  'Proyecto Integrador - ISWZ1202 Interacción Hombre Computador | '
                  'Simulación para evaluación de usabilidad',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricRow(String label, String value, {Color color = const Color(0xFFBFDBFE)}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF94A3B8))),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildControlCard(
    BuildContext context, {
    required String title,
    required String value,
    required double progress,
    required Color progressColor,
    required bool showWarning,
    String warningText = '',
    required List<Widget> buttons,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          
          const SizedBox(height: 12),
          
          Text(
            value,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Color(0xFF60A5FA),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Progress Bar
          Stack(
            children: [
              Container(
                height: 20,
                decoration: BoxDecoration(
                  color: const Color(0xFF334155),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Container(
                height: 20,
                width: MediaQuery.of(context).size.width * progress,
                decoration: BoxDecoration(
                  color: progressColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0', style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
              Text('50%', style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
              Text('100%', style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
            ],
          ),
          
          if (showWarning)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFF59E0B)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning, color: Color(0xFFF59E0B), size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        warningText,
                        style: const TextStyle(color: Color(0xFFFDE68A)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          
          if (buttons.isNotEmpty) ...[
            const SizedBox(height: 20),
            Row(
              children: buttons
                  .map((button) => Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: button,
                        ),
                      ))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildButton(String text, Color color, VoidCallback onPressed) {
    return SizedBox(
      height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}