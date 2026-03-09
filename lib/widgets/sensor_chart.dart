import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sensor_provider.dart';
import '../models/models.dart';

class SensorChart extends StatefulWidget {
  final String sensorId; // int'ten String'e çevrildi

  const SensorChart({
    super.key,
    required this.sensorId,
  });

  @override
  State<SensorChart> createState() => _SensorChartState();
}

class _SensorChartState extends State<SensorChart> {
  List<SensorData> _historyData = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    final sensorProvider = Provider.of<SensorProvider>(context, listen: false);
    _historyData = await sensorProvider.getSensorHistory(widget.sensorId);
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_historyData.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.show_chart,
              size: 48,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 8),
            Text(
              'Henüz veri bulunmuyor',
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CustomPaint(
                painter: _SensorChartPainter(
                  data: _historyData,
                  unit: _historyData.first.unit ?? '',
                ),
              ),
            ),
          ),
          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDateTime(_historyData.last.timestamp),
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                ),
                Text(
                  'Şimdi',
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

// Basit bir grafik çizici (custom painter)
class _SensorChartPainter extends CustomPainter {
  final List<SensorData> data;
  final String unit;

  _SensorChartPainter({
    required this.data,
    required this.unit,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    // Arkaplan çizgileri
    final bgPaint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1;

    // Yatay çizgiler (4 yatay çizgi)
    for (int i = 0; i <= 4; i++) {
      double y = size.height * i / 4;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        bgPaint,
      );
    }

    // Değerleri bul
    double maxValue = data.map((d) => d.value).reduce((a, b) => a > b ? a : b);
    double minValue = data.map((d) => d.value).reduce((a, b) => a < b ? a : b);
    double range = maxValue - minValue;
    if (range == 0) range = 1;

    // Veri çizgisi
    final linePaint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final points = <Offset>[];
    for (int i = 0; i < data.length; i++) {
      double x = size.width * i / (data.length - 1);
      double y = size.height - ((data[i].value - minValue) / range) * size.height;
      points.add(Offset(x, y.clamp(0, size.height)));
    }

    // Noktaları birleştir
    for (int i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i + 1], linePaint);
    }

    // Noktaları çiz
    final pointPaint = Paint()
      ..color = Colors.blue.shade700
      ..style = PaintingStyle.fill;

    for (var point in points) {
      canvas.drawCircle(point, 3, pointPaint);
    }

    // Değer etiketleri
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    // Max değer
    textPainter.text = TextSpan(
      text: '${maxValue.toStringAsFixed(1)} $unit',
      style: TextStyle(color: Colors.grey.shade700, fontSize: 10),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(5, 5));

    // Min değer
    textPainter.text = TextSpan(
      text: '${minValue.toStringAsFixed(1)} $unit',
      style: TextStyle(color: Colors.grey.shade700, fontSize: 10),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(5, size.height - 20));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}