import 'package:flutter/material.dart';

class MyProjectsForm extends StatefulWidget {
  const MyProjectsForm({Key? key}) : super(key: key);

  @override
  State<MyProjectsForm> createState() => _MyProjectsFormState();
}

class _MyProjectsFormState extends State<MyProjectsForm> {
  String selectedStatus = 'Pending';
  String selectedPriority = 'Free';
  DateTime selectedDateTime = DateTime.now();
  
  final TextEditingController assignController = TextEditingController(text: 'Yukta Patil');
  final TextEditingController accompaniedByController = TextEditingController(text: 'Yukta Patil');
  final TextEditingController monitorController = TextEditingController();
  final TextEditingController deadlineController = TextEditingController();
  final TextEditingController refClientController = TextEditingController();
  final TextEditingController projectDetailsController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'ATECH',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'My Projects Form',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Time Section
            _buildSectionTitle('Date Time'),
            const SizedBox(height: 8),
            _buildTextFieldWithIcon(
              controller: TextEditingController(text: '2 Jun 2025 at 6:59 PM'),
              suffixIcon: Icons.calendar_today,
              readOnly: true,
            ),
            const SizedBox(height: 20),

            // Ref Client Section
            _buildSectionTitle('Ref Client', isRequired: true),
            const SizedBox(height: 8),
            _buildDropdownField(
              value: '',
              items: ['Client 1', 'Client 2', 'Client 3'],
              hint: 'Select Client',
            ),
            const SizedBox(height: 20),

            // Project Details Section
            _buildSectionTitle('Project Details'),
            const SizedBox(height: 8),
            _buildTextFieldMultiline(
              controller: projectDetailsController,
              maxLines: 4,
            ),
            const SizedBox(height: 20),

            // Priority Level Section
            _buildSectionTitle('Priority Level', isRequired: true),
            const SizedBox(height: 8),
            _buildPriorityButtons(),
            const SizedBox(height: 20),

            // Assign Section
            _buildSectionTitle('Assign'),
            const SizedBox(height: 8),
            _buildDropdownField(
              value: 'Yukta Patil',
              items: ['Yukta Patil', 'John Doe', 'Jane Smith'],
            ),
            const SizedBox(height: 20),

            // Accompanied By Section
            _buildSectionTitle('Accompanied By', isRequired: true),
            const SizedBox(height: 8),
            _buildTextFieldWithIcon(
              controller: accompaniedByController,
              suffixIcon: Icons.add,
            ),
            const SizedBox(height: 20),

            // Monitor Section
            _buildSectionTitle('Monitor'),
            const SizedBox(height: 8),
            _buildDropdownField(
              value: '',
              items: ['Monitor 1', 'Monitor 2', 'Monitor 3'],
              hint: 'Select Monitor',
            ),
            const SizedBox(height: 20),

            // Deadline Section
            _buildSectionTitle('Deadline'),
            const SizedBox(height: 8),
            _buildTextFieldWithIcon(
              controller: deadlineController,
              suffixIcon: Icons.calendar_today,
              readOnly: true,
            ),
            const SizedBox(height: 20),

            // Status Section
            _buildSectionTitle('Status'),
            const SizedBox(height: 8),
            _buildStatusButtons(),
            const SizedBox(height: 20),

            // Follow Up Section
            const Text(
              'Follow Up entries that reference this entry in the Ref Projects column',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'New',
                style: TextStyle(
                  color: Colors.blue,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 40),

            // Bottom Buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Handle save functionality
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Save',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, {bool isRequired = false}) {
    return Text(
      title + (isRequired ? '*' : ''),
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: Colors.grey[700],
      ),
    );
  }

  Widget _buildTextFieldWithIcon({
    required TextEditingController controller,
    required IconData suffixIcon,
    bool readOnly = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
      ),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
          suffixIcon: Icon(suffixIcon, color: Colors.grey[600]),
        ),
      ),
    );
  }

  Widget _buildTextFieldMultiline({
    required TextEditingController controller,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: const InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(16),
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String value,
    required List<String> items,
    String? hint,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
      ),
      child: DropdownButtonFormField<String>(
        value: value.isEmpty ? null : value,
        decoration: const InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(16),
        ),
        hint: hint != null ? Text(hint) : null,
        items: items.map((String item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item),
          );
        }).toList(),
        onChanged: (String? newValue) {
          // Handle dropdown change
        },
      ),
    );
  }

  Widget _buildPriorityButtons() {
    final priorities = [
      ['Urgent', 'IMP', 'Today', 'Tomorrow'],
      ['Day Later', 'Later', 'Process', 'Monitor', 'Hold'],
      ['Free']
    ];

    return Column(
      children: priorities.map((row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Row(
            children: row.map((priority) {
              final isSelected = selectedPriority == priority;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedPriority = priority;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: isSelected ? Theme.of(context).colorScheme.primary : Colors.white,
                        border: Border.all(
                          color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey[300]!,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        priority,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey[700],
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStatusButtons() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                selectedStatus = 'Pending';
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: selectedStatus == 'Pending' ? Colors.blue : Colors.white,
                border: Border.all(
                  color: selectedStatus == 'Pending' ? Colors.blue : Colors.grey[300]!,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Pending',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: selectedStatus == 'Pending' ? Colors.white : Colors.grey[700],
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                selectedStatus = 'Done';
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: selectedStatus == 'Done' ? Theme.of(context).colorScheme.primary : Colors.white,
                border: Border.all(
                  color: selectedStatus == 'Done' ? Theme.of(context).colorScheme.primary : Colors.grey[300]!,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Done',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: selectedStatus == 'Done' ? Colors.white : Colors.grey[700],
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}