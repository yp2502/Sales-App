import 'package:addmission_app/second_page/contact_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:addmission_app/services/database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:addmission_app/theme/app_theme.dart';
import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with WidgetsBindingObserver {
  String selectedLeadType = 'All Leads';
  final namecontroller = TextEditingController(), emailcontroller = TextEditingController(), addresscontroller = TextEditingController(), contactcontroller = TextEditingController(), datetimecontroller = TextEditingController(), countryController = TextEditingController(), stateController = TextEditingController(), cityController = TextEditingController();
  Stream? StudentStream;
  Set<String> expandedItems = {};
  bool isLoading = false;
  List<Map<String, dynamic>> customFilters = [{'name': 'All Leads', 'types': [], 'leadStatus': null, 'leadSource': null, 'demo': null, 'advisor': null, 'company': null, 'fromDate': null, 'toDate': null}];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadVisibleLeadTypes();
    Timer.periodic(Duration(seconds: 30), (timer) { if (mounted) getontheload(); });
  }

  Future<void> _loadVisibleLeadTypes() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('custom_filters');
    final savedSelectedFilter = prefs.getString('selected_lead_type');
    if (saved != null) {
      try {
        final List<dynamic> decoded = jsonDecode(saved);
        setState(() {
          customFilters = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
          if (savedSelectedFilter != null && customFilters.any((f) => f['name'] == savedSelectedFilter)) {
            selectedLeadType = savedSelectedFilter;
          }
        });
      } catch (e) {}
    }
    getontheload();
  }

  Future<void> _saveVisibleLeadTypes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('custom_filters', jsonEncode(customFilters));
    await prefs.setString('selected_lead_type', selectedLeadType);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) getontheload();
  }

  getontheload() async {
    setState(() => isLoading = true);
    try {
      Query query = FirebaseFirestore.instance.collection("students");
      final selectedFilter = customFilters.firstWhere((filter) => filter['name'] == selectedLeadType, orElse: () => customFilters[0]);
      if (selectedFilter['types'] != null && (selectedFilter['types'] as List).isNotEmpty) query = query.where('leadType', whereIn: selectedFilter['types']);
      if (selectedFilter['leadStatus'] != null) query = query.where('leadStatus', isEqualTo: selectedFilter['leadStatus']);
      if (selectedFilter['leadSource'] != null) query = query.where('leadSource', isEqualTo: selectedFilter['leadSource']);
      if (selectedFilter['demo'] != null) query = query.where('demo', isEqualTo: selectedFilter['demo']);
      if (selectedFilter['advisor'] != null) query = query.where('advisor', isEqualTo: selectedFilter['advisor']);
      if (selectedFilter['company'] != null) query = query.where('company', isEqualTo: selectedFilter['company']);
      try {
        StudentStream = query.orderBy('createdAt', descending: true).snapshots();
      } catch (e) {
        StudentStream = query.snapshots();
      }
    } catch (e) {
      try {
        StudentStream = await DatabaseMethods().getStudentDetails();
      } catch (e2) {
        StudentStream = Stream.fromIterable([]);
      }
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    [namecontroller, emailcontroller, addresscontroller, contactcontroller, datetimecontroller, countryController, stateController, cityController].forEach((c) => c.dispose());
    super.dispose();
  }

  Widget _buildLeadsSections() => Container(
    width: double.infinity, height: 60, color: AppColors.background, padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
    child: ListView.builder(
      scrollDirection: Axis.horizontal, padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      itemCount: _getTopBarItems().length + 1,
      itemBuilder: (context, index) => index == _getTopBarItems().length ? _buildPlusButton() : _buildOvalLeadButton(_getTopBarItems()[index]['label']!, _getTopBarItems()[index]['value']!, _getTopBarItems()[index]['filterName']),
    ),
  );

  List<Map<String, String>> _getTopBarItems() {
    List<Map<String, String>> items = [{'label': 'All Leads', 'value': 'All Leads', 'filterName': 'All Leads'}];
    
    for (var filter in customFilters) {
      if (filter['name'] != 'All Leads') {
        items.add({'label': filter['name'], 'value': filter['name'], 'filterName': filter['name']});
        
        if (filter['types'] != null && (filter['types'] as List).isNotEmpty) {
          for (var type in filter['types']) items.add({'label': type, 'value': 'type_$type', 'filterName': filter['name']});
        }
        if (filter['leadStatus'] != null) items.add({'label': filter['leadStatus'], 'value': 'status_${filter['leadStatus']}', 'filterName': filter['name']});
        if (filter['leadSource'] != null) items.add({'label': filter['leadSource'], 'value': 'source_${filter['leadSource']}', 'filterName': filter['name']});
        if (filter['demo'] != null) items.add({'label': 'Demo: ${filter['demo']}', 'value': 'demo_${filter['demo']}', 'filterName': filter['name']});
        if (filter['advisor'] != null) items.add({'label': filter['advisor'], 'value': 'advisor_${filter['advisor']}', 'filterName': filter['name']});
        if (filter['company'] != null) items.add({'label': filter['company'], 'value': 'company_${filter['company']}', 'filterName': filter['name']});
        if (filter['fromDate'] != null || filter['toDate'] != null) {
          String dateLabel = 'Date: ';
          if (filter['fromDate'] != null) dateLabel += DateFormat('MM/dd').format(DateTime.parse(filter['fromDate']));
          if (filter['toDate'] != null) dateLabel += ' - ${DateFormat('MM/dd').format(DateTime.parse(filter['toDate']))}';
          items.add({'label': dateLabel, 'value': 'date_range', 'filterName': filter['name']});
        }
      }
    }
    
    return items;
  }

  Widget _buildOvalLeadButton(String title, String value, String? filterName) {
    final isSelected = (value == 'All Leads' && selectedLeadType == 'All Leads') || (value == selectedLeadType);
    final canDelete = value != 'All Leads' && !value.contains('_') && customFilters.any((f) => f['name'] == value);
    final belongsToSelectedFilter = filterName == selectedLeadType || value == 'All Leads';
    
    if (value.contains('_') && !belongsToSelectedFilter) return SizedBox.shrink();
    
    return GestureDetector(
      onTap: () { 
        if (value == 'All Leads' || !value.contains('_')) { 
          setState(() => selectedLeadType = value); 
          _saveVisibleLeadTypes();
          getontheload(); 
        } 
      },
      onLongPress: canDelete ? () => _showDeleteFilterDialog(value) : null,
      child: Container(
        margin: EdgeInsets.only(right: AppSpacing.sm), 
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface, 
          borderRadius: BorderRadius.circular(25), 
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border, width: 1.5)
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: AppTextStyles.label.copyWith(color: isSelected ? AppColors.textOnYellow : AppColors.textPrimary, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500)),
            if (canDelete) ...[
              SizedBox(width: 8),
              GestureDetector(
                onTap: () => _showDeleteFilterDialog(value),
                child: Icon(Icons.close, size: 16, color: isSelected ? AppColors.textOnYellow : AppColors.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showDeleteFilterDialog(String filterName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        title: Text('Delete Filter', style: AppTextStyles.h4),
        content: Text('Are you sure you want to delete "$filterName" filter?', style: AppTextStyles.body2),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary))),
          ElevatedButton(
            onPressed: () {
              setState(() {
                customFilters.removeWhere((filter) => filter['name'] == filterName);
                if (selectedLeadType == filterName) selectedLeadType = 'All Leads';
              });
              _saveVisibleLeadTypes();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Filter "$filterName" deleted!'), backgroundColor: AppColors.error));
              getontheload();
            },
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildPlusButton() => GestureDetector(
    onTap: _showCustomButtonDialog,
    child: Container(margin: EdgeInsets.only(right: AppSpacing.sm), width: 50, height: 50, decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle, boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 8, offset: Offset(0, 2))]), child: Icon(Icons.add, color: AppColors.textOnYellow, size: 28)),
  );

  void _showCustomButtonDialog() => _showAddCustomFilterForm();

  void _showAddCustomFilterForm() {
    final customFilterNameController = TextEditingController(), fromDateController = TextEditingController(), toDateController = TextEditingController();
    List<String> selectedTypes = [];
    String? selectedLeadStatus, selectedLeadSource, selectedDemo, selectedAdvisor, selectedCompany;
    DateTime? fromDate, toDate;
    final availableTypes = ['Client', 'RP', 'CP', 'Broker', 'Investor', 'Influencer'], leadStatuses = ['Paid', 'Book', 'Hot', 'Warm', 'Cold', 'Think', 'Hold', 'Out'], leadSources = ['Referral', 'Walk In', 'Event', 'FB', 'Website', 'Insta'], demoOptions = ['Yes', 'No'], advisors = ['Aakash Karle', 'Abhijeet', 'Pooja', 'Kishor', 'Shama'], companies = ['Company A', 'Company B', 'Company C', 'Company D'];
    
    Widget buildDropdown(String label, String? value, List<String> items, Function(String?) onChanged, StateSetter setFormState) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: AppTextStyles.body2.copyWith(fontWeight: FontWeight.w600)), SizedBox(height: AppSpacing.sm), Container(padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm), decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.md)), child: DropdownButton<String>(value: value, hint: Text('Select $label', style: AppTextStyles.body2), isExpanded: true, underline: SizedBox(), style: AppTextStyles.body2, items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(), onChanged: onChanged)), SizedBox(height: AppSpacing.lg)]);
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setFormState) => AlertDialog(
          backgroundColor: AppColors.surface, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
          title: Text('Create Custom Filter', style: AppTextStyles.h4),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Name', style: AppTextStyles.body2.copyWith(fontWeight: FontWeight.w600)), SizedBox(height: AppSpacing.sm),
                Container(decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.md)), child: TextField(controller: customFilterNameController, style: AppTextStyles.body2, decoration: InputDecoration(border: InputBorder.none, hintText: 'Enter filter name', hintStyle: AppTextStyles.body2, contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.md)))), SizedBox(height: AppSpacing.lg),
                buildDropdown('Type', selectedTypes.isEmpty ? null : selectedTypes.join(', '), availableTypes, (value) { setFormState(() { if (value != null) { if (selectedTypes.contains(value)) { selectedTypes.remove(value); } else { selectedTypes.add(value); } } }); }, setFormState),
                buildDropdown('Lead Status', selectedLeadStatus, leadStatuses, (value) => setFormState(() => selectedLeadStatus = value), setFormState),
                buildDropdown('Lead Source', selectedLeadSource, leadSources, (value) => setFormState(() => selectedLeadSource = value), setFormState),
                buildDropdown('Demo', selectedDemo, demoOptions, (value) => setFormState(() => selectedDemo = value), setFormState),
                buildDropdown('Advisor', selectedAdvisor, advisors, (value) => setFormState(() => selectedAdvisor = value), setFormState),
                buildDropdown('Company', selectedCompany, companies, (value) => setFormState(() => selectedCompany = value), setFormState),
                Text('Date Range', style: AppTextStyles.body2.copyWith(fontWeight: FontWeight.w600)), SizedBox(height: AppSpacing.sm),
                Row(children: [
                  Expanded(child: GestureDetector(onTap: () async { final date = await showDatePicker(context: context, initialDate: fromDate ?? DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100)); if (date != null) { setFormState(() { fromDate = date; fromDateController.text = DateFormat('MM/dd/yyyy').format(date); }); } }, child: Container(padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.md), decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.md)), child: Text(fromDateController.text.isEmpty ? 'From Date' : fromDateController.text, style: AppTextStyles.body2.copyWith(color: fromDateController.text.isEmpty ? AppColors.textSecondary : AppColors.textPrimary))))),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(child: GestureDetector(onTap: () async { final date = await showDatePicker(context: context, initialDate: toDate ?? DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100)); if (date != null) { setFormState(() { toDate = date; toDateController.text = DateFormat('MM/dd/yyyy').format(date); }); } }, child: Container(padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.md), decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.md)), child: Text(toDateController.text.isEmpty ? 'To Date' : toDateController.text, style: AppTextStyles.body2.copyWith(color: toDateController.text.isEmpty ? AppColors.textSecondary : AppColors.textPrimary))))),
                ]),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary))),
            ElevatedButton(
              onPressed: () {
                if (customFilterNameController.text.trim().isEmpty) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please enter a filter name'), backgroundColor: AppColors.error)); return; }
                final customName = customFilterNameController.text.trim();
                final newFilter = {'name': customName, 'types': selectedTypes, 'leadStatus': selectedLeadStatus, 'leadSource': selectedLeadSource, 'demo': selectedDemo, 'advisor': selectedAdvisor, 'company': selectedCompany, 'fromDate': fromDate?.toIso8601String(), 'toDate': toDate?.toIso8601String()};
                setState(() { customFilters.add(newFilter); selectedLeadType = customName; });
                _saveVisibleLeadTypes();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Custom filter "$customName" added!'), backgroundColor: AppColors.success));
                getontheload();
              },
              child: Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  Widget allStudentDetails() => RefreshIndicator(
    color: AppColors.primary, backgroundColor: AppColors.surface,
    onRefresh: () async { await getontheload(); await Future.delayed(Duration(milliseconds: 500)); },
    child: StreamBuilder(
      stream: StudentStream,
      builder: (context, AsyncSnapshot snapshot) {
        if (isLoading || snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator(color: AppColors.primary));
        if (snapshot.hasError) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.error, size: 48, color: AppColors.error), SizedBox(height: AppSpacing.md), Text("Error loading data: ${snapshot.error}", style: AppTextStyles.body2, textAlign: TextAlign.center), SizedBox(height: AppSpacing.md), ElevatedButton(onPressed: getontheload, child: Text("Retry"))]));
        if (!snapshot.hasData) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.inbox, size: 48, color: AppColors.textSecondary), SizedBox(height: AppSpacing.md), Text("No data found", style: AppTextStyles.h3), SizedBox(height: AppSpacing.md), ElevatedButton(onPressed: getontheload, child: Text("Refresh"))]));
        var docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.people_outline, size: 48, color: AppColors.textSecondary), SizedBox(height: AppSpacing.md), Text("No leads found in $selectedLeadType", style: AppTextStyles.h3), SizedBox(height: AppSpacing.md), ElevatedButton(onPressed: getontheload, child: Text("Refresh"))]));
        return ListView.builder(
          physics: AlwaysScrollableScrollPhysics(), itemCount: docs.length,
          itemBuilder: (context, index) {
            DocumentSnapshot ds = docs[index];
            var data = ds.data() as Map<String, dynamic>?;
            String studentId = data?['id'] ?? ds.id ?? 'doc_$index', name = data?['name'] ?? data?['leadName'] ?? data?['Name'] ?? data?['leadname'] ?? 'Unknown Name', contact = data?['contact'] ?? data?['leadContact'] ?? data?['Contact'] ?? data?['leadcontact'] ?? data?['leadWhatsapp'] ?? '', email = data?['email'] ?? data?['leadEmail'] ?? data?['Email'] ?? data?['leademail'] ?? '', leadType = data?['leadType'] ?? '', leadStatus = data?['leadStatus'] ?? '';
            if (name.isEmpty || name == 'Unknown Name') return SizedBox.shrink();
            bool isExpanded = expandedItems.contains(studentId);
            return Card(
              margin: EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs), elevation: 2, color: AppColors.card, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
              child: Column(children: [
                GestureDetector(
                  onTap: () => setState(() => isExpanded ? expandedItems.remove(studentId) : expandedItems.add(studentId)),
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ContactDetailPage(contact.isNotEmpty ? contact : "No Contact", contactId: studentId, contactName: name))).then((_) => getontheload()), child: CircleAvatar(radius: 25, backgroundColor: AppColors.primary, child: Text(getInitials(name), style: TextStyle(color: AppColors.textOnYellow, fontWeight: FontWeight.bold)))),
                      SizedBox(width: AppSpacing.sm),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text("Name: $name", style: AppTextStyles.h3),
                            if (leadType.isNotEmpty || leadStatus.isNotEmpty) ...[SizedBox(height: 4), Row(children: [if (leadType.isNotEmpty) Container(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: AppColors.primaryLight.withOpacity(0.3), borderRadius: BorderRadius.circular(12)), child: Text(leadType, style: TextStyle(fontSize: 10, color: AppColors.primaryDark))), if (leadType.isNotEmpty && leadStatus.isNotEmpty) SizedBox(width: 4), if (leadStatus.isNotEmpty) Container(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: _getStatusColor(leadStatus).withOpacity(0.2), borderRadius: BorderRadius.circular(12)), child: Text(leadStatus, style: TextStyle(fontSize: 10, color: _getStatusColor(leadStatus))))])],
                          ])),
                          if (contact.isNotEmpty) GestureDetector(onTap: () => _launchUrl('tel:$contact'), child: Icon(Icons.call, color: AppColors.primary, size: 28)),
                        ]),
                        if (contact.isNotEmpty) ...[SizedBox(height: AppSpacing.xs), Text("Contact: $contact", style: AppTextStyles.body2)],
                        if (email.isNotEmpty) ...[SizedBox(height: AppSpacing.xs), Text("Email: $email", style: AppTextStyles.body3)],
                      ])),
                    ]),
                  ),
                ),
                if (isExpanded) _buildExpandedActions(data!, studentId, name, contact),
              ]),
            );
          },
        );
      },
    ),
  );

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid': return AppColors.success;
      case 'book': return Colors.orange;
      case 'hot': return Colors.red;
      case 'warm': return Colors.orange[300]!;
      case 'cold': return Colors.blue;
      case 'think': return Colors.purple;
      case 'hold': return Colors.grey;
      case 'out': return Colors.black;
      default: return Colors.grey;
    }
  }

  Widget _buildExpandedActions(Map<String, dynamic> data, String studentId, String name, String contact) {
    final actions = [if (contact.isNotEmpty) {'icon': Icons.message, 'onTap': () => _launchUrl('sms:$contact')}, if (contact.isNotEmpty) {'icon': Icons.videocam, 'onTap': () => _launchUrl('https://your-video-call-link.com')}, if (contact.isNotEmpty) {'icon': Icons.messenger_outline_sharp, 'onTap': () => _launchUrl("https://wa.me/$contact?text=Hello%20$name")}, {'icon': Icons.edit, 'onTap': () => _editStudent(data, studentId)}, {'icon': Icons.delete, 'onTap': () => _deleteStudent(studentId)}].where((action) => action.isNotEmpty).toList();
    return Container(padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.only(bottomLeft: Radius.circular(AppRadius.md), bottomRight: Radius.circular(AppRadius.md))), child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: actions.map((action) => GestureDetector(onTap: action['onTap'] as VoidCallback, child: CircleAvatar(backgroundColor: AppColors.textPrimary, radius: 20, child: Icon(action['icon'] as IconData, color: AppColors.textOnYellow, size: 24)))).toList()));
  }

  void _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) { await launchUrl(uri); } else { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Cannot launch $url'), backgroundColor: AppColors.error)); }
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
    bool shouldDelete = await showDialog(context: context, builder: (context) => AlertDialog(backgroundColor: AppColors.surface, title: Text('Delete Confirmation', style: AppTextStyles.h4), content: Text('Are you sure you want to delete this detail?', style: AppTextStyles.body2), actions: [TextButton(child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary)), onPressed: () => Navigator.of(context).pop(false)), TextButton(child: Text('Delete', style: TextStyle(color: AppColors.error)), onPressed: () => Navigator.of(context).pop(true))])) ?? false;
    if (shouldDelete) {
      try {
        await FirebaseFirestore.instance.collection("students").doc(studentId).delete();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Contact deleted successfully!'), backgroundColor: AppColors.success));
        getontheload();
      } catch (e) {
        try {
          await DatabaseMethods().deleteStudentDetail(studentId);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Contact deleted successfully!'), backgroundColor: AppColors.success));
          getontheload();
        } catch (e2) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error deleting contact: $e2'), backgroundColor: AppColors.error));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(children: [_buildLeadsSections(), Expanded(child: Container(margin: EdgeInsets.only(left: AppSpacing.lg, right: AppSpacing.lg, top: AppSpacing.lg), child: allStudentDetails()))]);

  Future EditStudentDetail(String id, String? initialDateTime) => showDialog(
    context: context,
    builder: (content) => AlertDialog(
      backgroundColor: AppColors.surface, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      content: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.cancel, color: AppColors.textPrimary)), SizedBox(width: AppSpacing.xl), Text("Edit Details", style: AppTextStyles.h4)]),
          SizedBox(height: AppSpacing.lg),
          ...['Name', 'Email', 'Country', 'State', 'City', 'Address', 'Contact'].map((field) => _buildTextField(field)),
          _buildTextField('Date and Time', readOnly: true),
          GestureDetector(
            onTap: ()
            async {
              try {
                Map<String, dynamic> newStudentDetail = {"name": namecontroller.text, "email": emailcontroller.text, "country": countryController.text, "state": stateController.text, "city": cityController.text, "address": addresscontroller.text, "contact": contactcontroller.text, "date_time": DateFormat('MM/dd/yyyy hh:mm a').format(DateTime.now()), "updatedAt": FieldValue.serverTimestamp()};
                await FirebaseFirestore.instance.collection("students").doc(id).update(newStudentDetail);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Contact updated successfully!'), backgroundColor: AppColors.success));
                getontheload();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error updating contact: $e'), backgroundColor: AppColors.error));
              }
            },
            child: Container(margin: EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg), alignment: Alignment.center, padding: EdgeInsets.symmetric(vertical: AppSpacing.md), decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(AppRadius.md)), child: Text("Update Details", style: AppTextStyles.h3.copyWith(color: AppColors.textOnYellow))),
          ),
        ]),
      ),
    ),
  );

  Widget _buildTextField(String label, {bool readOnly = false}) {
    final controllers = {'Name': namecontroller, 'Email': emailcontroller, 'Country': countryController, 'State': stateController, 'City': cityController, 'Address': addresscontroller, 'Contact': contactcontroller, 'Date and Time': datetimecontroller};
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("$label:", style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.bold)), SizedBox(height: AppSpacing.sm), Container(padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm), decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.md)), child: TextField(controller: controllers[label], style: AppTextStyles.body2, decoration: InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: AppSpacing.sm)), readOnly: readOnly)), SizedBox(height: AppSpacing.lg)]);
  }

  String getInitials(String name) => name.split(" ").where((part) => part.isNotEmpty).map((part) => part[0].toUpperCase()).join("");
}