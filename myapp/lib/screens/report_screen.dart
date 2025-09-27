import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/diagnosis_provider.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DiagnosisProvider>().generateReport();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diagnosis Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareReport,
          ),
        ],
      ),
      body: Consumer<DiagnosisProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.report == null) {
            return const Center(
              child: Text('No report available'),
            );
          }

          final report = provider.report!;
          final vehicleInfo = report['vehicle_info'];
          final costEstimate = report['cost_estimate'];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Card(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.assignment,
                              size: 32,
                              color: Theme.of(context).primaryColor,
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Diagnosis Report',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Generated: ${report['diagnosis_date']}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Vehicle Information
                _buildSection(
                  'Vehicle Information',
                  Icons.directions_car,
                  [
                    _buildInfoRow('Make', vehicleInfo['make']),
                    _buildInfoRow('Model', vehicleInfo['model']),
                    _buildInfoRow('Year', vehicleInfo['year'].toString()),
                    _buildInfoRow('Mileage', '${vehicleInfo['mileage']} miles'),
                  ],
                ),

                // Symptoms
                _buildSection(
                  'Reported Symptoms',
                  Icons.description,
                  [
                    Text(
                      report['symptoms'],
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),

                // Priority
                _buildSection(
                  'Priority Level',
                  Icons.priority_high,
                  [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getPriorityColor(report['priority']),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        report['priority'].toString().toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                // Identified Parts
                if (report['identified_parts'] != null &&
                    (report['identified_parts'] as List).isNotEmpty)
                  _buildSection(
                    'Identified Parts',
                    Icons.build,
                    (report['identified_parts'] as List)
                        .map((part) => Chip(
                              label: Text(part.toString()),
                              backgroundColor: Colors.blue.withOpacity(0.1),
                            ))
                        .toList(),
                  ),

                // Detected Issues
                if (report['detected_issues'] != null &&
                    (report['detected_issues'] as List).isNotEmpty)
                  _buildSection(
                    'Detected Issues',
                    Icons.warning,
                    (report['detected_issues'] as List)
                        .map((issue) => ListTile(
                              leading: const Icon(
                                Icons.error_outline,
                                color: Colors.orange,
                              ),
                              title: Text(issue.toString()),
                              contentPadding: EdgeInsets.zero,
                            ))
                        .toList(),
                  ),

                // Suggested Actions
                if (report['suggested_actions'] != null &&
                    (report['suggested_actions'] as List).isNotEmpty)
                  _buildSection(
                    'Suggested Actions',
                    Icons.checklist,
                    (report['suggested_actions'] as List)
                        .asMap()
                        .entries
                        .map((entry) => ListTile(
                              leading: CircleAvatar(
                                radius: 12,
                                child: Text('${entry.key + 1}'),
                              ),
                              title: Text(entry.value.toString()),
                              contentPadding: EdgeInsets.zero,
                            ))
                        .toList(),
                  ),

                // Cost Estimate
                _buildSection(
                  'Cost Estimate',
                  Icons.attach_money,
                  [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Estimated Cost Range:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '\$${costEstimate['min'].toStringAsFixed(0)} - \$${costEstimate['max'].toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Estimated Time:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${report['estimated_time_hours']} hours',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ],
                ),

                // Confidence Score
                _buildSection(
                  'AI Confidence',
                  Icons.psychology,
                  [
                    Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: report['confidence_score'],
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _getConfidenceColor(report['confidence_score']),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${(report['confidence_score'] * 100).toStringAsFixed(1)}%',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 24),
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue),
                        SizedBox(height: 8),
                        Text(
                          'Disclaimer: This diagnosis is AI-generated and should be verified by a qualified mechanic before taking any action.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label:',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(value),
        ],
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'urgent':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 0.8) return Colors.green;
    if (confidence >= 0.6) return Colors.orange;
    return Colors.red;
  }

  void _shareReport() {
    // Implement share functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Share functionality would be implemented here')),
    );
  }
}