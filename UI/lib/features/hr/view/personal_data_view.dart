import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../viewmodel/profile_viewmodel.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/api/api_service.dart';

class PersonalDataView extends StatefulWidget {
  const PersonalDataView({super.key});

  @override
  State<PersonalDataView> createState() => _PersonalDataViewState();
}

class _PersonalDataViewState extends State<PersonalDataView> {
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _dobController;
  late TextEditingController _genderController;
  late TextEditingController _positionController; // Read-only

  @override
  void initState() {
    super.initState();
    final employee = context.read<ProfileViewModel>().employee;
    final nameParts = (employee?.name ?? '').split(' ');
    final firstName = nameParts.isNotEmpty ? nameParts.first : '';
    final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

    _firstNameController = TextEditingController(text: firstName);
    _lastNameController = TextEditingController(text: lastName);
    _dobController = TextEditingController(text: employee?.dob ?? '14 - Nov - 1999');
    _genderController = TextEditingController(text: employee?.gender ?? 'Male');
    _positionController = TextEditingController(text: employee?.position ?? '');
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _dobController.dispose();
    _genderController.dispose();
    _positionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewModel = context.watch<ProfileViewModel>();
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('My Profile', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold)),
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
              'My Personal Data',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
             const Text(
              'Details about my personal data',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            
            const SizedBox(height: 24),

            // Profile Picture
            Center(
              child: Column(
                children: [
                  Stack(
                     alignment: Alignment.topRight,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                         decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.blue.shade50,
                          child: Icon(Icons.person, size: 40, color: Colors.blue.shade200),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: theme.primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.refresh, color: Colors.white, size: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('Upload Photo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 4),
                  const Text(
                    'Format should be in .jpeg, .png. at least\n800x800px and less than 5MB',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 10),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Name Row
            Row(
              children: [
                Expanded(
                  child: _buildFormField('First Name', _firstNameController),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildFormField('Last Name', _lastNameController),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            _buildFormField('Date of Birth', _dobController),
            const SizedBox(height: 16),
            _buildFormField('Gender', _genderController),
             const SizedBox(height: 16),
             
             // Position Field (Read Only)
             Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 const Text('Position', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
                 const SizedBox(height: 8),
                 Container(
                   decoration: BoxDecoration(
                     border: Border.all(color: Colors.grey.shade300),
                     borderRadius: BorderRadius.circular(12),
                     color: Colors.grey.shade50,
                   ),
                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                   child: Row(
                     children: [
                       Container(
                         padding: const EdgeInsets.all(4),
                         decoration: BoxDecoration(
                           color: Colors.blue.shade50,
                           borderRadius: BorderRadius.circular(4),
                         ),
                         child: Icon(Icons.work_outline, size: 16, color: theme.primaryColor),
                       ),
                       const SizedBox(width: 12),
                       Expanded(
                         child: Text(_positionController.text, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                       ),
                       const Icon(Icons.lock_outline, color: Colors.grey, size: 16),
                     ],
                   ),
                 )
              ],
             ),

            const SizedBox(height: 40),

            // Update Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: viewModel.isLoading ? null : () => _updateProfile(viewModel),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: viewModel.isLoading 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Update', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          style: const TextStyle(fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
               borderRadius: BorderRadius.circular(12),
               borderSide: BorderSide(color: Colors.grey.shade300),
            ),
             enabledBorder: OutlineInputBorder(
               borderRadius: BorderRadius.circular(12),
               borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _updateProfile(ProfileViewModel viewModel) async {
    final updatedData = {
      'name': '${_firstNameController.text} ${_lastNameController.text}'.trim(),
      'dob': _dobController.text,
      'gender': _genderController.text,
    };

    final success = await viewModel.updateProfile(updatedData);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Personal data updated successfully' : 'Failed to update profile'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }
}
