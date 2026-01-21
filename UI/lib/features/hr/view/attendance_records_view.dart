import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AttendanceRecordsView extends StatelessWidget {
  const AttendanceRecordsView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Mock attendance data
    final attendanceRecords = [
      {'date': '20 Jan 2026', 'punchIn': '08:55 AM', 'punchOut': '05:10 PM', 'overtime': '0h 10m', 'status': 'On Time'},
      {'date': '19 Jan 2026', 'punchIn': '09:15 AM', 'punchOut': '05:00 PM', 'overtime': '0h 0m', 'status': 'Late In'},
      {'date': '18 Jan 2026', 'punchIn': '08:50 AM', 'punchOut': '04:45 PM', 'overtime': '0h 0m', 'status': 'Early Out'},
      {'date': '17 Jan 2026', 'punchIn': '08:45 AM', 'punchOut': '06:30 PM', 'overtime': '1h 30m', 'status': 'On Time'},
      {'date': '16 Jan 2026', 'punchIn': '09:00 AM', 'punchOut': '05:00 PM', 'overtime': '0h 0m', 'status': 'On Time'},
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Attendance Records', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              color: theme.primaryColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
              onPressed: () => context.pop(),
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(8),
              ),
              child: IconButton(
                icon: const Icon(Icons.fingerprint, color: Colors.white, size: 20),
                onPressed: () {
                  // Show punch in dialog
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Punch In'),
                      content: const Text('Are you sure you want to punch in now?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Punched In Successfully at ${DateTime.now().hour}:${DateTime.now().minute}')),
                            );
                          },
                          child: const Text('Confirm'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary Cards
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue.shade50,
            child: Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    icon: Icons.access_time,
                    label: 'Total Days',
                    value: '22',
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    icon: Icons.event_available,
                    label: 'Present',
                    value: '20',
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    icon: Icons.schedule,
                    label: 'Late In',
                    value: '2',
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
          ),

          // Records List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: attendanceRecords.length,
              itemBuilder: (context, index) {
                final record = attendanceRecords[index];
                return _buildAttendanceCard(record, theme);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceCard(Map<String, String> record, ThemeData theme) {
    final status = record['status']!;
    Color statusColor = Colors.green;
    IconData statusIcon = Icons.check_circle;

    if (status == 'Late In') {
      statusColor = Colors.orange;
      statusIcon = Icons.warning_amber_rounded;
    } else if (status == 'Early Out') {
      statusColor = Colors.red;
      statusIcon = Icons.error_outline;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                record['date']!,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(statusIcon, size: 14, color: statusColor),
                    const SizedBox(width: 4),
                    Text(
                      status,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildTimeInfo('Punch In', record['punchIn']!, Icons.login, Colors.green),
              ),
              Expanded(
                child: _buildTimeInfo('Punch Out', record['punchOut']!, Icons.logout, Colors.red),
              ),
            ],
          ),
          if (record['overtime']! != '0h 0m') ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.schedule_outlined, size: 16, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(
                    'Overtime: ${record['overtime']}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeInfo(String label, String time, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
            Text(
              time,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ],
    );
  }
}
