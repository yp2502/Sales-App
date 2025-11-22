import 'package:addmission_app/services/database.dart';
import 'package:addmission_app/third_page/task_model.dart';
import 'package:addmission_app/third_page/today_task_only_form.dart';
import 'package:flutter/material.dart';
import 'editpage.dart';

class NewFeaturesWidget extends StatefulWidget {
  final String contactName;
  NewFeaturesWidget({required this.contactName});
  @override
  _NewFeaturesWidgetState createState() => _NewFeaturesWidgetState();
}

class _NewFeaturesWidgetState extends State<NewFeaturesWidget> {
  Map<String, dynamic>? savedData;
  final databaseMethods = DatabaseMethods();
  bool isLoading = true;
  List<TaskModel> tasks = [];

  @override
  void initState() {
    super.initState();
    _loadSavedData();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    try {
      setState(() async => tasks = await databaseMethods.fetchTasks(widget.contactName));
    } catch (e) {
      print('Error loading tasks: $e');
    }
  }

  Future<void> _deleteTask(String taskId) async {
    try {
      bool confirm = await showDialog(context: context, builder: (ctx) => AlertDialog(title: Text('Confirm Delete'), content: Text('Are you sure you want to delete this task?'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancel')), TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text('Delete', style: TextStyle(color: Colors.red)))])) ?? false;
      if (confirm) {
        await databaseMethods.deleteTask(widget.contactName, taskId);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Task deleted successfully')));
        _loadTasks();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error deleting task: $e')));
    }
  }

  void _handleAdd() {
    try {
      Navigator.push(context, MaterialPageRoute(builder: (ctx) => TodayTaskOnlyForm(defaultRefClient: '${savedData?['name'] ?? 'Personal'} (Personal)', contactId: widget.contactName))).then((v) { if (v == true) _loadTasks(); });
    } catch (e) {
      print("Error in _handleAdd: $e");
    }
  }

  Future<void> _loadSavedData() async {
    setState(() => isLoading = true);
    try {
      setState(() async {
        savedData = await databaseMethods.fetchStudentDetailById(widget.contactName);
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Widget _buildTaskInfo() => tasks.isEmpty ? Padding(padding: EdgeInsets.all(8), child: Text('No tasks available')) : Container(
    height: 250,
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: tasks.length,
      itemBuilder: (ctx, i) {
        final task = tasks[i];
        return Container(
          width: 300,
          margin: EdgeInsets.only(right: 16),
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Expanded(child: Text('Work Type: ${task.workType}', style: TextStyle(fontWeight: FontWeight.bold))), IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteTask(task.id ?? ''), tooltip: 'Delete Task')]),
                  Expanded(child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(height: 4), Text('Work Details: ${task.workDetails}'), Text('Priority: ${task.priority}'), Text('Follow Up Date: ${task.followUpDate}'), Text('Start Time: ${task.startTime}'), Text('End Time: ${task.endTime}'), Text('Assigned to: ${task.assign}'), Text('Accompanied by: ${task.accompaniedBy}'), Text('Deadline: ${task.deadline}'), Text('Reference: ${task.reference}'), Text('Status: ${task.workStatus}'), if (task.remark.isNotEmpty) Text('Remark: ${task.remark}')]))),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );

  void _handleSave(Map<String, dynamic> formData) async {
    try {
      setState(() => savedData = formData);
    } catch (e) {
      print('Error handling save: $e');
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(padding: EdgeInsets.all(16), child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (ctx) => EditPage(onSave: _handleSave, contactName: widget.contactName))).then((_) => _loadSavedData()), style: ElevatedButton.styleFrom(backgroundColor: Colors.black, shape: CircleBorder(), padding: EdgeInsets.all(16)), child: Icon(Icons.edit, color: Colors.white, size: 24))])),
      if (isLoading) CircularProgressIndicator() else if (savedData != null) ...[
        SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('Name', savedData!['name']),
                _buildInfoRow('Date & Time', savedData!['date_time']),
                _buildInfoRow('Lead Company', savedData!['leadCompany']),
                _buildInfoRow('Contact 1', savedData!['contact']),
                _buildInfoRow('Contact 2', savedData!['contact2']),
                _buildInfoRow('Address', savedData!['address']),
                _buildInfoRow('Email', savedData!['email']),
                _buildInfoRow('Status', savedData!['status']),
                _buildInfoRow('Company', savedData!['company']),
                _buildInfoRow('Lead Source', savedData!['leadSource']),
                _buildInfoRow('Package', savedData!['package']),
                _buildInfoRow('Advisor', savedData!['advisor']),
                _buildInfoRow('Reached By', savedData!['reachedBy']),
                _buildInfoRow('GST', savedData!['gst'].toString()),
                _buildInfoRow('Amount', savedData!['amount']),
                _buildInfoRow('Lead Remark', savedData!['leadRemark']),
                SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Additional Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), ElevatedButton.icon(onPressed: _handleAdd, icon: Icon(Icons.add), label: Text('Add Task'), style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12)))]),
                      SizedBox(height: 16),
                      _buildTaskInfo(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ] else Center(child: Text('No data available')),
    ],
  );

  Widget _buildInfoRow(String label, String value) => Padding(padding: EdgeInsets.only(bottom: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 120, child: Text('$label:', style: TextStyle(fontWeight: FontWeight.bold))), Expanded(child: Text(value.isEmpty ? 'Not specified' : value))]));
}