import 'package:addmission_app/services/database.dart';
import 'package:addmission_app/styles/app_font_text.dart';
import 'package:addmission_app/styles/read_more.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:call_log/call_log.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'NewFeaturesWidget.dart';

class ContactDetailPage extends StatefulWidget {
  final String contactId, contactName, contactNumber;
  const ContactDetailPage(this.contactNumber, {super.key, required this.contactId, required this.contactName});
  @override
  _ContactDetailPageState createState() => _ContactDetailPageState();
}

class _ContactDetailPageState extends State<ContactDetailPage> {
  List<CallLogEntry> callHistory = [];
  final databaseMethods = DatabaseMethods();
  List<CallLogEntry>? callDetails;
  ValueNotifier<bool> isLoading = ValueNotifier(true);
  CallLogEntry userDetails = CallLogEntry();
  int totalCalls = 0;

  @override
  void initState() {
    super.initState();
    _fetchCallLogs();
    _fetchCallLogsFromFirestore();
  }

  Future<void> _fetchCallLogs() async {
    var status = await Permission.phone.request();
    if (status.isGranted) {
      Iterable<CallLogEntry> entries = await CallLog.query();
      callHistory = entries.toList();
      callDetails = callHistory.where((e) => e.number == "+91${widget.contactNumber}").toList();
      if (callDetails?.isNotEmpty ?? false) {
        userDetails = callDetails![0];
        totalCalls = callDetails!.length;
      }
      isLoading.value = false;
      setState(() => _saveCallLogsToFirestore());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Permission to access call logs denied')));
    }
  }

  Future<void> _saveCallLogsToFirestore() async {
    try {
      if (callDetails != null && callDetails!.isNotEmpty) {
        await databaseMethods.addCallLogs(widget.contactId, callDetails!.map((call) => {
          'duration': call.duration,
          'endTime': DateFormat('hh:mm a').format(DateTime.fromMillisecondsSinceEpoch(call.timestamp!).add(Duration(seconds: call.duration ?? 0))),
          'number': call.number,
          'startTime': DateFormat('hh:mm a').format(DateTime.fromMillisecondsSinceEpoch(call.timestamp!)),
          'callType': call.callType!.index,
          'timestamp': call.timestamp,
        }).toList());
      }
    } catch (e) {
      print('Error saving call logs: $e');
    }
  }

  Future<void> _fetchCallLogsFromFirestore() async {
    try {
      Map<String, dynamic> callLogs = await databaseMethods.getCallLogs(widget.contactId);
      if (callLogs.isNotEmpty) {
        setState(() {
          callDetails = (callLogs['callLogs'] as List<dynamic>).map((log) => CallLogEntry(number: log['number'], callType: (log['callType'] as int) == 0 ? CallType.incoming : CallType.outgoing, duration: log['duration'], timestamp: log['timestamp'])).toList();
          totalCalls = callDetails!.length;
        });
      }
    } catch (e) {
      print('Error fetching call logs: $e');
    }
  }

  Future<void> _addNewCallLog() async {
    String contactNumber = '';
    int callType = 0, duration = 0;
    DateTime callTime = DateTime.now();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('Add New Call Log'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(onChanged: (v) => contactNumber = v, decoration: InputDecoration(labelText: 'Contact Number')),
              DropdownButton<int>(value: callType, onChanged: (v) => setState(() => callType = v!), items: [DropdownMenuItem(value: 0, child: Text('Incoming')), DropdownMenuItem(value: 1, child: Text('Outgoing'))]),
              TextField(keyboardType: TextInputType.number, onChanged: (v) => duration = int.tryParse(v) ?? 0, decoration: InputDecoration(labelText: 'Duration (in seconds)')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel')),
            TextButton(
              onPressed: () {
                if (contactNumber.isNotEmpty && duration > 0) {
                  CallLogEntry newEntry = CallLogEntry(number: contactNumber, callType: callType == 0 ? CallType.incoming : CallType.outgoing, duration: duration, timestamp: DateTime.now().millisecondsSinceEpoch);
                  this.setState(() {
                    callDetails?.add(newEntry);
                    totalCalls++;
                  });
                  databaseMethods.addCallLogs(widget.contactId, [{'number': contactNumber, 'callType': callType, 'duration': duration, 'timestamp': callTime.millisecondsSinceEpoch, 'startTime': DateFormat('hh:mm a').format(callTime), 'endTime': DateFormat('hh:mm a').format(callTime.add(Duration(seconds: duration)))}]);
                }
                Navigator.pop(ctx);
              },
              child: Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  String formatDuration(int d) => '${d ~/ 60}m ${d % 60}s';

  Widget userDetailRow(String h, String v) => Row(children: [AppFontText().labelMediumText("$h : ", Colors.black), AppFontText().paragraphMediumText(v, Colors.black54)]);

  void _makeCall() async {
    final uri = Uri.parse("tel:${widget.contactNumber}");
    if (await canLaunch(uri.toString())) await launch(uri.toString());
  }

  void _copyNumber() {
    Clipboard.setData(ClipboardData(text: widget.contactNumber));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Number copied')));
  }

  void _sendMessage() async {
    final uri = Uri.parse("sms:${widget.contactNumber}");
    if (await canLaunch(uri.toString())) await launch(uri.toString());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.vertical(bottom: Radius.circular(10))),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(children: [GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: Colors.white)), SizedBox(width: 20), Text('Details', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white))]),
                  IconButton(onPressed: _fetchCallLogs, icon: Icon(Icons.refresh, color: Colors.white)),
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.all(16),
              decoration: BoxDecoration(border: Border.all(), borderRadius: BorderRadius.circular(12)),
              width: MediaQuery.sizeOf(context).width,
              child: Padding(padding: EdgeInsets.all(24), child: Column(children: [userDetailRow("Name", "${userDetails.name}"), userDetailRow("Contact", "${userDetails.number}"), userDetailRow("Total calls", "$totalCalls")])),
            ),
            Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  GestureDetector(onTap: _makeCall, child: CircleAvatar(backgroundColor: Colors.black, child: Icon(Icons.call, color: Colors.white))),
                  SizedBox(width: 10),
                  GestureDetector(onTap: _copyNumber, child: CircleAvatar(backgroundColor: Colors.black, child: Icon(Icons.copy, color: Colors.white))),
                  SizedBox(width: 10),
                  GestureDetector(onTap: _sendMessage, child: CircleAvatar(backgroundColor: Colors.black, child: Icon(Icons.message, color: Colors.white))),
                ],
              ),
            ),
            NewFeaturesWidget(contactName: widget.contactName),
            ValueListenableBuilder(
              valueListenable: isLoading,
              builder: (context, value, child) => value
                ? Center(child: CircularProgressIndicator())
                : (callDetails?.isEmpty ?? false)
                  ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text("You do not have this number in your contact")])
                  : Column(
                    children: [
                      Divider(),
                      Padding(padding: EdgeInsets.all(16), child: ElevatedButton(onPressed: _addNewCallLog, child: Text('Add New Call Log'))),
                      Container(
                        margin: EdgeInsets.all(16),
                        decoration: BoxDecoration(border: Border.all(), borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            children: [
                              (callDetails?.isEmpty ?? false) ? SizedBox() : ListView.builder(
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                physics: ClampingScrollPhysics(),
                                itemCount: callDetails?.length ?? 0,
                                itemBuilder: (context, i) {
                                  final call = callDetails?[i] ?? CallLogEntry();
                                  final callDateTime = DateTime.fromMillisecondsSinceEpoch(call.timestamp!);
                                  final endDateTime = callDateTime.add(Duration(seconds: call.duration ?? 0));
                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: call.callType == CallType.incoming ? Icon(Icons.call_received, color: Colors.green) : Icon(Icons.call_made, color: Colors.red),
                                    title: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        AppFontText().paragraphSmallText(DateFormat("dd MMMM yyyy, hh:mm a").format(callDateTime), Colors.black),
                                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [AppFontText().paragraphMediumText('${call.callType == CallType.incoming ? 'Incoming' : 'Outgoing'} Call', Colors.black54), AppFontText().paragraphMediumText(formatDuration(call.duration ?? 0), Colors.black54)]),
                                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [AppFontText().paragraphSmallText('Start Time: ${DateFormat('hh:mm a').format(callDateTime)}', Colors.black54), AppFontText().paragraphSmallText('End Time: ${DateFormat('hh:mm a').format(endDateTime)}', Colors.black54)]),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              ReadMoreText(callDetails),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
            ),
          ],
        ),
      ),
    ),
  );
}