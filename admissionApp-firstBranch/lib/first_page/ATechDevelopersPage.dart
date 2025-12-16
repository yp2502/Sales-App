import 'package:flutter/material.dart';
import 'package:addmission_app/theme/app_theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

// IMPORTANT: Assume this path is correct based on your previous input
import 'package:addmission_app/first_page/otherdetails_salesappform.dart'; 

class ATechDevelopersPage extends StatefulWidget {
  const ATechDevelopersPage({Key? key}) : super(key: key);

  @override
  _ATechDevelopersPageState createState() => _ATechDevelopersPageState();
}

class _ATechDevelopersPageState extends State<ATechDevelopersPage> {
  // --- GLOBAL CONSTANTS (for data consistency) ---
  final List<String> _availableLeadTypes = const [
    'Client', 'RP', 'CP', 'Broker', 'Investor', 'Influencer'
  ];
  final List<String> _leadStatuses = const [
    'Paid', 'Book', 'Hot', 'Warm', 'Cold', 'Think', 'Hold', 'Out'
  ];
  final List<String> _leadSources = const [
    'Referral', 'Walk In', 'Event', 'FB', 'Website', 'Insta'
  ];
  final List<String> _advisors = const [
    'Aakash Karle', 'Abhijeet', 'Pooja', 'Kishor', 'Shama'
  ];
  final List<String> _subs = ["P1", "P2", "P3"];
  final List<String> _addresses = ["Mumbai", "Pune", "Bangalore", "Delhi", "Other"];
  final List<String> _schemes = ["Regular", "Premium", "Luxury", "Budget"];
  
  // --- CONTROLLERS & STATE ---
  final _controllers = {
    'name': TextEditingController(),
    'profession': TextEditingController(),
    'whatsapp': TextEditingController(),
    'contact2': TextEditingController(), // Lead Contact 2
    'remark': TextEditingController(),     // Lead Remark
    'room': TextEditingController(),       // Room Number
  };

  String _company = "A Tech Developers"; 
  String _subCompany = "P2";
  String _address = "Mumbai"; // Lead Address
  String _scheme = "Regular";
  String _living = "";
  String? _bhk;
  String? _demo = "N";
  String? _leadStatus;
  String? _leadType;
  String? _leadSource;
  String? _advisor;
  int _downPayment = 0;
  double _rate = 0;
  double _finalAmount = 0;
  
  DateTime? _bookingDate;
  TimeOfDay? _freeTime;
  
  // --- NAVIGATION & DATA COLLECTION ---

  Map<String, dynamic> _collectPage1Data() {
    return {
      'leadName': _controllers['name']!.text.trim(),
      'leadProfession': _controllers['profession']!.text.trim(),
      'leadWhatsapp': _controllers['whatsapp']!.text.trim(),
      'companySelected': _company,
      'subCompany': _subCompany,
      'bookingDate': _bookingDate?.toIso8601String(),
      'freeTime': _freeTime != null ? '${_freeTime!.hour}:${_freeTime!.minute}' : '',
      
      // Page 2 fields temporarily included for completeness, even if empty
      'leadContact2': _controllers['contact2']!.text.trim(),
      'leadAddress': _address,
      'leadType': _leadType,
      'leadStatus': _leadStatus,
      'leadSource': _leadSource,
      'leadRemark': _controllers['remark']!.text.trim(),
    };
  }

  void _saveAndNavigateToOtherDetails() {
    // Basic validation for mandatory Page 1 fields
    if (_controllers['name']!.text.isEmpty ||
        _controllers['whatsapp']!.text.isEmpty) {
      _showDialog("Error", "Please fill in Lead Name and Lead Whatsapp No. before proceeding.");
      return;
    }
    // Navigate to the next page, passing collected data
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => OtherDetailsPage(
        page1Data: _collectPage1Data(),
        onBackPressed: (ctx) => Navigator.pop(ctx), 
      )),
    );
  }

  // --- UTILS & HELPERS ---
  @override
  void initState() {
    super.initState();
    _bookingDate = DateTime.now();
    _freeTime = TimeOfDay.now();
    // Initialize required dropdowns/chips
    if (_leadStatuses.isNotEmpty) _leadStatus = _leadStatuses.first;
    if (_availableLeadTypes.isNotEmpty) _leadType = _availableLeadTypes.first;
  }
  @override
  void dispose() {
    _controllers.values.forEach((c) => c.dispose());
    super.dispose();
  }
  
  String _fmtDate(DateTime d) => "${d.day} ${['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][d.month - 1]} ${d.year}";
  String _fmtTime(TimeOfDay t) => "${t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod}:${t.minute.toString().padLeft(2, '0')} ${t.period == DayPeriod.am ? 'AM' : 'PM'}";

  void _showDialog(String title, String msg, {bool pop2 = false}) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text(title), content: Text(msg), actions: [
        TextButton(child: const Text("OK"), onPressed: () => Navigator.pop(ctx)),
      ],
    ));
  }

  Widget _buildLabel(String label, {bool required = false}) => Text(required ? "$label*" : label, style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w600));
  
  Widget _buildField(String label, TextEditingController ctrl, {TextInputType type = TextInputType.text, bool required = true, int lines = 1}) => Padding(padding: EdgeInsets.only(bottom: AppSpacing.md), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_buildLabel(label, required: required), SizedBox(height: AppSpacing.xs), Container(height: lines == 1 ? 50 : 20.0 * lines + 30, decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.sm)), child: TextField(controller: ctrl, keyboardType: type, maxLines: lines, style: AppTextStyles.body2, decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8), border: InputBorder.none)))]));
  
  Widget _buildDropdown(String label, String? val, List<String> opts, Function(String) onChange, {bool required = true}) {
    String? safeValue = (val != null && opts.contains(val)) ? val : null;
    
    return Padding(padding: EdgeInsets.only(bottom: AppSpacing.md), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _buildLabel(label, required: required), 
        SizedBox(height: AppSpacing.xs), 
        Container(height: 50, decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.sm)), 
          child: Padding(padding: EdgeInsets.symmetric(horizontal: AppSpacing.md), 
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true, 
                value: safeValue, 
                hint: Text("Select ${label.replaceAll('*', '')}", style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary)), 
                onChanged: (v) => setState(() => onChange(v!)), 
                style: AppTextStyles.body2, 
                items: opts.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList()
              )
            )
          )
        )
    ]));
  }

  Widget _chips(List<String> opts, String? sel, Function(String) onSel,
      {bool isStatus = false}) {
    double getChipWidth(String o) {
      if (isStatus || o == "RP" || o == "Out") return 72;
      return 98;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.md),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: opts.map((o) {
          bool isSel = sel == o;
          return GestureDetector(
            onTap: () => onSel(o),
            child: Container(
              width: getChipWidth(o),
              height: 42,
              decoration: BoxDecoration(
                  color: isSel ? AppColors.primary.withOpacity(0.9) : Colors.transparent,
                  border: Border.all(
                      color: isSel ? AppColors.primaryDark : AppColors.border),
                  borderRadius: BorderRadius.circular(AppRadius.sm)),
              child: Center(
                child: Text(
                  o,
                  style: AppTextStyles.body2.copyWith(
                    color: isSel ? AppColors.textOnYellow : AppColors.textSecondary,
                    fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSimpleChipHeader(String label, {bool required = true}) {
      return Padding(
        padding: EdgeInsets.only(bottom: AppSpacing.xs),
        child: _buildLabel(label, required: required)
      );
  }

  Widget _buildDateTimePicker(String label) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _buildLabel(label, required: true),
        SizedBox(height: AppSpacing.xs),
        Row(children: [
          Expanded(
            child: GestureDetector(
              onTap: () async {
                DateTime initial = _bookingDate ?? DateTime.now();
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: initial,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => _bookingDate = picked);
              },
              child: Container(
                height: 50,
                decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.sm)),
                alignment: Alignment.centerLeft,
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text(
                  _bookingDate != null ? _fmtDate(_bookingDate!) : 'Select Date',
                  style: AppTextStyles.body2,
                ),
              ),
            ),
          ),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: GestureDetector(
              onTap: () async {
                final TimeOfDay initial = _freeTime ?? TimeOfDay.now();
                final TimeOfDay? picked = await showTimePicker(
                  context: context,
                  initialTime: initial,
                );
                if (picked != null) setState(() => _freeTime = picked);
              },
              child: Container(
                height: 50,
                decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.sm)),
                alignment: Alignment.centerLeft,
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text(
                  _freeTime != null ? _fmtTime(_freeTime!) : 'Select Time',
                  style: AppTextStyles.body2,
                ),
              ),
            ),
          ),
        ]),
      ]),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary, 
        elevation: 0,
        title: Row(children: [
          Text("ATECH", style: AppTextStyles.h4.copyWith(color: AppColors.textOnYellow)),
          SizedBox(width: AppSpacing.sm),
          Text("Sales App Form", style: AppTextStyles.h4.copyWith(color: AppColors.textOnYellow))
        ]),
        leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textOnYellow),
            onPressed: () => Navigator.pop(context)),
        
        // --- TABS (Visual - Page 1 Active) ---
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48.0),
          child: Container(
            color: AppColors.surface, 
            padding: const EdgeInsets.only(left: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.primary, width: 3))),
                  child: Text("Page 1", style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.bold, color: AppColors.primaryDark)),
                ),
                SizedBox(width: AppSpacing.lg),
                Text("Other Details", style: AppTextStyles.body1.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
        ),
      ),
      
      // --- BODY CONTENT (ALL FIELDS REQUESTED) ---
      body: SingleChildScrollView(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- PAGE 1 FIELDS ---
            _buildDateTimePicker("Date & Time"),
            _buildDropdown("Company", _company, ["A Tech Developers"], (v) => _company = v),
            _buildDropdown("Sub Company", _subCompany, _subs, (v) => _subCompany = v, required: false),
            _buildField("Lead Name", _controllers['name']!),
            _buildField("Lead Profession", _controllers['profession']!, required: false),
            
            // Lead Whatsapp No. (Last field of the first screenshot)
            _buildField("Lead Whatsapp No.", _controllers['whatsapp']!, type: TextInputType.phone),
            
            // --- ADDED FIELDS BELOW WHATSAPP NO. ---

            // Lead Contact 2
            _buildField("Lead Contact 2", _controllers['contact2']!, type: TextInputType.phone, required: false),

            // Lead Address (Dropdown)
            _buildDropdown("Lead Address", _address, _addresses, (v) => _address = v, required: false),

            // Lead Type Chips (Required)
            _buildSimpleChipHeader("Lead Type"),
            _chips(_availableLeadTypes, _leadType, (v) => setState(() => _leadType = v)),

            // Lead Status Chips (Required)
            _buildSimpleChipHeader("Lead Status"),
            _chips(_leadStatuses, _leadStatus, (v) => setState(() => _leadStatus = v), isStatus: true),

            // Lead Source Dropdown (Required)
            _buildDropdown("Lead Source", _leadSource, _leadSources, (v) => _leadSource = v),
            
            // Lead Remark (Multi-line field, FIXED)
            _buildField("Lead Remark", _controllers['remark']!, required: false, lines: 3),
            
            // --- ADDITIONAL ORIGINAL FIELDS (Optional, added for completeness) ---

            SizedBox(height: 80), 
          ],
        ),
      ),
      
      // --- BOTTOM NAVIGATION BAR ---
      bottomNavigationBar: Container(
        height: 80,
        color: AppColors.surface,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel", style: AppTextStyles.body1.copyWith(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: _saveAndNavigateToOtherDetails, // Navigates to Page 2
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary, 
                foregroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text("Next", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}