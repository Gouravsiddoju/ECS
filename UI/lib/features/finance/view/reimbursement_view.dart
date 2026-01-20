import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../viewmodel/finance_viewmodel.dart';
import '../../../core/api/api_service.dart';
import '../../../core/config/app_config.dart';

class ReimbursementView extends StatelessWidget {
  const ReimbursementView({super.key});

  @override
  Widget build(BuildContext context) {
    final config = AppConfigProvider.of(context);
    
    return ChangeNotifierProvider(
      create: (_) => FinanceViewModel(apiService: ApiService(config!)),
      child: const _ReimbursementViewContent(),
    );
  }
}

class _ReimbursementViewContent extends StatefulWidget {
  const _ReimbursementViewContent();

  @override
  State<_ReimbursementViewContent> createState() => _ReimbursementViewContentState();
}

class _ReimbursementViewContentState extends State<_ReimbursementViewContent> {
  final _amountController = TextEditingController();
  String? _selectedCategory;
  DateTime? _selectedDate;
  XFile? _receiptImage;
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewModel = context.watch<FinanceViewModel>();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('New Expense Claim'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Expense Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 20),
            
            // Amount
            CustomTextField(
              label: 'Amount (AED)',
              controller: _amountController,
              keyboardType: TextInputType.number,
              hint: '0.00',
            ),
            const SizedBox(height: 16),
            
            // Category Dropdown
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Category'),
              value: _selectedCategory,
              items: ['Travel', 'Client Meal', 'Office Supplies', 'Training', 'Other']
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedCategory = val),
            ),
            const SizedBox(height: 16),
            
            // Date Picker
            InkWell(
              onTap: () => _pickDate(context),
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Expense Date', suffixIcon: Icon(Icons.calendar_today)),
                child: Text(
                  _selectedDate != null ? _selectedDate.toString().split(' ')[0] : 'Select Date',
                  style: TextStyle(color: _selectedDate != null ? Colors.black : Colors.grey),
                ),
              ),
            ),
             const SizedBox(height: 24),
             
             // Receipt Upload
             const Text('Receipt', style: TextStyle(fontWeight: FontWeight.bold)),
             const SizedBox(height: 8),
             
             InkWell(
               onTap: () => _showImageSrouceDialog(context),
               child: Container(
                 height: 150,
                 decoration: BoxDecoration(
                   color: Colors.white,
                   border: Border.all(color: Colors.grey.withOpacity(0.5)),
                   borderRadius: BorderRadius.circular(12),
                 ),
                 alignment: Alignment.center,
                 child: _receiptImage != null
                     ? Image.file(File(_receiptImage!.path), fit: BoxFit.cover)
                     : Column(
                         mainAxisAlignment: MainAxisAlignment.center,
                         children: [
                           Icon(Icons.camera_alt, size: 40, color: theme.primaryColor),
                           const SizedBox(height: 8),
                           const Text('Tap to upload receipt'),
                         ],
                       ),
               ),
             ),
             
             const SizedBox(height: 32),
             
             CustomButton(
               text: 'Submit Claim',
               isLoading: viewModel.isLoading,
               onPressed: _isValid() ? () => _submit(context, viewModel) : null,
             )
          ],
        ),
      ),
    );
  }

  bool _isValid() {
    return _amountController.text.isNotEmpty && _selectedCategory != null && _selectedDate != null && _receiptImage != null;
  }

  Future<void> _submit(BuildContext context, FinanceViewModel vm) async {
    final success = await vm.submitExpense(
      amount: _amountController.text,
      date: _selectedDate.toString(),
      type: _selectedCategory!,
      receipt: _receiptImage,
    );
    
    if (success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Expense Submitted Successfully')));
      context.pop();
    }
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _showImageSrouceDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        height: 160,
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final file = await _picker.pickImage(source: source, imageQuality: 50); // Compression
    if (file != null) setState(() => _receiptImage = file);
  }
}
