import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/common_widgets.dart';

class PersonalDataView extends StatelessWidget {
  const PersonalDataView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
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
                  child: _buildFormField('First Name', 'Hashem'),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildFormField('Last Name', 'Hany'),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            _buildDropdownField('Date of Birth', '14 - Nov - 1999'),
            const SizedBox(height: 16),
            _buildDropdownField('Gender', 'Male'),
             const SizedBox(height: 16),
             
             // Position Field (Special Style)
             Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 const Text('Position', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
                 const SizedBox(height: 8),
                 Container(
                   decoration: BoxDecoration(
                     border: Border.all(color: Colors.grey.shade300),
                     borderRadius: BorderRadius.circular(12),
                   ),
                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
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
                       const Expanded(
                         child: Text('Junior Full Stack Developer', style: TextStyle(fontSize: 14)),
                       ),
                       const Icon(Icons.keyboard_arrow_down, color: Colors.blue),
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
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Update', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
             border: Border.all(color: Colors.grey.shade300),
             borderRadius: BorderRadius.circular(12),
          ),
          child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ),
      ],
    );
  }
  
  Widget _buildDropdownField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
           decoration: BoxDecoration(
             border: Border.all(color: Colors.grey.shade300),
             borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
              const Icon(Icons.keyboard_arrow_down, color: Colors.blue, size: 20),
            ],
          ),
        ),
      ],
    );
  }
}
