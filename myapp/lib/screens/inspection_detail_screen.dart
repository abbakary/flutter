import 'package:flutter/material.dart';
import '../models/inspection.dart';
import '../widgets/animated_background.dart';
import '../widgets/glass_card.dart';

class InspectionDetailScreen extends StatefulWidget {
  final Inspection inspection;
  
  const InspectionDetailScreen({super.key, required this.inspection});

  @override
  State<InspectionDetailScreen> createState() => _InspectionDetailScreenState();
}

class _InspectionDetailScreenState extends State<InspectionDetailScreen> {
  late List<String> checklistItems;
  late List<bool> checkedItems;
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final template = InspectionTemplate.getTemplates()
        .firstWhere((t) => t.type == widget.inspection.type);
    checklistItems = template.checklistItems;
    checkedItems = List.filled(checklistItems.length, false);
    _notesController.text = widget.inspection.notes ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          widget.inspection.type,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (widget.inspection.status == 'scheduled')
            IconButton(
              icon: const Icon(Icons.play_arrow),
              onPressed: _startInspection,
            ),
        ],
      ),
      body: AnimatedBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _getStatusColor(widget.inspection.status),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _getStatusIcon(widget.inspection.status),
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
                                  widget.inspection.type,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Scheduled: ${_formatDate(widget.inspection.scheduledDate)}',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: _getStatusColor(widget.inspection.status).withOpacity(0.3),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              widget.inspection.status.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (widget.inspection.cost != null) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            const Icon(Icons.attach_money, color: Colors.green, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Cost: \$${widget.inspection.cost!.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Inspection Checklist',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: GlassCard(
                    padding: const EdgeInsets.all(8),
                    child: ListView.builder(
                      itemCount: checklistItems.length,
                      itemBuilder: (context, index) {
                        return CheckboxListTile(
                          title: Text(
                            checklistItems[index],
                            style: TextStyle(
                              color: Colors.white,
                              decoration: checkedItems[index] 
                                  ? TextDecoration.lineThrough 
                                  : null,
                            ),
                          ),
                          value: checkedItems[index],
                          onChanged: widget.inspection.status == 'completed' 
                              ? null 
                              : (value) {
                                  setState(() {
                                    checkedItems[index] = value ?? false;
                                  });
                                },
                          activeColor: Colors.green,
                          checkColor: Colors.white,
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Notes',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _notesController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Add inspection notes...',
                          hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                          ),
                        ),
                        maxLines: 3,
                        readOnly: widget.inspection.status == 'completed',
                      ),
                    ],
                  ),
                ),
                if (widget.inspection.status != 'completed') ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _completeInspection,
                          icon: const Icon(Icons.check_circle),
                          label: const Text('Complete Inspection'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.all(16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return Colors.green;
      case 'in_progress':
        return Colors.orange;
      case 'scheduled':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'completed':
        return Icons.check_circle;
      case 'in_progress':
        return Icons.hourglass_empty;
      case 'scheduled':
        return Icons.schedule;
      default:
        return Icons.help;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _startInspection() {
    setState(() {
      // Update inspection status to in_progress
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Inspection started'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _completeInspection() {
    final completedItems = checkedItems.where((item) => item).length;
    final totalItems = checklistItems.length;
    
    if (completedItems < totalItems) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.black87,
          title: const Text('Incomplete Inspection', style: TextStyle(color: Colors.white)),
          content: Text(
            'You have completed $completedItems out of $totalItems items. Are you sure you want to finish?',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _finishInspection();
              },
              child: const Text('Complete Anyway'),
            ),
          ],
        ),
      );
    } else {
      _finishInspection();
    }
  }

  void _finishInspection() {
    setState(() {
      // Update inspection status to completed
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Inspection completed successfully!'),
        backgroundColor: Colors.green,
      ),
    );
    
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }
}