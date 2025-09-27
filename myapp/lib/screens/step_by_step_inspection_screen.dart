import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/inspection.dart';
import '../models/inspection_report.dart';
import '../widgets/animated_background.dart';
import '../widgets/glass_card.dart';
import 'inspection_report_screen.dart';

class StepByStepInspectionScreen extends StatefulWidget {
  final InspectionTemplate template;
  
  const StepByStepInspectionScreen({super.key, required this.template});

  @override
  State<StepByStepInspectionScreen> createState() => _StepByStepInspectionScreenState();
}

class _StepByStepInspectionScreenState extends State<StepByStepInspectionScreen> {
  int currentStep = 0;
  List<bool> completedSteps = [];
  List<String> stepNotes = [];
  List<List<XFile>> stepImages = [];
  final ImagePicker _picker = ImagePicker();
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    completedSteps = List.filled(widget.template.checklistItems.length, false);
    stepNotes = List.filled(widget.template.checklistItems.length, '');
    stepImages = List.generate(widget.template.checklistItems.length, (_) => <XFile>[]);
  }

  @override
  Widget build(BuildContext context) {
    final progress = (currentStep + 1) / widget.template.checklistItems.length;
    
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          '${widget.template.type} Inspection',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: _showProgressOverview,
          ),
        ],
      ),
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Progress Header
              GlassCard(
                margin: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Step ${currentStep + 1} of ${widget.template.checklistItems.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${(progress * 100).toInt()}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.white.withOpacity(0.3),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        progress == 1.0 ? Colors.green : Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Current Step Content
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      currentStep = index;
                    });
                  },
                  itemCount: widget.template.checklistItems.length,
                  itemBuilder: (context, index) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          // Step Content
                          GlassCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: completedSteps[index] 
                                            ? Colors.green 
                                            : Colors.blue,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        completedSteps[index] 
                                            ? Icons.check 
                                            : Icons.build,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        widget.template.checklistItems[index],
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                _buildInstructionCard(index),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // Photo Section
                          GlassCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Document with Photos',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    ElevatedButton.icon(
                                      onPressed: () => _takePhoto(index),
                                      icon: const Icon(Icons.camera_alt),
                                      label: const Text('Camera'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blue.withOpacity(0.8),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton.icon(
                                      onPressed: () => _pickFromGallery(index),
                                      icon: const Icon(Icons.photo_library),
                                      label: const Text('Gallery'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.purple.withOpacity(0.8),
                                      ),
                                    ),
                                  ],
                                ),
                                if (stepImages[index].isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    height: 80,
                                    child: ListView.builder(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: stepImages[index].length,
                                      itemBuilder: (context, imgIndex) {
                                        return Padding(
                                          padding: const EdgeInsets.only(right: 8),
                                          child: Stack(
                                            children: [
                                              ClipRRect(
                                                borderRadius: BorderRadius.circular(8),
                                                child: FutureBuilder<Uint8List>(
                                                  future: stepImages[index][imgIndex].readAsBytes(),
                                                  builder: (context, snapshot) {
                                                    if (snapshot.hasData) {
                                                      return Image.memory(
                                                        snapshot.data!,
                                                        width: 80,
                                                        height: 80,
                                                        fit: BoxFit.cover,
                                                      );
                                                    }
                                                    return Container(
                                                      width: 80,
                                                      height: 80,
                                                      color: Colors.grey[300],
                                                      child: const Icon(Icons.image),
                                                    );
                                                  },
                                                ),
                                              ),
                                              Positioned(
                                                top: 2,
                                                right: 2,
                                                child: GestureDetector(
                                                  onTap: () {
                                                    setState(() {
                                                      stepImages[index].removeAt(imgIndex);
                                                    });
                                                  },
                                                  child: Container(
                                                    decoration: const BoxDecoration(
                                                      color: Colors.red,
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: const Icon(
                                                      Icons.close,
                                                      color: Colors.white,
                                                      size: 16,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // Notes Section
                          GlassCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Notes & Observations',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  style: const TextStyle(color: Colors.white),
                                  decoration: InputDecoration(
                                    hintText: 'Add notes about this inspection step...',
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
                                  onChanged: (value) {
                                    stepNotes[index] = value;
                                  },
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // Action Buttons
                          Row(
                            children: [
                              if (index > 0)
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: _previousStep,
                                    icon: const Icon(Icons.arrow_back),
                                    label: const Text('Previous'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.grey.withOpacity(0.8),
                                      padding: const EdgeInsets.all(16),
                                    ),
                                  ),
                                ),
                              if (index > 0) const SizedBox(width: 16),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => _completeStep(index),
                                  icon: Icon(completedSteps[index] ? Icons.check_circle : Icons.check),
                                  label: Text(completedSteps[index] ? 'Completed' : 'Mark Complete'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: completedSteps[index] 
                                        ? Colors.green 
                                        : Colors.blue,
                                    padding: const EdgeInsets.all(16),
                                  ),
                                ),
                              ),
                              if (index < widget.template.checklistItems.length - 1) const SizedBox(width: 16),
                              if (index < widget.template.checklistItems.length - 1)
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: completedSteps[index] ? _nextStep : null,
                                    icon: const Icon(Icons.arrow_forward),
                                    label: const Text('Next'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blue.withOpacity(0.8),
                                      padding: const EdgeInsets.all(16),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          
                          if (index == widget.template.checklistItems.length - 1 && completedSteps[index]) ...[
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _finishInspection,
                                icon: const Icon(Icons.flag),
                                label: const Text('Finish Inspection'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  padding: const EdgeInsets.all(20),
                                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionCard(int index) {
    final instructions = _getInstructionsForStep(widget.template.checklistItems[index]);
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.info_outline, color: Colors.lightBlue, size: 20),
              SizedBox(width: 8),
              Text(
                'Instructions',
                style: TextStyle(
                  color: Colors.lightBlue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...instructions.map((instruction) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('• ', style: TextStyle(color: Colors.white70)),
                Expanded(
                  child: Text(
                    instruction,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  List<String> _getInstructionsForStep(String step) {
    // Return specific instructions based on the step
    if (step.toLowerCase().contains('tire')) {
      return [
        'Check tire pressure with a gauge',
        'Inspect tread depth (minimum 2/32 inch)',
        'Look for uneven wear patterns',
        'Check for cracks or bulges in sidewalls',
      ];
    } else if (step.toLowerCase().contains('brake')) {
      return [
        'Test brake pedal feel and travel',
        'Listen for unusual noises when braking',
        'Check brake fluid level',
        'Inspect brake pads through wheel spokes',
      ];
    } else if (step.toLowerCase().contains('light')) {
      return [
        'Turn on headlights and check both beams',
        'Test turn signals front and rear',
        'Check brake lights and hazard lights',
        'Verify license plate lights work',
      ];
    } else if (step.toLowerCase().contains('fluid')) {
      return [
        'Check engine oil level and color',
        'Verify coolant level in reservoir',
        'Check brake fluid level',
        'Inspect for any visible leaks',
      ];
    }
    
    return [
      'Follow standard inspection procedures',
      'Document any issues found',
      'Take photos of problem areas',
      'Note condition and recommendations',
    ];
  }

  Future<void> _takePhoto(int stepIndex) async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
    if (photo != null) {
      setState(() {
        stepImages[stepIndex].add(photo);
      });
    }
  }

  Future<void> _pickFromGallery(int stepIndex) async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.gallery);
    if (photo != null) {
      setState(() {
        stepImages[stepIndex].add(photo);
      });
    }
  }

  void _completeStep(int index) {
    setState(() {
      completedSteps[index] = !completedSteps[index];
    });
  }

  void _nextStep() {
    if (currentStep < widget.template.checklistItems.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _showProgressOverview() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black87,
        title: const Text('Inspection Progress', style: TextStyle(color: Colors.white)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: widget.template.checklistItems.length,
            itemBuilder: (context, index) {
              return ListTile(
                leading: Icon(
                  completedSteps[index] ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: completedSteps[index] ? Colors.green : Colors.grey,
                ),
                title: Text(
                  widget.template.checklistItems[index],
                  style: TextStyle(
                    color: Colors.white,
                    decoration: completedSteps[index] ? TextDecoration.lineThrough : null,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pageController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _finishInspection() {
    final completedCount = completedSteps.where((completed) => completed).length;
    final totalCount = completedSteps.length;
    final completionPercentage = (completedCount / totalCount * 100);
    
    // Generate comprehensive report
    final report = _generateInspectionReport(completedCount, totalCount, completionPercentage);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black87,
        title: const Text('Inspection Complete!', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              'Completed $completedCount of $totalCount items',
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'Inspection Score: ${completionPercentage.toInt()}%',
              style: const TextStyle(color: Colors.green, fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Done'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => InspectionReportScreen(report: report),
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text('View Report'),
          ),
        ],
      ),
    );
  }

  InspectionReport _generateInspectionReport(int completedCount, int totalCount, double completionPercentage) {
    // Generate inspection items from completed steps
    List<InspectionItem> items = [];
    List<String> criticalIssues = [];
    List<String> recommendations = [];
    double totalCost = 0;
    
    for (int i = 0; i < widget.template.checklistItems.length; i++) {
      String status = completedSteps[i] ? 'pass' : 'not_checked';
      String notes = stepNotes[i].isEmpty ? 'No issues noted' : stepNotes[i];
      double? itemCost;
      
      // Analyze notes for issues
      if (stepNotes[i].toLowerCase().contains('problem') || 
          stepNotes[i].toLowerCase().contains('issue') ||
          stepNotes[i].toLowerCase().contains('damage')) {
        status = 'fail';
        criticalIssues.add('${widget.template.checklistItems[i]}: ${stepNotes[i]}');
        itemCost = _estimateCostForItem(widget.template.checklistItems[i]);
        totalCost += itemCost ?? 0;
      } else if (stepNotes[i].toLowerCase().contains('wear') ||
                 stepNotes[i].toLowerCase().contains('check')) {
        status = 'warning';
        itemCost = _estimateCostForItem(widget.template.checklistItems[i]) * 0.5;
        totalCost += itemCost ?? 0;
      }
      
      items.add(InspectionItem(
        name: widget.template.checklistItems[i],
        status: status,
        notes: notes,
        photoUrls: stepImages[i].map((img) => img.path).toList(),
        recommendation: _getRecommendationForItem(widget.template.checklistItems[i], status),
        estimatedCost: itemCost,
      ));
    }
    
    // Generate recommendations
    if (completionPercentage < 70) {
      recommendations.add('Complete remaining inspection items for full assessment');
    }
    if (criticalIssues.isNotEmpty) {
      recommendations.add('Address critical issues immediately before vehicle operation');
      recommendations.add('Schedule repairs with certified technician');
    }
    if (totalCost > 1000) {
      recommendations.add('Consider cost-benefit analysis for major repairs');
    }
    recommendations.add('Schedule next inspection in 6 months or 10,000 miles');
    
    String overallCondition = _determineOverallCondition(completionPercentage, criticalIssues.length);
    
    return InspectionReport(
      inspectionId: 'INS-${DateTime.now().millisecondsSinceEpoch}',
      vehicleInfo: '2020 Toyota Camry - 50,000 miles', // Mock data
      inspectionType: widget.template.type,
      completedDate: DateTime.now(),
      inspector: 'Mobile Inspector', // Mock data
      totalSteps: totalCount,
      completedSteps: completedCount,
      completionPercentage: completionPercentage,
      items: items,
      criticalIssues: criticalIssues,
      recommendations: recommendations,
      estimatedRepairCost: totalCost,
      overallCondition: overallCondition,
      nextInspectionDue: _calculateNextInspectionDate(),
    );
  }
  
  double _estimateCostForItem(String item) {
    if (item.toLowerCase().contains('brake')) return 300;
    if (item.toLowerCase().contains('tire')) return 150;
    if (item.toLowerCase().contains('engine')) return 500;
    if (item.toLowerCase().contains('transmission')) return 800;
    if (item.toLowerCase().contains('battery')) return 120;
    return 100; // Default cost
  }
  
  String _getRecommendationForItem(String item, String status) {
    if (status == 'fail') {
      return 'Immediate repair required';
    } else if (status == 'warning') {
      return 'Monitor closely, repair within 30 days';
    }
    return 'Continue regular maintenance';
  }
  
  String _determineOverallCondition(double completionPercentage, int criticalIssues) {
    if (criticalIssues > 2) return 'Poor';
    if (criticalIssues > 0) return 'Fair';
    if (completionPercentage >= 90) return 'Excellent';
    if (completionPercentage >= 70) return 'Good';
    return 'Fair';
  }
  
  String _calculateNextInspectionDate() {
    final nextDate = DateTime.now().add(const Duration(days: 180));
    return '${nextDate.day}/${nextDate.month}/${nextDate.year}';
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}