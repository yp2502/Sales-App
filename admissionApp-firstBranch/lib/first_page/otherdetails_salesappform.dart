import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OtherDetailsPage extends StatefulWidget {
  final Map<String, dynamic> page1Data;
  final Function(BuildContext) onBackPressed;
  const OtherDetailsPage({Key? key, required this.page1Data, required this.onBackPressed}) : super(key: key);
  @override State<OtherDetailsPage> createState() => _OtherDetailsPageState();
}

class _OtherDetailsPageState extends State<OtherDetailsPage> {
  final Map<String, String?> _sel = {};
  final Map<String, TextEditingController> _ctrl = {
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

  final Map<String, List<String>> _opts = {
    'downPayment': ['3L', '5L', '10L', '15L', '20L', '25L', '30L', '40L', '50L'],
    'majorProblem': ['Budget Issue', 'Location Issue', 'Documentation Issue', 'Family Issue', 'Other'],
    'majorRequirement': ['Immediate Possession', 'Good Location', 'Budget Friendly', 'Good Amenities', 'Other'],
    'advisor': ['Yukta Patil', 'Rahul Sharma', 'Priya Singh', 'Amit Kumar', 'Other'],
    'reachedBy': ['Yukta Patil', 'Phone Call', 'Email', 'Walk-in', 'Referral', 'Other'],
    'caller': ['Yukta Patil', 'Self', 'Family Member', 'Friend', 'Other'],
  };

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.page1Data.containsKey('leadEmail')) _ctrl['leadEmail']?.text = widget.page1Data['leadEmail'] ?? '';
    if (widget.page1Data.containsKey('leadCompany')) _ctrl['leadCompany']?.text = widget.page1Data['leadCompany'] ?? '';
  }

  Widget _optRow(String key, List<String> opts) => Row(
    children: opts.map((opt) => Expanded(
      child: Container(
        margin: EdgeInsets.only(right: opt == opts.last ? 0 : 8),
        child: GestureDetector(
          onTap: () => setState(() => _sel[key] = opt),
          child: Container(
            height: 40,
            decoration: BoxDecoration(border: Border.all(color: _sel[key] == opt ? Colors.blue : Colors.grey, width: _sel[key] == opt ? 2 : 1), borderRadius: BorderRadius.circular(4)),
            child: Center(child: Text(opt, style: TextStyle(fontSize: 14), textAlign: TextAlign.center)),
          ),
        ),
      ),
    )).toList(),
  );

  Widget _dropdown(String label, String key, List<String> opts) => Container(
    decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(4)),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButton<String>(
        value: _sel[key], hint: Text(label), isExpanded: true, underline: SizedBox(),
        icon: Icon(Icons.arrow_drop_down, color: Colors.grey),
        items: opts.map((v) => DropdownMenuItem<String>(value: v, child: Text(v))).toList(),
        onChanged: (v) => setState(() => _sel[key] = v),
      ),
    ),
  );

  Widget _field(String label, String key, {TextInputType? type, bool readOnly = false, VoidCallback? onTap}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: TextStyle(fontSize: 16, color: Colors.black)),
      SizedBox(height: 8),
      TextFormField(
        controller: _ctrl[key],
        decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12), hintText: type == TextInputType.number ? "0" : null, suffixIcon: readOnly ? Icon(Icons.calendar_today, color: Colors.grey) : null),
        keyboardType: type, readOnly: readOnly, onTap: onTap,
      ),
      SizedBox(height: 12),
    ],
  );

  Future<void> _pickDate(String key, {bool isBirth = false}) async {
    DateTime? d = await showDatePicker(context: context, initialDate: isBirth ? DateTime.now().subtract(Duration(days: 365 * 25)) : DateTime.now(), firstDate: isBirth ? DateTime(1950) : DateTime(2000), lastDate: isBirth ? DateTime.now() : DateTime(2101));
    if (d != null) _ctrl[key]!.text = "${d.day}/${d.month}/${d.year}";
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      String docId = DateTime.now().millisecondsSinceEpoch.toString();
      Map<String, dynamic> data = {
        'id': docId,
        'name': widget.page1Data['leadName'] ?? widget.page1Data['Name'] ?? 'Unknown Name',
        'contact': widget.page1Data['leadContact'] ?? widget.page1Data['Contact'] ?? '',
        'email': _ctrl['leadEmail']?.text ?? widget.page1Data['leadEmail'] ?? '',
        ...widget.page1Data,
        'leadEmail': _ctrl['leadEmail']?.text ?? '',
        'leadCompany': _ctrl['leadCompany']?.text ?? '',
        'leadAddressOther': _ctrl['leadAddressOther']?.text ?? '',
        'nowLivingIn': _ctrl['nowLivingIn']?.text ?? '',
        'finalAmount': _ctrl['finalAmount']?.text ?? '',
        'monthlyIncome': _ctrl['monthlyIncome']?.text ?? '',
        'bookingDate': _ctrl['bookingDate']?.text ?? '',
        'freeTime': _ctrl['freeTime']?.text ?? '',
        'cameWith': _ctrl['cameWith']?.text ?? '',
        'dateOfBirth': _ctrl['dateOfBirth']?.text ?? '',
        'selectedGender': _sel['gender'],
        'selectedDemoDone': _sel['demoDone'],
        'selectedNeedsBHK': _sel['needsBHK'],
        'selectedDownPayment': _sel['downPayment'],
        'selectedMajorProblem': _sel['majorProblem'],
        'selectedMajorRequirement': _sel['majorRequirement'],
        'selectedReligion': _sel['religion'],
        'selectedAdvisor': _sel['advisor'],
        'selectedReachedBy': _sel['reachedBy'],
        'selectedCaller': _sel['caller'],
        'formCompletedAt': DateFormat('MM/dd/yyyy hh:mm a').format(DateTime.now()),
        'date_time': DateFormat('MM/dd/yyyy hh:mm a').format(DateTime.now()),
        'leadType': 'LA All',
        'status': 'Active',
        'createdAt': FieldValue.serverTimestamp(),
      };
      print("Saving: ${data.toString()}");
      print("Doc ID: $docId");
      await FirebaseFirestore.instance.collection("students").doc(docId).set(data);
      print("Saved successfully");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lead saved successfully!"), backgroundColor: Colors.green, duration: Duration(seconds: 2)));
      await Future.delayed(Duration(milliseconds: 500));
      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (e) {
      print('Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error saving lead: $e"), backgroundColor: Colors.red, duration: Duration(seconds: 3)));
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        title: Row(children: [Text("ATech", style: TextStyle(color: Colors.blue, fontSize: 18, fontWeight: FontWeight.bold)), SizedBox(width: 8), Text("Sales App Form", style: TextStyle(color: Colors.black, fontSize: 18))]),
        leading: IconButton(icon: Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context)),
      ),
      body: Column(children: [
        Container(
          color: Colors.grey[100],
          child: Row(children: [
            Expanded(child: Container(padding: EdgeInsets.symmetric(vertical: 12), child: Center(child: Text("Page 1", style: TextStyle(fontSize: 16, color: Colors.grey[600]))))),
            Expanded(child: Container(padding: EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.blue, width: 2))), child: Center(child: Text("Other Details", style: TextStyle(fontSize: 16, color: Colors.black, fontWeight: FontWeight.w500))))),
          ]),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _field("Lead Email", "leadEmail", type: TextInputType.emailAddress),
                Text("Gender", style: TextStyle(fontSize: 16, color: Colors.black)), SizedBox(height: 8),
                _optRow("gender", ["Male", "Female", "Others"]), SizedBox(height: 12),
                Text("Demo Done", style: TextStyle(fontSize: 16, color: Colors.black)), SizedBox(height: 8),
                _optRow("demoDone", ["N", "Y"]), SizedBox(height: 12),
                _field("Now Living In", "nowLivingIn"),
                Text("Needs BHK", style: TextStyle(fontSize: 16, color: Colors.black)), SizedBox(height: 8),
                _optRow("needsBHK", ["1RK", "1BHK", "2BHK", "3BHK"]), SizedBox(height: 12),
                Text("Down Payment", style: TextStyle(fontSize: 16, color: Colors.black)), SizedBox(height: 8),
                _optRow("downPayment", _opts['downPayment']!.sublist(0, 7)), SizedBox(height: 4),
                Row(children: [
                  ..._opts['downPayment']!.sublist(7).map((opt) => Expanded(child: Container(margin: EdgeInsets.only(right: 8), child: GestureDetector(onTap: () => setState(() => _sel['downPayment'] = opt), child: Container(height: 40, decoration: BoxDecoration(border: Border.all(color: _sel['downPayment'] == opt ? Colors.blue : Colors.grey, width: _sel['downPayment'] == opt ? 2 : 1), borderRadius: BorderRadius.circular(4)), child: Center(child: Text(opt, style: TextStyle(fontSize: 14), textAlign: TextAlign.center))))))).take(2),
                  Expanded(flex: 3, child: SizedBox()),
                ]), SizedBox(height: 12),
                _field("Final Amount", "finalAmount", type: TextInputType.number),
                _field("Monthly Income", "monthlyIncome", type: TextInputType.number),
                Text("Major Problem", style: TextStyle(fontSize: 16, color: Colors.black)), SizedBox(height: 8),
                _dropdown("Select Problem", "majorProblem", _opts['majorProblem']!), SizedBox(height: 12),
                Text("Major Requirement", style: TextStyle(fontSize: 16, color: Colors.black)), SizedBox(height: 8),
                _dropdown("Select Requirement", "majorRequirement", _opts['majorRequirement']!), SizedBox(height: 12),
                _field("Booking Date", "bookingDate", readOnly: true, onTap: () => _pickDate("bookingDate")),
                _field("Free Time", "freeTime"),
                _field("Came With", "cameWith"),
                _field("Date of Birth", "dateOfBirth", readOnly: true, onTap: () => _pickDate("dateOfBirth", isBirth: true)),
                Text("Religion", style: TextStyle(fontSize: 16, color: Colors.black)), SizedBox(height: 8),
                _optRow("religion", ["Hindu", "Others"]), SizedBox(height: 12),
                Row(children: [Text("Advisor", style: TextStyle(fontSize: 16, color: Colors.black)), Text(" *", style: TextStyle(fontSize: 16, color: Colors.red))]),
                SizedBox(height: 8),
                _dropdown("Select Advisor", "advisor", _opts['advisor']!), SizedBox(height: 12),
                Text("Reached By", style: TextStyle(fontSize: 16, color: Colors.black)), SizedBox(height: 8),
                _dropdown("Select Reached By", "reachedBy", _opts['reachedBy']!), SizedBox(height: 12),
                Text("Caller", style: TextStyle(fontSize: 16, color: Colors.black)), SizedBox(height: 8),
                _dropdown("Select Caller", "caller", _opts['caller']!), SizedBox(height: 12),
                Text("Visiting Card Front", style: TextStyle(fontSize: 16, color: Colors.black)), SizedBox(height: 8),
                GestureDetector(
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Image picker coming soon!"))),
                  child: Container(height: 100, decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(4)), child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.camera_alt, size: 30, color: Colors.grey[600]), SizedBox(height: 4), Text("Tap to add image", style: TextStyle(color: Colors.grey[600], fontSize: 12))]))),
                ), SizedBox(height: 16),
              ]),
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), spreadRadius: 1, blurRadius: 3, offset: Offset(0, -1))]),
          child: Row(children: [
            Expanded(child: TextButton(onPressed: () => Navigator.pop(context), child: Text("Prev", style: TextStyle(color: Colors.grey[600], fontSize: 16)))),
            Expanded(child: TextButton(onPressed: () => Navigator.popUntil(context, (route) => route.isFirst), child: Text("Cancel", style: TextStyle(color: Colors.grey[600], fontSize: 16)))),
            Expanded(
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, padding: EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), disabledBackgroundColor: Colors.grey),
                child: _saving ? SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white))) : Text("Save", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
              )
            ),
          ]),
        ),
      ]),
    );
  }

  @override
  void dispose() {
    _ctrl.values.forEach((c) => c.dispose());
    super.dispose();
  }
}