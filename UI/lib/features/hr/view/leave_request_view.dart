import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../viewmodel/leave_viewmodel.dart';
import '../../../core/api/api_service.dart';
import '../../../core/config/app_config.dart';

class LeaveRequestView extends StatefulWidget {
  const LeaveRequestView({super.key});

  @override
  State<LeaveRequestView> createState() => _LeaveRequestViewState();
}

class _LeaveRequestViewState extends State<LeaveRequestView> {
  final _reasonController = TextEditingController();
  final _emergencyController = TextEditingController(text: '+966 123 456 789'); // Placeholder
  String? _selectedCategory;
  String? _selectedDuration;
  String? _selectedDelegation;
  String? _selectedPosition;
  bool _isHalfDay = false;

  @override
  Widget build(BuildContext context) {
    final config = AppConfigProvider.of(context);
    final theme = Theme.of(context);

    return ChangeNotifierProvider(
      create: (_) => LeaveViewModel(apiService: ApiService(config!)),
      child: Consumer<LeaveViewModel>(
        builder: (context, viewModel, child) {
          return Scaffold(
             backgroundColor: Colors.white,
            appBar: AppBar(
              title: Text('Submit Leave', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold)),
              centerTitle: true,
              backgroundColor: Colors.transparent,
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
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Fill Leave Information',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    'Information about leave details',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),

                  // Leave Category
                  _buildCustomDropdown(
                    label: 'Leave Category',
                    value: _selectedCategory,
                    hint: 'Select Category',
                    icon: Icons.history, // Closest match to clock/history icon
                    items: ['Annual Leave', 'Sick Leave', 'Unpaid Leave'],
                    onChanged: (val) => setState(() => _selectedCategory = val),
                  ),
                  const SizedBox(height: 16),

                  // Leave Duration
                  _buildCustomDropdown(
                    label: 'Leave Duration',
                    value: _selectedDuration,
                    hint: 'Select Duration',
                     icon: Icons.calendar_today_outlined,
                    items: ['1 Day', '2 Days', '3 Days', '1 Week'],
                    onChanged: (val) => setState(() => _selectedDuration = val),
                  ),
                  const SizedBox(height: 16),

                  // Is Half Day Toggle
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Is Half Day?',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                        Switch(
                          value: _isHalfDay,
                          onChanged: (val) => setState(() => _isHalfDay = val),
                          activeColor: theme.primaryColor,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Task Delegation
                   _buildCustomDropdown(
                    label: 'Task Delegation',
                    value: _selectedDelegation,
                    hint: 'Select Category', // Screenshot says Select Category here too even though label is Task Delegation
                     icon: Icons.person_outline,
                    items: ['Ahmed Ali', 'Sarah Smith', 'John Doe'],
                    onChanged: (val) => setState(() => _selectedDelegation = val),
                  ),
                  const SizedBox(height: 16),

                  // Emergency Contact
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Emergency Contact During Leave Period', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                           border: Border.all(color: Colors.grey.shade300),
                           borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: 'KSA',
                                items: const [DropdownMenuItem(value: 'KSA', child: Text('KSA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)))],
                                onChanged: (val) {},
                                icon: const Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.blue),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text('|', style: TextStyle(color: Colors.grey)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _emergencyController,
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  hintText: 'Number',
                                ),
                                style: const TextStyle(color: Colors.grey),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Leave Description
                  CustomTextField(
                    label: 'Leave Description',
                    hint: 'Enter Leave Description',
                    maxLines: 4,
                  ),
                  const SizedBox(height: 16),
                  
                  // Position (Read Only/Dropdown style as per screenshot, commonly auto-filled)
                   _buildCustomDropdown(
                    label: 'Position',
                    value: 'Product Designer', // Pre-filled value
                    hint: '',
                     icon: Icons.work_outline,
                    items: ['Product Designer'],
                    onChanged: (val) {},
                  ),

                  const SizedBox(height: 32),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: viewModel.isLoading ? null : () async {
                         final success = await viewModel.submitLeave({
                           'leave_type_id': _selectedCategory ?? 'Annual Leave',
                           'start_date': '2026-01-25', // Mock dates for now as no DatePicker
                           'end_date': '2026-01-30',
                           'duration': _selectedDuration ?? '5 Days',
                         });
                         
                         if (success && context.mounted) {
                           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Leave Submitted Successfully')));
                           context.pop();
                         }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.primaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: viewModel.isLoading 
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Submit Now', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCustomDropdown({
    required String label,
    required String? value,
    required String hint,
    required IconData icon,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: items.contains(value) ? value : null,
              hint: Row(
                children: [
                   Container(
                     padding: const EdgeInsets.all(4),
                     decoration: BoxDecoration(
                       color: Colors.blue.shade50,
                       borderRadius: BorderRadius.circular(4),
                     ),
                     child: Icon(icon, size: 16, color: Colors.blue), // Theme primary color might be accessible via context if needed, blue used for consistency with screenshot icon bg
                   ),
                   const SizedBox(width: 10),
                   Text(hint, style: const TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.w500)),
                ],
              ),
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down, color: Colors.blue),
              items: items.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Row(
                    children: [
                       Container(
                         padding: const EdgeInsets.all(4),
                         decoration: BoxDecoration(
                           color: Colors.blue.shade50,
                           borderRadius: BorderRadius.circular(4),
                         ),
                         child: Icon(icon, size: 16, color: Colors.blue),
                       ),
                       const SizedBox(width: 10),
                       Text(item, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    ],
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
