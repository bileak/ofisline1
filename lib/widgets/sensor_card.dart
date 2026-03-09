import 'package:flutter/material.dart';
import '../models/models.dart';

class SensorCard extends StatelessWidget {
  final Sensor sensor;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const SensorCard({
    super.key,
    required this.sensor,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getSensorColor().withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getSensorIcon(),
                      color: _getSensorColor(),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sensor.sensorName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'ID: ${sensor.sensorId}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Düzenleme butonu
                  if (onEdit != null)
                    IconButton(
                      icon: const Icon(Icons.edit, size: 18, color: Colors.blue),
                      onPressed: onEdit,
                    ),
                  // Silme butonu
                  if (onDelete != null)
                    IconButton(
                      icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                      onPressed: onDelete,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Son Değer',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            sensor.lastValue?.toStringAsFixed(1) ?? '--',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: _getValueColor(),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            sensor.unit ?? '',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getValueColor().withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      sensor.getValueStatus(),
                      style: TextStyle(
                        color: _getValueColor(),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.access_time, size: 12, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      sensor.lastTimestamp != null
                          ? 'Son güncelleme: ${_formatTime(sensor.lastTimestamp!)}'
                          : 'Henüz veri yok',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (sensor.machineName != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.precision_manufacturing, size: 12, color: Colors.grey.shade500),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        sensor.machineName!,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _getSensorIcon() {
    switch (sensor.sensorType) {
      case 'temperature':
        return Icons.thermostat;
      case 'pressure':
        return Icons.speed;
      case 'vibration':
        return Icons.vibration;
      case 'humidity':
        return Icons.water_drop;
      case 'current':
        return Icons.electric_bolt;
      case 'voltage':
        return Icons.bolt;
      default:
        return Icons.sensors;
    }
  }

  Color _getSensorColor() {
    switch (sensor.sensorType) {
      case 'temperature':
        return Colors.red;
      case 'pressure':
        return Colors.blue;
      case 'vibration':
        return Colors.orange;
      case 'humidity':
        return Colors.lightBlue;
      case 'current':
        return Colors.amber;
      case 'voltage':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Color _getValueColor() {
    if (sensor.lastValue == null) return Colors.grey;
    if (sensor.criticalThreshold != null && sensor.lastValue! >= sensor.criticalThreshold!) {
      return Colors.red;
    }
    if (sensor.warningThreshold != null && sensor.lastValue! >= sensor.warningThreshold!) {
      return Colors.orange;
    }
    return Colors.green;
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'şimdi';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} dakika önce';
    } else if (difference.inDays < 1) {
      return '${difference.inHours} saat önce';
    } else {
      return '${date.day}.${date.month}.${date.year}';
    }
  }
}