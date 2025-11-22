import 'package:addmission_app/services/database.dart';
import 'package:addmission_app/third_page/task_model.dart';
import 'package:flutter/material.dart';

class TodayTaskOnlyForm extends StatefulWidget {
  final String defaultRefClient, contactId;
  const TodayTaskOnlyForm({Key? key, this.defaultRefClient = 'Personal', required this.contactId}) : super(key: key);
  @override
  State<TodayTaskOnlyForm> createState() => _TodayTaskOnlyFormState();
}

class _TodayTaskOnlyFormState extends State<TodayTaskOnlyForm> {
  DateTime? followUpDate, remindLaterDate, deadlineDate;
  TimeOfDay? startTime, endTime;
  bool isWorkStatusPending = true;
  String priority = 'Free', workType = 'Work', assign = 'John Doe', accompaniedBy = 'None', reference = 'None';
  late String refClient;
  final workDetailsController = TextEditingController(), remarkController = TextEditingController();
  final databaseMethods = DatabaseMethods();

  @override
  void initState() {
    super.initState();
    refClient = widget.defaultRefClient;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(backgroundColor: Colors.black, leading: IconButton(icon: Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)), title: Text('Today Task Only Form', style: TextStyle(fontSize: 18, color: Colors.white))),
    body: SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDateField('Follow Up Date & Time*', followUpDate ?? DateTime.now(), (d) => setState(() => followUpDate = d)),
          SizedBox(height: 16),
          _buildDropdown('Ref Client*', refClient, ['Personal (Personal)', 'Business', 'Other'], (v) => setState(() => refClient = v)),
          SizedBox(height: 16),
          _buildDropdown('Work Type*', workType, ['Work', 'Meeting', 'Call', 'Other'], (v) => setState(() => workType = v)),
          SizedBox(height: 16),
          _buildTextField('Work Details*', workDetailsController),
          SizedBox(height: 16),
          _buildPrioritySection(),
          SizedBox(height: 16),
          _buildDateField('Remind Later', remindLaterDate ?? DateTime.now(), (d) => setState(() => remindLaterDate = d)),
          SizedBox(height: 16),
          _buildTimeField('Start Time', startTime, (t) => setState(() => startTime = t)),
          SizedBox(height: 16),
          _buildTimeField('End Time', endTime, (t) => setState(() => endTime = t)),
          SizedBox(height: 16),
          _buildDropdown('Assign', assign, ['John Doe', 'Jane Smith', 'Mike Johnson', 'Sarah Williams'], (v) => setState(() => assign = v)),
          SizedBox(height: 16),
          _buildDropdown('Accompanied by', accompaniedBy, ['None', 'John Doe', 'Jane Smith', 'Mike Johnson', 'Sarah Williams'], (v) => setState(() => accompaniedBy = v)),
          SizedBox(height: 16),
          _buildDateField('Deadline', deadlineDate ?? DateTime.now(), (d) => setState(() => deadlineDate = d)),
          SizedBox(height: 16),
          _buildDropdown('Reference', reference, ['None', 'Project A', 'Project B', 'Project C', 'Other'], (v) => setState(() => reference = v)),
          SizedBox(height: 16),
          _buildWorkStatusSection(),
          SizedBox(height: 16),
          _buildTextField('Remark', remarkController),
          SizedBox(height: 24),
          Row(children: [Expanded(child: TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel'))), SizedBox(width: 16), Expanded(child: ElevatedButton(onPressed: _saveTask, style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white), child: Text('Save')))]),
        ],
      ),
    ),
  );

  Widget _buildDateField(String label, DateTime date, Function(DateTime) onChange) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      SizedBox(height: 8),
      InkWell(
        onTap: () async {
          final picked = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2024), lastDate: DateTime(2026));
          if (picked != null) onChange(picked);
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('${date.day} ${_getMonth(date.month)} ${date.year}', style: TextStyle(fontSize: 16)), Icon(Icons.calendar_today)]),
        ),
      ),
    ],
  );

  Widget _buildDropdown(String label, String value, List<String> items, Function(String) onChange) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      SizedBox(height: 8),
      GestureDetector(
        onTap: () => showModalBottomSheet(
          context: context,
          builder: (ctx) {
            String temp = value;
            return StatefulBuilder(builder: (ctx, setState) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(child: ListView.builder(itemCount: items.length, itemBuilder: (c, i) => ListTile(leading: Icon(temp == items[i] ? Icons.circle : Icons.circle_outlined, color: Colors.black), title: Text(items[i]), onTap: () => setState(() => temp = items[i])))),
                Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [TextButton(onPressed: () { setState(() => temp = ''); Navigator.pop(ctx); }, child: Text('Clear')), TextButton(onPressed: () { onChange(temp); Navigator.pop(ctx); }, child: Text('Done'))]),
              ],
            ));
          },
        ),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(value, style: TextStyle(fontSize: 16)), Icon(Icons.arrow_drop_down)]),
        ),
      ),
    ],
  );

  Widget _buildTextField(String label, TextEditingController controller) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      SizedBox(height: 8),
      TextField(controller: controller, decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: Colors.grey.shade300)), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10))),
    ],
  );

  Widget _buildPrioritySection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Priority Level', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: ['Urgent', 'IMP', 'Today', 'Tomorrow', 'Day Later', 'Later', 'Process', 'Hold', 'Free'].map((v) => InkWell(onTap: () => setState(() => priority = v), child: Container(padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8), decoration: BoxDecoration(color: priority == v ? Colors.blue : Colors.transparent, border: Border.all(color: priority == v ? Colors.blue : Colors.grey.shade300), borderRadius: BorderRadius.circular(4)), child: Text(v, style: TextStyle(color: priority == v ? Colors.white : Colors.black))))).toList()),
    ],
  );

  Widget _buildTimeField(String label, TimeOfDay? time, Function(TimeOfDay) onChange) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      SizedBox(height: 8),
      InkWell(
        onTap: () async {
          final picked = await showTimePicker(context: context, initialTime: time ?? TimeOfDay.now());
          if (picked != null) onChange(picked);
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(time?.format(context) ?? '12:25 AM', style: TextStyle(fontSize: 16)), Icon(Icons.access_time)]),
        ),
      ),
    ],
  );

  Widget _buildWorkStatusSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Work Status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      SizedBox(height: 8),
      Row(children: [Expanded(child: ElevatedButton(onPressed: () => setState(() => isWorkStatusPending = true), style: ElevatedButton.styleFrom(backgroundColor: isWorkStatusPending ? Colors.blue : Colors.grey.shade200, foregroundColor: isWorkStatusPending ? Colors.white : Colors.black), child: Text('Pending'))), SizedBox(width: 16), Expanded(child: ElevatedButton(onPressed: () => setState(() => isWorkStatusPending = false), style: ElevatedButton.styleFrom(backgroundColor: !isWorkStatusPending ? Colors.blue : Colors.grey.shade200, foregroundColor: !isWorkStatusPending ? Colors.white : Colors.black), child: Text('Done')))]),
    ],
  );

  void _saveTask() async {
    try {
      final taskData = TaskModel(followUpDate: '${followUpDate?.day} ${_getMonth(followUpDate?.month ?? 1)} ${followUpDate?.year}', refClient: refClient, workType: workType, workDetails: workDetailsController.text, priority: priority, remindLater: '${remindLaterDate?.day} ${_getMonth(remindLaterDate?.month ?? 1)} ${remindLaterDate?.year}', startTime: startTime?.format(context) ?? '', endTime: endTime?.format(context) ?? '', assign: assign, accompaniedBy: accompaniedBy, deadline: '${deadlineDate?.day} ${_getMonth(deadlineDate?.month ?? 1)} ${deadlineDate?.year}', reference: reference, workStatus: isWorkStatusPending ? 'Pending' : 'Done', remark: remarkController.text).toMap();
      await databaseMethods.saveTask(widget.contactId, taskData);
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error saving task: $e')));
    }
  }

  String _getMonth(int month) => ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][month - 1];
}