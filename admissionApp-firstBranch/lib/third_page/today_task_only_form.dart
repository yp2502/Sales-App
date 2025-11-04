
import 'package:addmission_app/services/database.dart';
import 'package:addmission_app/third_page/task_model.dart';
import 'package:flutter/material.dart';

class TodayTaskOnlyForm extends StatefulWidget {
  final String defaultRefClient;
  final String contactId; 

  const TodayTaskOnlyForm({
    Key? key, 
    this.defaultRefClient = 'Personal',
    required this.contactId, 
  }) : super(key: key);

  @override
  State<TodayTaskOnlyForm> createState() => _TodayTaskOnlyFormState();
}

class _TodayTaskOnlyFormState extends State<TodayTaskOnlyForm> {
  DateTime? followUpDate;
  DateTime? remindLaterDate;
  TimeOfDay? startTime;
  TimeOfDay? endTime;
  DateTime? deadlineDate;
  bool isWorkStatusPending = true;
  String priority = 'Free';
  late String refClient;
  final TextEditingController workDetailsController = TextEditingController();
  final TextEditingController remarkController = TextEditingController();
  final DatabaseMethods databaseMethods = DatabaseMethods();
  @override
  void initState() {
    super.initState();
    refClient = widget.defaultRefClient; // Initialize with the passed value
  }
  // Dropdown selections
  String workType = 'Work';
  String assign = 'John Doe';
  String accompaniedBy = 'None';
  String reference = 'None';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Today Task Only Form',
          style: TextStyle(
            fontSize: 18,
            color: Colors.white,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDateField(
              'Follow Up Date & Time*',
              followUpDate ?? DateTime.now(),
              (date) => setState(() => followUpDate = date),
            ),
            const SizedBox(height: 16),
            _buildCustomDropdownField(
              'Ref Client*',
              refClient,
              ['Personal (Personal)', 'Business', 'Other'],
              (value) => setState(() => refClient = value),
            ),
            const SizedBox(height: 16),
            _buildCustomDropdownField(
              'Work Type*',
              workType,
              ['Work', 'Meeting', 'Call', 'Other'],
              (value) => setState(() => workType = value),
            ),
            const SizedBox(height: 16),
            _buildTextField('Work Details*'),
            const SizedBox(height: 16),
            _buildPrioritySection(),
            const SizedBox(height: 16),
            _buildDateField(
              'Remind Later',
              remindLaterDate ?? DateTime.now(),
              (date) => setState(() => remindLaterDate = date),
            ),
            const SizedBox(height: 16),
            _buildTimeField(),
            const SizedBox(height: 16),
            _buildEndTimeField(),
            const SizedBox(height: 16),
            _buildCustomDropdownField(
              'Assign',
              assign,
              ['John Doe', 'Jane Smith', 'Mike Johnson', 'Sarah Williams'],
              (value) => setState(() => assign = value),
            ),
            const SizedBox(height: 16),
            _buildCustomDropdownField(
              'Accompanied by',
              accompaniedBy,
              ['None', 'John Doe', 'Jane Smith', 'Mike Johnson', 'Sarah Williams'],
              (value) => setState(() => accompaniedBy = value),
            ),
            const SizedBox(height: 16),
            _buildDateField(
              'Deadline',
              deadlineDate ?? DateTime.now(),
              (date) => setState(() => deadlineDate = date),
            ),
            const SizedBox(height: 16),
            _buildCustomDropdownField(
              'Reference',
              reference,
              ['None', 'Project A', 'Project B', 'Project C', 'Other'],
              (value) => setState(() => reference = value),
            ),
            const SizedBox(height: 16),
            _buildWorkStatusSection(),
            const SizedBox(height: 16),
            _buildTextField('Remark'),
            const SizedBox(height: 24),
            _buildBottomButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildDateField(String label, DateTime initialDate, Function(DateTime) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final DateTime? picked = await showDatePicker(
              context: context,
              initialDate: initialDate,
              firstDate: DateTime(2024),
              lastDate: DateTime(2026),
            );
            if (picked != null) onChanged(picked);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${initialDate.day} ${_getMonth(initialDate.month)} ${initialDate.year}',
                  style: const TextStyle(fontSize: 16),
                ),
                const Icon(Icons.calendar_today),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomDropdownField(
    String label,
    String value,
    List<String> items,
    Function(String) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            _showCustomDropdown(items, value, onChanged);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(value, style: const TextStyle(fontSize: 16)),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showCustomDropdown(List<String> items, String currentValue, Function(String) onChanged) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        String tempValue = currentValue;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ListTile(
                    leading: Icon(
                      tempValue == item ? Icons.circle : Icons.circle_outlined,
                      color: Colors.black,
                    ),
                    title: Text(item),
                    onTap: () {
                      setState(() => tempValue = item);
                    },
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: () {
                    setState(() => tempValue = '');
                    Navigator.pop(context);
                  },
                  child: const Text('Clear'),
                ),
                TextButton(
                  onPressed: () {
                    onChanged(tempValue);
                    Navigator.pop(context);
                  },
                  child: const Text('Done'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildTextField(String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        TextField(
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
      ],
    );
  }

  Widget _buildPrioritySection() {
    final priorities = [
      'Urgent', 'IMP', 'Today', 'Tomorrow',
      'Day Later', 'Later', 'Process', 'Hold', 'Free'
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Priority Level',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: priorities.map((String value) {
            final isSelected = priority == value;
            return InkWell(
              onTap: () => setState(() => priority = value),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.blue : Colors.transparent,
                  border: Border.all(color: isSelected ? Colors.blue : Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  value,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTimeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Start Time',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final TimeOfDay? picked = await showTimePicker(
              context: context,
              initialTime: startTime ?? TimeOfDay.now(),
            );
            if (picked != null) {
              setState(() => startTime = picked);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  startTime?.format(context) ?? '12:25 AM',
                  style: const TextStyle(fontSize: 16),
                ),
                const Icon(Icons.access_time),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEndTimeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'End Time',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final TimeOfDay? picked = await showTimePicker(
              context: context,
              initialTime: endTime ?? TimeOfDay.now(),
            );
            if (picked != null) {
              setState(() => endTime = picked);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  endTime?.format(context) ?? '12:25 AM',
                  style: const TextStyle(fontSize: 16),
                ),
                const Icon(Icons.access_time),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWorkStatusSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Work Status',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () => setState(() => isWorkStatusPending = true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isWorkStatusPending ? Colors.blue : Colors.grey.shade200,
                  foregroundColor: isWorkStatusPending ? Colors.white : Colors.black,
                ),
                child: const Text('Pending'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () => setState(() => isWorkStatusPending = false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: !isWorkStatusPending ? Colors.blue : Colors.grey.shade200,
                  foregroundColor: !isWorkStatusPending ? Colors.white : Colors.black,
                ),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _saveTask() async {
    try {
      final taskData = TaskModel(
        followUpDate: '${followUpDate?.day} ${_getMonth(followUpDate?.month ?? 1)} ${followUpDate?.year}',
        refClient: refClient,
        workType: workType,
        workDetails: workDetailsController.text,
        priority: priority,
        remindLater: '${remindLaterDate?.day} ${_getMonth(remindLaterDate?.month ?? 1)} ${remindLaterDate?.year}',
        startTime: startTime?.format(context) ?? '',
        endTime: endTime?.format(context) ?? '',
        assign: assign,
        accompaniedBy: accompaniedBy,
        deadline: '${deadlineDate?.day} ${_getMonth(deadlineDate?.month ?? 1)} ${deadlineDate?.year}',
        reference: reference,
        workStatus: isWorkStatusPending ? 'Pending' : 'Done',
        remark: remarkController.text,
      ).toMap();

      await databaseMethods.saveTask(widget.contactId, taskData);
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving task: $e')),
      );
    }
  }

  // Update the bottom buttons widget
  Widget _buildBottomButtons() {
    return Row(
      children: [
        Expanded(
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _saveTask,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Save'),
          ),
        ),
      ],
    );
  }
}
  String _getMonth(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
