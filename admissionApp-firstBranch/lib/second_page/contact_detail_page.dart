import 'package:addmission_app/services/database.dart';
import 'package:addmission_app/styles/app_font_text.dart';
import 'package:addmission_app/styles/read_more.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // For Clipboard functionality
import 'package:call_log/call_log.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'NewFeaturesWidget.dart'; // For launching URLs (calls and messages)

class ContactDetailPage extends StatefulWidget {
  final String contactId;
  final String contactName;
  final String contactNumber;

  const ContactDetailPage(this.contactNumber, {super.key, required this.contactId, required this.contactName});

  @override
  _ContactDetailPageState createState() => _ContactDetailPageState();
}

class _ContactDetailPageState extends State<ContactDetailPage> {
  List<CallLogEntry> callHistory = [];
  final DatabaseMethods databaseMethods = DatabaseMethods();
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
Future<void> fetchAndDisplayCallLogs() async {
  final databaseMethods = DatabaseMethods();

  QuerySnapshot querySnapshot = await FirebaseFirestore.instance.collection('CallLogs').get();
  for (DocumentSnapshot doc in querySnapshot.docs) {
    String contactId = doc.id;
    Map<String, dynamic> callLogData = doc.data() as Map<String, dynamic>;

    if (callLogData.isNotEmpty) {
      print('Contact ID: $contactId');
      print('Call Logs:');
      for (Map<String, dynamic> callLog in callLogData['callLogs']) {
        final timestamp = DateTime.fromMillisecondsSinceEpoch(callLog['timestamp'] as int);
        final formattedTimestamp = DateFormat('MM/dd/yyyy hh:mm a').format(timestamp);
        print('- $formattedTimestamp: ${callLog['number']} (${callLog['callType']}), Duration: ${callLog['duration']}s');
      }
    } else {
      print('No call logs found for contact ID: $contactId');
    }
  }
}
  Future<void> _fetchCallLogs() async {
    var status = await Permission.phone.request();
    if (status.isGranted) {
      Iterable<CallLogEntry> entries = await CallLog.query();
      callHistory = entries.toList();
      callDetails = callHistory.where((element) => element.number == "+91${widget.contactNumber}").toList();
      if(callDetails?.isNotEmpty ?? false){
        userDetails = callDetails![0];
        totalCalls = callDetails!.length;
      }
      isLoading.value = false;

      setState(() {
        _saveCallLogsToFirestore();
      });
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
    print('Error saving call logs to Firestore: $e');
  }
}


Future<void> _fetchCallLogsFromFirestore() async {
  try {
    Map<String, dynamic> callLogs = await databaseMethods.getCallLogs(widget.contactId);
    if (callLogs.isNotEmpty) {
      setState(() {
        callDetails = (callLogs['callLogs'] as List<dynamic>)
            .map((log) => CallLogEntry(
                  number: log['number'],
                  callType: (log['callType'] as int) == 0 ? CallType.incoming : CallType.outgoing,
                  duration: log['duration'],
                  timestamp: log['timestamp'],
                ))
            .toList();
        totalCalls = callDetails!.length;
      });
    }
  } catch (e) {
    print('Error fetching call logs from Firestore: $e');
  }
}

  Future<void> _addNewCallLog() async {
    String contactNumber = '';
    int callType = 0;
    int duration = 0;
    DateTime callTime = DateTime.now();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Add New Call Log'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                onChanged: (value) {
                  contactNumber = value;
                },
                decoration: InputDecoration(labelText: 'Contact Number'),
              ),
              DropdownButton<int>(
                value: callType,
                onChanged: (newValue) {
                  setState(() {
                    callType = newValue!;
                  });
                },
                items: [
                  DropdownMenuItem(value: 0, child: Text('Incoming')),
                  DropdownMenuItem(value: 1, child: Text('Outgoing')),
                ],
              ),
              TextField(
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  duration = int.tryParse(value) ?? 0;
                },
                decoration: InputDecoration(labelText: 'Duration (in seconds)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (contactNumber.isNotEmpty && duration > 0) {
                  CallLogEntry newEntry = CallLogEntry(
                    number: contactNumber,
                    callType: (callType == 0) ? CallType.incoming : CallType.outgoing,
                    duration: duration,
                    timestamp: DateTime.now().millisecondsSinceEpoch,
                  );
                  setState(() {
                    callDetails?.add(newEntry);
                    totalCalls++;
                  });
                   databaseMethods.addCallLogs(widget.contactId, [{
                    'number': contactNumber,
                    'callType': callType,
                    'duration': duration,
                    'timestamp': callTime.millisecondsSinceEpoch,
                    'startTime': DateFormat('hh:mm a').format(callTime),
                    'endTime': DateFormat('hh:mm a').format(callTime.add(Duration(seconds: duration))),
                  }]);
                }
                Navigator.pop(context);
              },
              child: Text('Add'),
            ),
          ],
        );
      },
    );
  }

  String formatDuration(int duration) {
    final minutes = duration ~/ 60;
    final seconds = duration % 60;
    return '${minutes}m ${seconds}s';
  }

  Widget userDetailRow(String heading, String value){
    return Row(
      children: [
        AppFontText().labelMediumText("$heading : ", Colors.black),
        AppFontText().paragraphMediumText(value, Colors.black54),
      ],
    );
  }

  // Function to handle Call Icon tap
  void _makeCall() async {
    final Uri phoneUri = Uri.parse("tel:${widget.contactNumber}");
    if (await canLaunch(phoneUri.toString())) {
      await launch(phoneUri.toString());
    } else {
      throw 'Could not make the call';
    }
  }

  // Function to handle Copy Icon tap
  void _copyNumber() {
    Clipboard.setData(ClipboardData(text: widget.contactNumber));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Number copied to clipboard')));
  }

  // Function to handle Message Icon tap
  void _sendMessage() async {
    final Uri smsUri = Uri.parse("sms:${widget.contactNumber}");
    if (await canLaunch(smsUri.toString())) {
      await launch(smsUri.toString());
    } else {
      throw 'Could not open messaging app';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                    Row(
                      children: [
                        GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: Colors.white)),
                        SizedBox(width: 20),
                        Text('Details', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                      ],
                    ),
                    IconButton(onPressed: _fetchCallLogs, icon: Icon(Icons.refresh, color: Colors.white)),
                  ],
                ),
              ),
              Container(
                margin: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(),
                  borderRadius: BorderRadius.circular(12)
                ),
                width: MediaQuery.sizeOf(context).width,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      userDetailRow("Name", "${userDetails.name}"),
                      userDetailRow("Contact", "${userDetails.number}"),
                      userDetailRow("Total calls", "$totalCalls"),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: _makeCall,
                      child: CircleAvatar(backgroundColor: Colors.black, child: Icon(Icons.call, color: Colors.white)),
                    ),
                    SizedBox(width: 10),
                    GestureDetector(
                      onTap: _copyNumber,
                      child: CircleAvatar(backgroundColor: Colors.black, child: Icon(Icons.copy, color: Colors.white)),
                    ),
                    SizedBox(width: 10),
                    GestureDetector(
                      onTap: _sendMessage,
                      child: CircleAvatar(backgroundColor: Colors.black, child: Icon(Icons.message, color: Colors.white)),
                    ),
                  ],
                ),
              ),

              NewFeaturesWidget(contactName: widget.contactName,), 

              ValueListenableBuilder(
                valueListenable: isLoading,
                builder: (context, value, child) {
                  return value
                      ? Center(child: CircularProgressIndicator())
                      : (callDetails?.isEmpty ?? false)
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text("You do not have this number in your contact"),
                              ],
                            )
                          : Column(
                              children: [
                                Divider(),
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: ElevatedButton(
                                    onPressed: _addNewCallLog,
                                    child: Text('Add New Call Log'),
                                  ),
                                ),
                                Container(
                                  margin: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    border: Border.all(),
                                    borderRadius: BorderRadius.circular(12)
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      children: [
                                        (callDetails?.isEmpty ?? false)
                                            ? const SizedBox()
                                            : ListView.builder(
                                                shrinkWrap: true,
                                                padding: EdgeInsets.zero,
                                                physics: ClampingScrollPhysics(),
                                                itemCount: callDetails?.length ?? 0,
                                                itemBuilder: (context, index) {
                                                   final call = callDetails?[index] ?? CallLogEntry();
                                                   final callDateTime = DateTime.fromMillisecondsSinceEpoch(call.timestamp!);
                                                   final endDateTime = callDateTime.add(Duration(seconds: call.duration ?? 0));
                                                  return ListTile(
                                                    contentPadding: EdgeInsets.zero,
                                                    leading: (call.callType == CallType.incoming)
                                                        ? Icon(Icons.call_received, color: Colors.green)
                                                        : Icon(Icons.call_made, color: Colors.red),
                                                    title: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        AppFontText().paragraphSmallText(
                                                          DateFormat("dd MMMM yyyy, hh:mm a")
                                                              .format(callDateTime),
                                                          Colors.black
                                                        ),
                                                        Row(
                                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                          children: [
                                                            AppFontText().paragraphMediumText(
                                                              '${(call.callType == CallType.incoming) ? 'Incoming' : 'Outgoing'} Call',
                                                              Colors.black54
                                                            ),
                                                            AppFontText().paragraphMediumText(
                                                              formatDuration(call.duration ?? 0),
                                                              Colors.black54
                                                            ),
                                                          ],
                                                        ),
                                                  Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppFontText().paragraphSmallText(
                'Start Time: ${DateFormat('hh:mm a').format(callDateTime)}',
                Colors.black54
              ),
              AppFontText().paragraphSmallText(
                'End Time: ${DateFormat('hh:mm a').format(endDateTime)}',
                Colors.black54
              ),

                                                      ],
                                                    ),
                                                      ],
                                                    ));
                                                },
                                              ),
                                        ReadMoreText(callDetails),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }}