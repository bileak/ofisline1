import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/machine_provider.dart';
import '../../providers/sensor_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final machineProvider = Provider.of<MachineProvider>(context);
    final sensorProvider = Provider.of<SensorProvider>(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hoşgeldin mesajı
          Card(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.blue.shade700,
                    Colors.blue.shade500,
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hoş Geldiniz, ${authProvider.currentUser?.fullName ?? 'Kullanıcı'}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Rolünüz: ${authProvider.getRoleName()}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // İstatistik Kartları
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 1.5,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            children: [
              _buildStatCard(
                'Toplam Makine',
                '${machineProvider.machines.length}',
                Icons.precision_manufacturing,
                Colors.blue,
              ),
              _buildStatCard(
                'Aktif Arızalar',
                '${machineProvider.getActiveFailureCount()}',
                Icons.warning,
                Colors.orange,
              ),
              _buildStatCard(
                'Kritik Arızalar',
                '${machineProvider.getCriticalFailureCount()}',
                Icons.error,
                Colors.red,
              ),
              _buildStatCard(
                'Aktif Sensörler',
                '${sensorProvider.getActiveSensorCount()}',
                Icons.sensors,
                Colors.green,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Son Arızalar - Sınırlı sayıda göster
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Son Arıza Talepleri',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Arıza listesi boş olabilir
                  if (machineProvider.failureRequests.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Henüz arıza talebi yok'),
                      ),
                    )
                  else
                  // Maksimum 3 arıza göster (taşmayı önlemek için)
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: machineProvider.failureRequests.length > 3
                          ? 3
                          : machineProvider.failureRequests.length,
                      itemBuilder: (context, index) {
                        final request = machineProvider.failureRequests[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: request.getPriorityColor().withValues(alpha: 0.1),
                            child: Icon(
                              request.getPriorityIcon(),
                              color: request.getPriorityColor(),
                              size: 20,
                            ),
                          ),
                          title: Text(
                            request.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text('Makine: ${request.machineName ?? 'Bilinmiyor'}'),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: request.getStatusColor().withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              request.getStatusText(),
                              style: TextStyle(
                                color: request.getStatusColor(),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                  // Daha fazla varsa link göster
                  if (machineProvider.failureRequests.length > 3)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Center(
                        child: TextButton(
                          onPressed: () {
                            // Arıza talepleri sayfasına git
                            // İleride eklenecek
                          },
                          child: Text('Tümünü Gör (${machineProvider.failureRequests.length})'),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Alt kısımda boşluk bırak
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: () {
          // İleride detay sayfasına yönlendirme yapılabilir
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                icon,
                color: color,
                size: 28,
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}