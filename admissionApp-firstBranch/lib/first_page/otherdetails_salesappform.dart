import 'package:flutter/material.dart';
import 'package:addmission_app/services/database.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OtherDetailsPage extends StatefulWidget {
  final Map<String, dynamic> page1Data;
  final Function(BuildContext) onBackPressed;
  const OtherDetailsPage({Key? key, required this.page1Data, required this.onBackPressed}) : super(key: key);
  @override State<OtherDetailsPage> createState() => _OtherDetailsPageState();
}

class _OtherDetailsPageState extends State<OtherDetailsPage> {
  final Map<String, String?> selections = {};
  final Map<String, TextEditingController> controllers = {
    'leadEmail': TextEditingController(),
    'leadCompany': TextEditingController(),
    'leadAddressOther': TextEditingController(),
    'nowLivingIn': TextEditingController(),
    'downPayment': TextEditingController(),
    'finalAmount': TextEditingController(),
    'monthlyIncome': TextEditingController(),
    'bookingDate': TextEditingController(),
    'freeTime': TextEditingController(),
    'cameWith': TextEditingController(),
    'dateOfBirth': TextEditingController(),
    'visitingCard': TextEditingController(),
  };

  final Map<String, List<String>> options = {
    'downPayment': ['3L', '5L', '10L', '15L', '20L', '25L', '30L', '40L', '50L'],
    'majorProblem': ['Budget Issue', 'Location Issue', 'Documentation Issue', 'Family Issue', 'Other'],
    'majorRequirement': ['Immediate Possession', 'Good Location', 'Budget Friendly', 'Good Amenities', 'Other'],
    'advisor': ['Yukta Patil', 'Rahul Sharma', 'Priya Singh', 'Amit Kumar', 'Other'],
    'reachedBy': ['Yukta Patil', 'Phone Call', 'Email', 'Walk-in', 'Referral', 'Other'],
    'caller': ['Yukta Patil', 'Self', 'Family Member', 'Friend', 'Other'],
  };

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Pre-populate fields from page1Data if they exist
    _populateFieldsFromPage1Data();
  }

  void _populateFieldsFromPage1Data() {
    if (widget.page1Data.containsKey('leadEmail')) {
      controllers['leadEmail']?.text = widget.page1Data['leadEmail'] ?? '';
    }
    if (widget.page1Data.containsKey('leadCompany')) {
      controllers['leadCompany']?.text = widget.page1Data['leadCompany'] ?? '';
    }
    // Add more pre-population as needed
  }

  Widget buildOptionRow(String key, List<String> opts) => Row(
    children: opts.map((opt) => Expanded(
      child: Container(
        margin: EdgeInsets.only(right: opt == opts.last ? 0 : 8),
        child: GestureDetector(
          onTap: () => setState(() => selections[key] = opt),
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              border: Border.all(color: selections[key] == opt ? Colors.blue : Colors.grey, width: selections[key] == opt ? 2 : 1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Center(child: Text(opt, style: TextStyle(fontSize: 14), textAlign: TextAlign.center)),
          ),
        ),
      ),
    )).toList(),
  );

  Widget buildDropdown(String label, String key, List<String> opts) => Container(
    decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(4)),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButton<String>(
        value: selections[key], hint: Text(label), isExpanded: true, underline: SizedBox(),
        icon: Icon(Icons.arrow_drop_down, color: Colors.grey),
        items: opts.map((v) => DropdownMenuItem<String>(value: v, child: Text(v))).toList(),
        onChanged: (v) => setState(() => selections[key] = v),
      ),
    ),
  );

  Widget buildField(String label, String key, {TextInputType? type, bool readOnly = false, VoidCallback? onTap}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: TextStyle(fontSize: 16, color: Colors.black)),
      SizedBox(height: 8),
      TextFormField(
        controller: controllers[key],
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          hintText: type == TextInputType.number ? "0" : null,
          suffixIcon: readOnly ? Icon(Icons.calendar_today, color: Colors.grey) : null,
        ),
        keyboardType: type, readOnly: readOnly, onTap: onTap,
      ),
      SizedBox(height: 12),
    ],
  );

  Future<void> pickDate(String key, {bool isBirthDate = false}) async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: isBirthDate ? DateTime.now().subtract(Duration(days: 365 * 25)) : DateTime.now(),
      firstDate: isBirthDate ? DateTime(1950) : DateTime(2000),
      lastDate: isBirthDate ? DateTime.now() : DateTime(2101),
    );
    if (date != null) controllers[key]!.text = "${date.day}/${date.month}/${date.year}";
  }

  Future<void> saveFormData() async {
    setState(() {
      _isSaving = true;
    });

    try {
      // Generate unique document ID
      String documentId = DateTime.now().millisecondsSinceEpoch.toString();
      
      // Combine all data from both pages with consistent field names
      Map<String, dynamic> completeFormData = {
        // Essential fields for display (use consistent naming)
        'id': documentId,
        'name': widget.page1Data['leadName'] ?? widget.page1Data['Name'] ?? 'Unknown Name',
        'contact': widget.page1Data['leadContact'] ?? widget.page1Data['Contact'] ?? '',
        'email': controllers['leadEmail']?.text ?? widget.page1Data['leadEmail'] ?? '',
        
        // Page 1 data (keep original structure too for compatibility)
        ...widget.page1Data,
        
        // Page 2 text field data
        'leadEmail': controllers['leadEmail']?.text ?? '',
        'leadCompany': controllers['leadCompany']?.text ?? '',
        'leadAddressOther': controllers['leadAddressOther']?.text ?? '',
        'nowLivingIn': controllers['nowLivingIn']?.text ?? '',
        'finalAmount': controllers['finalAmount']?.text ?? '',
        'monthlyIncome': controllers['monthlyIncome']?.text ?? '',
        'bookingDate': controllers['bookingDate']?.text ?? '',
        'freeTime': controllers['freeTime']?.text ?? '',
        'cameWith': controllers['cameWith']?.text ?? '',
        'dateOfBirth': controllers['dateOfBirth']?.text ?? '',
        
        // Page 2 selection data
        'selectedGender': selections['gender'],
        'selectedDemoDone': selections['demoDone'],
        'selectedNeedsBHK': selections['needsBHK'],
        'selectedDownPayment': selections['downPayment'],
        'selectedMajorProblem': selections['majorProblem'],
        'selectedMajorRequirement': selections['majorRequirement'],
        'selectedReligion': selections['religion'],
        'selectedAdvisor': selections['advisor'],
        'selectedReachedBy': selections['reachedBy'],
        'selectedCaller': selections['caller'],
        
        // Additional metadata
        'formCompletedAt': DateFormat('MM/dd/yyyy hh:mm a').format(DateTime.now()),
        'date_time': DateFormat('MM/dd/yyyy hh:mm a').format(DateTime.now()),
        'leadType': 'LA All',
        'status': 'Active',
        'createdAt': FieldValue.serverTimestamp(),
      };

      print("Saving complete form data: ${completeFormData.toString()}");
      print("Document ID: $documentId");

      // Save directly to Firestore for immediate consistency
      await FirebaseFirestore.instance
          .collection("students")
          .doc(documentId)
          .set(completeFormData);

      print("Document saved successfully to Firestore");
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Lead saved successfully!"),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

      // Wait a moment for the save to complete
      await Future.delayed(Duration(milliseconds: 500));

      // Navigate back to home - pop all the way back
      Navigator.popUntil(context, (route) => route.isFirst);
      
    } catch (error) {
      print('Error saving form data: $error');
      
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error saving lead: $error"),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white, 
        elevation: 0,
        title: Row(children: [
          Text("ATech", style: TextStyle(color: Colors.blue, fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(width: 8),
          Text("Sales App Form", style: TextStyle(color: Colors.black, fontSize: 18)),
        ]),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black), 
          onPressed: () => Navigator.pop(context)
        ),
      ),
      body: Column(children: [
        // Page indicator
        Container(
          color: Colors.grey[100],
          child: Row(children: [
            Expanded(child: Container(
              padding: EdgeInsets.symmetric(vertical: 12), 
              child: Center(child: Text("Page 1", style: TextStyle(fontSize: 16, color: Colors.grey[600])))
            )),
            Expanded(child: Container(
              padding: EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white, 
                border: Border(bottom: BorderSide(color: Colors.blue, width: 2))
              ),
              child: Center(child: Text("Other Details", style: TextStyle(fontSize: 16, color: Colors.black, fontWeight: FontWeight.w500))),
            )),
          ]),
        ),
        
        // Form content
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                buildField("Lead Email", "leadEmail", type: TextInputType.emailAddress),
                
                Text("Gender", style: TextStyle(fontSize: 16, color: Colors.black)), 
                SizedBox(height: 8),
                buildOptionRow("gender", ["Male", "Female", "Others"]), 
                SizedBox(height: 12),
                
                Text("Demo Done", style: TextStyle(fontSize: 16, color: Colors.black)), 
                SizedBox(height: 8),
                buildOptionRow("demoDone", ["N", "Y"]), 
                SizedBox(height: 12),
                
                buildField("Now Living In", "nowLivingIn"),
                
                Text("Needs BHK", style: TextStyle(fontSize: 16, color: Colors.black)), 
                SizedBox(height: 8),
                buildOptionRow("needsBHK", ["1RK", "1BHK", "2BHK", "3BHK"]), 
                SizedBox(height: 12),
                
                Text("Down Payment", style: TextStyle(fontSize: 16, color: Colors.black)), 
                SizedBox(height: 8),
                buildOptionRow("downPayment", options['downPayment']!.sublist(0, 7)), 
                SizedBox(height: 4),
                Row(children: [
                  ...options['downPayment']!.sublist(7).map((opt) => Expanded(
                    child: Container(
                      margin: EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => selections['downPayment'] = opt),
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: selections['downPayment'] == opt ? Colors.blue : Colors.grey, 
                              width: selections['downPayment'] == opt ? 2 : 1
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Center(child: Text(opt, style: TextStyle(fontSize: 14), textAlign: TextAlign.center)),
                        ),
                      ),
                    ),
                  )).take(2),
                  Expanded(flex: 3, child: SizedBox()),
                ]), 
                SizedBox(height: 12),
                
                buildField("Final Amount", "finalAmount", type: TextInputType.number),
                buildField("Monthly Income", "monthlyIncome", type: TextInputType.number),
                
                Text("Major Problem", style: TextStyle(fontSize: 16, color: Colors.black)), 
                SizedBox(height: 8),
                buildDropdown("Select Problem", "majorProblem", options['majorProblem']!), 
                SizedBox(height: 12),
                
                Text("Major Requirement", style: TextStyle(fontSize: 16, color: Colors.black)), 
                SizedBox(height: 8),
                buildDropdown("Select Requirement", "majorRequirement", options['majorRequirement']!), 
                SizedBox(height: 12),
                
                buildField("Booking Date", "bookingDate", readOnly: true, onTap: () => pickDate("bookingDate")),
                buildField("Free Time", "freeTime"),
                buildField("Came With", "cameWith"),
                buildField("Date of Birth", "dateOfBirth", readOnly: true, onTap: () => pickDate("dateOfBirth", isBirthDate: true)),
                
                Text("Religion", style: TextStyle(fontSize: 16, color: Colors.black)), 
                SizedBox(height: 8),
                buildOptionRow("religion", ["Hindu", "Others"]), 
                SizedBox(height: 12),
                
                Row(
                  children: [
                    Text("Advisor", style: TextStyle(fontSize: 16, color: Colors.black)), 
                    Text(" *", style: TextStyle(fontSize: 16, color: Colors.red)),
                  ],
                ),
                SizedBox(height: 8),
                buildDropdown("Select Advisor", "advisor", options['advisor']!), 
                SizedBox(height: 12),
                
                Text("Reached By", style: TextStyle(fontSize: 16, color: Colors.black)), 
                SizedBox(height: 8),
                buildDropdown("Select Reached By", "reachedBy", options['reachedBy']!), 
                SizedBox(height: 12),
                
                Text("Caller", style: TextStyle(fontSize: 16, color: Colors.black)), 
                SizedBox(height: 8),
                buildDropdown("Select Caller", "caller", options['caller']!), 
                SizedBox(height: 12),
                
                Text("Visiting Card Front", style: TextStyle(fontSize: 16, color: Colors.black)), 
                SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    // TODO: Implement image picker functionality
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Image picker coming soon!")),
                    );
                  },
                  child: Container(
                    height: 100, 
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey), 
                      borderRadius: BorderRadius.circular(4)
                    ),
                    child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.camera_alt, size: 30, color: Colors.grey[600]),
                      SizedBox(height: 4),
                      Text("Tap to add image", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                    ])),
                  ),
                ), 
                SizedBox(height: 16),
              ]),
            ),
          ),
        ),
        
        // Bottom buttons
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 3,
                offset: Offset(0, -1),
              ),
            ],
          ),
          child: Row(children: [
            Expanded(
              child: TextButton(
                onPressed: () => Navigator.pop(context), 
                child: Text("Prev", style: TextStyle(color: Colors.grey[600], fontSize: 16))
              )
            ),
            Expanded(
              child: TextButton(
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                }, 
                child: Text("Cancel", style: TextStyle(color: Colors.grey[600], fontSize: 16))
              )
            ),
            Expanded(
              child: ElevatedButton(
                onPressed: _isSaving ? null : saveFormData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue, 
                  padding: EdgeInsets.symmetric(vertical: 12), 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  disabledBackgroundColor: Colors.grey,
                ),
                child: _isSaving 
                  ? SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text("Save", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
              )
            ),
          ]),
        ),
      ]),
    );
  }

  @override
  void dispose() {
    // Dispose controllers to prevent memory leaks
    controllers.values.forEach((controller) => controller.dispose());
    super.dispose();
  }
}