import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart'; // Check path
import '../viewmodel/hr_letter_viewmodel.dart';

class HRLettersView extends StatefulWidget {
  const HRLettersView({super.key});

  @override
  State<HRLettersView> createState() => _HRLettersViewState();
}

class _HRLettersViewState extends State<HRLettersView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = Provider.of<HRLetterViewModel>(context, listen: false);
      viewModel.fetchLetterTypes();
      viewModel.fetchHistory();
    });
  }

  void _showRequestDialog(BuildContext context) {
    final viewModel = Provider.of<HRLetterViewModel>(context, listen: false);
    String? selectedType;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Letter Request'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return DropdownButton<String>(
              isExpanded: true,
              hint: const Text('Select Letter Type'),
              value: selectedType,
              items: viewModel.types.map((type) {
                return DropdownMenuItem(
                  value: type.id,
                  child: Text(type.name),
                );
              }).toList(),
              onChanged: (val) {
                setState(() => selectedType = val);
              },
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (selectedType != null) {
                Navigator.pop(context);
                final success = await viewModel.submitRequest(selectedType!);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(success ? 'Request Submitted' : 'Failed')),
                  );
                }
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HRLetterViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('HR Letters'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => viewModel.fetchHistory(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showRequestDialog(context),
        label: const Text('Request Letter'),
        icon: const Icon(Icons.add),
      ),
      body: viewModel.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: viewModel.history.length,
              itemBuilder: (context, index) {
                final item = viewModel.history[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                      child: Icon(Icons.description, color: Theme.of(context).primaryColor),
                    ),
                    title: Text(item.type, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${item.date} • ${item.status}'),
                    trailing: item.downloadUrl != null
                        ? IconButton(
                            icon: const Icon(Icons.download),
                            onPressed: () {
                              // Handle download
                            },
                          )
                        : const Icon(Icons.access_time, color: Colors.grey),
                  ),
                );
              },
            ),
    );
  }
}
