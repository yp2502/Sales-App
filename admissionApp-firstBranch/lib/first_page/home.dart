import 'package:addmission_app/second_page/contact_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:addmission_app/services/database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:addmission_app/theme/app_theme.dart';
import 'dart:async';

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with WidgetsBindingObserver {
  String selectedLeadType = 'LA All';
  final namecontroller = TextEditingController();
  final emailcontroller = TextEditingController();
  final addresscontroller = TextEditingController();
  final contactcontroller = TextEditingController();
  final datetimecontroller = TextEditingController();
  final countryController = TextEditingController();
  final stateController = TextEditingController();
  final cityController = TextEditingController();
  Stream? StudentStream;
  Set<String> expandedItems = {};
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    getontheload();
    
    Timer.periodic(Duration(seconds: 30), (timer) {
      if (mounted) {
        print("Auto-refreshing data...");
        getontheload();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      print("App resumed, refreshing data...");
      getontheload();
    }
  }

  void refreshData() {
    print("Manual refresh triggered");
    getontheload();
  }

  getontheload() async {
    setState(() {
      isLoading = true;
    });
    
    try {
      print("Loading student data for: $selectedLeadType");
      
      // Apply filtering based on selected lead type
      Query query = FirebaseFirestore.instance.collection("students");
      
      switch (selectedLeadType) {
        case 'LA CP':
          query = query.where('leadType', isEqualTo: 'CP');
          break;
        case 'LA Ref':
          query = query.where('leadType', isEqualTo: 'RP');
          break;
        case 'LA Inv':
          query = query.where('leadType', isEqualTo: 'Investor');
          break;
        case 'Advisor':
          query = query.where('leadType', isEqualTo: 'Influencer');
          break;
        case 'LA Date':
          // Will be sorted by date - no filter needed
          break;
        case 'LA My':
          // Filter by current user - you'll need to add userId field
          // query = query.where('createdBy', isEqualTo: currentUserId);
          break;
        case 'LA All':
        case 'All Leads':
        default:
          // No filter - show all
          break;
      }
      
      // Order by date
      query = query.orderBy('createdAt', descending: true);
      
      StudentStream = query.snapshots();
      
      print("Data stream initialized successfully");
      
    } catch (e) {
      print("Error loading data: $e");
      
      try {
        StudentStream = await DatabaseMethods().getStudentDetails();
        print("Fallback to DatabaseMethods successful");
      } catch (e2) {
        print("Fallback also failed: $e2");
        StudentStream = Stream.fromIterable([]);
      }
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    [namecontroller, emailcontroller, addresscontroller, contactcontroller, 
     datetimecontroller, countryController, stateController, cityController]
        .forEach((controller) => controller.dispose());
    super.dispose();
  }

  // Get counts for each category
  Future<Map<String, int>> getLeadCounts() async {
    try {
      final allLeads = await FirebaseFirestore.instance
          .collection("students")
          .get();
      
      Map<String, int> counts = {
        'LA All': allLeads.docs.length,
        'LA CP': 0,
        'LA Ref': 0,
        'LA Inv': 0,
        'Advisor': 0,
        'LA My': 0,
        'LA Date': allLeads.docs.length,
        'All Leads': allLeads.docs.length,
      };
      
      for (var doc in allLeads.docs) {
        var data = doc.data();
        String? leadType = data['leadType'];
        
        if (leadType == 'CP') counts['LA CP'] = (counts['LA CP'] ?? 0) + 1;
        if (leadType == 'RP') counts['LA Ref'] = (counts['LA Ref'] ?? 0) + 1;
        if (leadType == 'Investor') counts['LA Inv'] = (counts['LA Inv'] ?? 0) + 1;
        if (leadType == 'Influencer') counts['Advisor'] = (counts['Advisor'] ?? 0) + 1;
      }
      
      return counts;
    } catch (e) {
      print("Error getting counts: $e");
      return {
        'LA All': 0,
        'LA CP': 0,
        'LA Ref': 0,
        'LA Inv': 0,
        'Advisor': 0,
        'LA My': 0,
        'LA Date': 0,
        'All Leads': 0,
      };
    }
  }

  Widget _buildLeadsSections() {
    return Container(
      width: double.infinity,
      height: 60,
      color: AppTheme.backgroundColor,
      padding: EdgeInsets.symmetric(vertical: AppTheme.paddingS),
      child: FutureBuilder<Map<String, int>>(
        future: getLeadCounts(),
        builder: (context, snapshot) {
          final counts = snapshot.data ?? {};
          
          final leadTypes = [
            {'title': 'LA My', 'count': counts['LA My'] ?? 0},
            {'title': 'LA CP', 'count': counts['LA CP'] ?? 0},
            {'title': 'LA All', 'count': counts['LA All'] ?? 0},
            {'title': 'LA Date', 'count': counts['LA Date'] ?? 0},
            {'title': 'LA Ref', 'count': counts['LA Ref'] ?? 0},
            {'title': 'LA Inv', 'count': counts['LA Inv'] ?? 0},
            {'title': 'Advisor', 'count': counts['Advisor'] ?? 0},
            {'title': 'All Leads', 'count': counts['All Leads'] ?? 0},
          ];

          return ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: AppTheme.paddingS),
            itemCount: leadTypes.length + 1,
            itemBuilder: (context, index) {
              if (index == leadTypes.length) {
                return _buildPlusButton();
              }
              
              final lead = leadTypes[index];
              return _buildOvalLeadButton(
                lead['title'] as String, 
                lead['count'] as int
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildOvalLeadButton(String title, int count) {
    final isSelected = selectedLeadType == title;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedLeadType = title;
        });
        getontheload(); // Reload data with new filter
      },
      child: Container(
        margin: EdgeInsets.only(right: AppTheme.paddingS),
        padding: EdgeInsets.symmetric(
          horizontal: AppTheme.paddingL, 
          vertical: AppTheme.paddingS
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : AppTheme.borderColor,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            title,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: isSelected ? AppTheme.onPrimaryColor : AppTheme.textPrimary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlusButton() {
    return GestureDetector(
      onTap: () {
        _showCustomButtonDialog();
      },
      child: Container(
        margin: EdgeInsets.only(right: AppTheme.paddingS),
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: AppTheme.primaryColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.3),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          Icons.add,
          color: AppTheme.onPrimaryColor,
          size: 28,
        ),
      ),
    );
  }

  void _showCustomButtonDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusL),
        ),
        title: Text(
          'Customize Lead Buttons',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Choose which buttons you want to keep or add custom buttons for your workflow.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: AppTheme.paddingL),
            Text(
              'This feature is coming soon!',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: TextStyle(color: AppTheme.primaryColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget allStudentDetails() {
    return RefreshIndicator(
      color: AppTheme.primaryColor,
      backgroundColor: AppTheme.surfaceColor,
      onRefresh: () async {
        await getontheload();
        await Future.delayed(Duration(milliseconds: 500));
      },
      child: StreamBuilder(
        stream: StudentStream,
        builder: (context, AsyncSnapshot snapshot) {
          print("StreamBuilder called with hasData: ${snapshot.hasData}");
          
          if (isLoading || snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(
                color: AppTheme.primaryColor,
              ),
            );
          }
          
          if (snapshot.hasError) {
            print("StreamBuilder error: ${snapshot.error}");
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 48, color: AppTheme.errorColor),
                  SizedBox(height: AppTheme.paddingM),
                  Text(
                    "Error loading data: ${snapshot.error}",
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: AppTheme.paddingM),
                  ElevatedButton(
                    onPressed: getontheload,
                    child: Text("Retry"),
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData) {
            print("No snapshot data");
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox, size: 48, color: AppTheme.textSecondary),
                  SizedBox(height: AppTheme.paddingM),
                  Text(
                    "No data found",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  SizedBox(height: AppTheme.paddingM),
                  ElevatedButton(
                    onPressed: getontheload,
                    child: Text("Refresh"),
                  ),
                ],
              ),
            );
          }

          var docs = snapshot.data?.docs ?? [];
          print("Total documents found: ${docs.length}");
          
          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline, size: 48, color: AppTheme.textSecondary),
                  SizedBox(height: AppTheme.paddingM),
                  Text(
                    "No leads found in ${selectedLeadType}",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  SizedBox(height: AppTheme.paddingM),
                  ElevatedButton(
                    onPressed: getontheload,
                    child: Text("Refresh"),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            physics: AlwaysScrollableScrollPhysics(),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              DocumentSnapshot ds = docs[index];
              var data = ds.data() as Map<String, dynamic>?;
              
              print("Document $index data: ${data.toString()}");
              
              String studentId = data?['id'] ?? ds.id ?? 'doc_${index}';
              String name = data?['name'] ?? 
                           data?['leadName'] ?? 
                           data?['Name'] ?? 
                           data?['leadname'] ?? 
                           'Unknown Name';
              String contact = data?['contact'] ?? 
                             data?['leadContact'] ?? 
                             data?['Contact'] ?? 
                             data?['leadcontact'] ?? 
                             data?['leadWhatsapp'] ??
                             '';
              String email = data?['email'] ?? 
                            data?['leadEmail'] ?? 
                            data?['Email'] ?? 
                            data?['leademail'] ?? 
                            '';
              
              // Get lead type and status
              String leadType = data?['leadType'] ?? '';
              String leadStatus = data?['leadStatus'] ?? '';

              print("Processed - Name: $name, Contact: $contact, Email: $email, Type: $leadType, Status: $leadStatus");

              if (name.isEmpty || name == 'Unknown Name') {
                print("Skipping entry with empty/unknown name");
                return SizedBox.shrink();
              }

              bool isExpanded = expandedItems.contains(studentId);

              return Card(
                margin: EdgeInsets.symmetric(
                  horizontal: AppTheme.paddingS, 
                  vertical: AppTheme.paddingXS
                ),
                elevation: AppTheme.elevationS,
                color: AppTheme.cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusM),
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() {
                        isExpanded
                            ? expandedItems.remove(studentId)
                            : expandedItems.add(studentId);
                      }),
                      child: Padding(
                        padding: EdgeInsets.all(AppTheme.paddingM),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ContactDetailPage(
                                      contact.isNotEmpty ? contact : "No Contact",
                                      contactId: studentId,
                                      contactName: name,
                                    ),
                                  ),
                                ).then((_) {
                                  getontheload();
                                });
                              },
                              child: CircleAvatar(
                                radius: 25,
                                backgroundColor: AppTheme.primaryColor,
                                child: Text(
                                  getInitials(name),
                                  style: TextStyle(
                                    color: AppTheme.onPrimaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: AppTheme.paddingS),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Name: $name",
                                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            if (leadType.isNotEmpty || leadStatus.isNotEmpty) ...[
                                              SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  if (leadType.isNotEmpty)
                                                    Container(
                                                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                      decoration: BoxDecoration(
                                                        color: Colors.blue.withOpacity(0.2),
                                                        borderRadius: BorderRadius.circular(12),
                                                      ),
                                                      child: Text(
                                                        leadType,
                                                        style: TextStyle(fontSize: 10, color: Colors.blue[800]),
                                                      ),
                                                    ),
                                                  if (leadType.isNotEmpty && leadStatus.isNotEmpty)
                                                    SizedBox(width: 4),
                                                  if (leadStatus.isNotEmpty)
                                                    Container(
                                                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                      decoration: BoxDecoration(
                                                        color: _getStatusColor(leadStatus).withOpacity(0.2),
                                                        borderRadius: BorderRadius.circular(12),
                                                      ),
                                                      child: Text(
                                                        leadStatus,
                                                        style: TextStyle(fontSize: 10, color: _getStatusColor(leadStatus)),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      if (contact.isNotEmpty)
                                        GestureDetector(
                                          onTap: () => _launchUrl('tel:$contact'),
                                          child: Icon(
                                            Icons.call, 
                                            color: AppTheme.primaryColor, 
                                            size: 28
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (contact.isNotEmpty) ...[
                                    SizedBox(height: AppTheme.paddingXS),
                                    Text(
                                      "Contact: $contact",
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ],
                                  if (email.isNotEmpty) ...[
                                    SizedBox(height: AppTheme.paddingXS),
                                    Text(
                                      "Email: $email",
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (isExpanded) 
                      _buildExpandedActions(data!, studentId, name, contact),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'book':
        return Colors.orange;
      case 'hot':
        return Colors.red;
      case 'warm':
        return Colors.orange[300]!;
      case 'cold':
        return Colors.blue;
      case 'think':
        return Colors.purple;
      case 'hold':
        return Colors.grey;
      case 'out':
        return Colors.black;
      default:
        return Colors.grey;
    }
  }

  Widget _buildExpandedActions(Map<String, dynamic> data, String studentId, String name, String contact) {
    final actions = [
      if (contact.isNotEmpty) {
        'icon': Icons.message, 
        'onTap': () => _launchUrl('sms:$contact')
      },
      if (contact.isNotEmpty) {
        'icon': Icons.videocam, 
        'onTap': () => _launchUrl('https://your-video-call-link.com')
      },
      if (contact.isNotEmpty) {
        'icon': Icons.messenger_outline_sharp, 
        'onTap': () => _launchUrl("https://wa.me/$contact?text=Hello%20$name")
      },
      {
        'icon': Icons.edit, 
        'onTap': () => _editStudent(data, studentId)
      },
      {
        'icon': Icons.delete, 
        'onTap': () => _deleteStudent(studentId)
      },
    ];

    final validActions = actions.where((action) => action.isNotEmpty).toList();

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppTheme.paddingL, 
        vertical: AppTheme.paddingM
      ),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(AppTheme.radiusM),
          bottomRight: Radius.circular(AppTheme.radiusM),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: validActions.map((action) => GestureDetector(
          onTap: action['onTap'] as VoidCallback,
          child: CircleAvatar(
            backgroundColor: AppTheme.textPrimary,
            radius: 20,
            child: Icon(
              action['icon'] as IconData, 
              color: AppTheme.onPrimaryColor, 
              size: 24
            ),
          ),
        )).toList(),
      ),
    );
  }

  void _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Cannot launch $url'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  void _editStudent(Map<String, dynamic> data, String studentId) {
    namecontroller.text = data['name'] ?? data['leadName'] ?? data['Name'] ?? '';
    emailcontroller.text = data['email'] ?? data['leadEmail'] ?? data['Email'] ?? '';
    countryController.text = data['country'] ?? data['leadCountry'] ?? data['Country'] ?? '';
    stateController.text = data['state'] ?? data['leadState'] ?? data['State'] ?? '';
    cityController.text = data['city'] ?? data['leadCity'] ?? data['City'] ?? '';
    addresscontroller.text = data['address'] ?? data['leadAddress'] ?? data['Address'] ?? '';
    contactcontroller.text = data['contact'] ?? data['leadContact'] ?? data['Contact'] ?? '';
    datetimecontroller.text = data['date_time'] ?? data['formCompletedAt'] ?? DateFormat('MM/dd/yyyy hh:mm a').format(DateTime.now());
    EditStudentDetail(studentId, data['date_time'] ?? data['formCompletedAt']);
  }

  void _deleteStudent(String studentId) async {
    bool shouldDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        title: Text(
          'Delete Confirmation', 
          style: Theme.of(context).textTheme.titleLarge
        ),
        content: Text(
          'Are you sure you want to delete this detail?', 
          style: Theme.of(context).textTheme.bodyMedium
        ),
        actions: [
          TextButton(
            child: Text(
              'Cancel', 
              style: TextStyle(color: AppTheme.textSecondary)
            ),
            onPressed: () => Navigator.of(context).pop(false),
          ),
          TextButton(
            child: Text(
              'Delete', 
              style: TextStyle(color: AppTheme.errorColor)
            ),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    ) ?? false;

    if (shouldDelete) {
      try {
        await FirebaseFirestore.instance
            .collection("students")
            .doc(studentId)
            .delete();
            
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Contact deleted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        
        print("Document deleted successfully: $studentId");
        getontheload();
        
      } catch (e) {
        print("Error deleting document: $e");
        
        try {
          await DatabaseMethods().deleteStudentDetail(studentId);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Contact deleted successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          getontheload();
        } catch (e2) {
          print("Error with DatabaseMethods delete: $e2");
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting contact: $e2'),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildLeadsSections(),
        Expanded(
          child: Container(
            margin: EdgeInsets.only(
              left: AppTheme.paddingL, 
              right: AppTheme.paddingL, 
              top: AppTheme.paddingL
            ),
            child: allStudentDetails(),
          ),
        ),
      ],
    );
  }

  Future EditStudentDetail(String id, String? initialDateTime) => showDialog(
    context: context,
    builder: (content) => AlertDialog(
      backgroundColor: AppTheme.surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.cancel, color: AppTheme.textPrimary),
                ),
                SizedBox(width: AppTheme.paddingXL),
                Text(
                  "Edit Details", 
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold
                  )
                ),
              ],
            ),
            SizedBox(height: AppTheme.paddingL),
            ...['Name', 'Email', 'Country', 'State', 'City', 'Address', 'Contact']
                .map((field) => _buildTextField(field)),
            _buildTextField('Date and Time', readOnly: true),
            GestureDetector(
              onTap: () async {
                try {
                  Map<String, dynamic> newStudentDetail = {
                    "name": namecontroller.text,
                    "email": emailcontroller.text,
                    "country": countryController.text,
                    "state": stateController.text,
                    "city": cityController.text,
                    "address": addresscontroller.text,
                    "contact": contactcontroller.text,
                    "date_time": DateFormat('MM/dd/yyyy hh:mm a').format(DateTime.now()),
                    "updatedAt": FieldValue.serverTimestamp(),
                  };
                  
                  await FirebaseFirestore.instance
                      .collection("students")
                      .doc(id)
                      .update(newStudentDetail);
                      
                  Navigator.pop(context);
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Contact updated successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  
                  getontheload();
                  
                } catch (e) {
                  print("Error updating document: $e");
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error updating contact: $e'),
                      backgroundColor: AppTheme.errorColor,
                    ),
                  );
                }
              },
              child: Container(
                margin: EdgeInsets.symmetric(
                  horizontal: AppTheme.paddingL,
                  vertical: AppTheme.paddingL
                ),
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(vertical: AppTheme.paddingM),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusCircular),
                ),
                child: Text(
                  "Update Details",
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.onPrimaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildTextField(String label, {bool readOnly = false}) {
    final controllers = {
      'Name': namecontroller,
      'Email': emailcontroller,
      'Country': countryController,
      'State': stateController,
      'City': cityController,
      'Address': addresscontroller,
      'Contact': contactcontroller,
      'Date and Time': datetimecontroller,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$label:", 
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold
          )
        ),
        SizedBox(height: AppTheme.paddingS),
        Container(
          padding: EdgeInsets.symmetric(horizontal: AppTheme.paddingS),
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.borderColor),
            borderRadius: BorderRadius.circular(AppTheme.radiusM),
          ),
          child: TextField(
            controller: controllers[label],
            style: Theme.of(context).textTheme.bodyMedium,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: AppTheme.paddingS),
            ),
            readOnly: readOnly,
          ),
        ),
        SizedBox(height: AppTheme.paddingL),
      ],
    );
  }

  String getInitials(String name) {
    return name.split(" ")
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase())
        .join("");
  }
}