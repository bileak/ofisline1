import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/sensor_provider.dart';
import '../../widgets/sensor_card.dart';
import '../../widgets/sensor_chart.dart';
import '../../models/models.dart';
import 'sensor_form.dart';

class SensorsScreen extends StatefulWidget {
  const SensorsScreen({super.key});

  @override
  State<SensorsScreen> createState() => _SensorsScreenState();
}

class _SensorsScreenState extends State<SensorsScreen> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'Tümü';
  bool _isLoading = false;

  final List<String> _filters = ['Tümü', 'Aktif', 'Uyarı', 'Kritik', 'Pasif'];

  @override
  void initState() {
    super.initState();
    _loadSensors();
  }

  Future<void> _loadSensors() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final sensorProvider = Provider.of<SensorProvider>(context, listen: false);
      await sensorProvider.loadSensors();
    } catch (e) {
      if (kDebugMode && mounted) {
        if (kDebugMode) {
          print('Sensörler yüklenirken hata: $e');
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final sensorProvider = Provider.of<SensorProvider>(context);
    final hasFullAccess = authProvider.hasPermission('bakim');
    final canDelete = authProvider.hasPermission('yonetici');

    return Column(
      children: [
        // Arama ve Filtreleme
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Sensör ara...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onChanged: (value) {
                    // Arama işlemi
                  },
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButton<String>(
                  value: _selectedFilter,
                  underline: const SizedBox(),
                  items: _filters.map((String filter) {
                    return DropdownMenuItem(
                      value: filter,
                      child: Text(filter),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedFilter = value!;
                    });
                  },
                ),
              ),
              if (hasFullAccess) ...[
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: () => _navigateToAddSensor(),
                  icon: const Icon(Icons.add),
                  label: const Text('Sensör Ekle'),
                ),
              ],
            ],
          ),
        ),

        // Sensör Listesi
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : sensorProvider.sensors.isEmpty
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.sensors_off,
                  size: 64,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'Henüz sensör bulunmuyor',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey.shade600,
                  ),
                ),
                if (hasFullAccess) ...[
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _navigateToAddSensor(),
                    icon: const Icon(Icons.add),
                    label: const Text('Sensör Ekle'),
                  ),
                ],
              ],
            ),
          )
              : GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _getCrossAxisCount(context),
              childAspectRatio: 1.4,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: sensorProvider.sensors.length,
            itemBuilder: (context, index) {
              final sensor = sensorProvider.sensors[index];
              return SensorCard(
                sensor: sensor,
                onTap: () => _showSensorDetails(context, sensor),
                onEdit: hasFullAccess
                    ? () => _navigateToEditSensor(sensor)
                    : null,
                onDelete: canDelete
                    ? () => _showDeleteConfirmation(sensor)
                    : null,
              );
            },
          ),
        ),
      ],
    );
  }

  int _getCrossAxisCount(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    if (width < 600) return 1;
    if (width < 900) return 2;
    if (width < 1200) return 3;
    return 4;
  }

  void _showSensorDetails(BuildContext context, Sensor sensor) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => Dialog(
        child: Container(
          width: 800,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.sensors,
                    size: 32,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      sensor.sensorName,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(dialogContext), // dialogContext kullanıldı
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Sensör Detayları
              Wrap(
                spacing: 24,
                runSpacing: 16,
                children: [
                  _buildDetailItem('Sensör ID', sensor.sensorId),
                  _buildDetailItem('Tip', sensor.getSensorTypeText()),
                  _buildDetailItem('Konum', sensor.location ?? 'Belirtilmemiş'),
                  _buildDetailItem('Durum', sensor.isActive ? 'Aktif' : 'Pasif'),
                  if (sensor.machineId != null)
                    _buildDetailItem('Bağlı Makine', sensor.machineName ?? ''),
                ],
              ),

              const SizedBox(height: 24),

              // Sensör Grafiği
              Expanded(
                child: SensorChart(sensorId: sensor.sensorId),
              ),

              const SizedBox(height: 16),

              // Son Veriler
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildMetricItem(
                      'Son Değer',
                      sensor.lastValue != null
                          ? '${sensor.lastValue!.toStringAsFixed(1)} ${sensor.unit ?? ''}'
                          : '--',
                      Icons.analytics,
                    ),
                    _buildMetricItem(
                      'Min',
                      sensor.minRange != null
                          ? '${sensor.minRange!.toStringAsFixed(1)} ${sensor.unit ?? ''}'
                          : '--',
                      Icons.trending_down,
                    ),
                    _buildMetricItem(
                      'Max',
                      sensor.maxRange != null
                          ? '${sensor.maxRange!.toStringAsFixed(1)} ${sensor.unit ?? ''}'
                          : '--',
                      Icons.trending_up,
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

  Widget _buildDetailItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue.shade700),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _navigateToAddSensor() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SensorForm(),
      ),
    ).then((value) {
      if (value == true && mounted) { // mounted kontrolü eklendi
        _loadSensors();
      }
    });
  }

  void _navigateToEditSensor(Sensor sensor) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SensorForm(existingSensor: sensor),
      ),
    ).then((value) {
      if (value == true && mounted) { // mounted kontrolü eklendi
        _loadSensors();
      }
    });
  }

  void _showDeleteConfirmation(Sensor sensor) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Sensör Sil'),
        content: Text('${sensor.sensorName} sensörünü silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext), // dialogContext kullanıldı
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext); // dialogContext kullanıldı

              if (sensor.firestoreId == null) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Silme işlemi için ID bulunamadı'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
                return;
              }

              final sensorProvider = Provider.of<SensorProvider>(context, listen: false);
              bool success = await sensorProvider.deleteSensor(sensor.firestoreId!);

              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${sensor.sensorName} silindi'),
                    backgroundColor: Colors.green,
                  ),
                );
                _loadSensors();
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Silme işlemi başarısız'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}