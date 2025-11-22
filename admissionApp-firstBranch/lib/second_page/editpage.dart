import 'package:addmission_app/services/database.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:intl/intl.dart';

class EditPage extends StatefulWidget {
  final Function(Map<String, dynamic>) onSave;
  final String? contactName;
  EditPage({required this.onSave, this.contactName});
  @override
  _EditPageState createState() => _EditPageState();
}

class _EditPageState extends State<EditPage> {
  String? _selectedCompany, _selectedLeadSource, _selectedPackage, _savedDateTime, _selectedStatus, _selectedAdvisor, _selectedReachedBy;
  File? _selectedImage;
  bool _isSaved = false, isLoading = true;
  bool? _addGST;
  final databaseMethods = DatabaseMethods();
  final _picker = ImagePicker();
  final _leadNameController = TextEditingController(), _leadCompanyController = TextEditingController(), _leadContact1Controller = TextEditingController(), _leadContact2Controller = TextEditingController(), _leadAddressController = TextEditingController(), _leadEmailController = TextEditingController(), _amountController = TextEditingController(), _leadRemarkController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.contactName != null) {
      _leadNameController.text = widget.contactName!;
      _loadSavedData();
    }
  }

  Future<void> _loadSavedData() async {
    setState(() => isLoading = true);
    try {
      Map<String, dynamic>? data = await databaseMethods.fetchStudentDetailById(widget.contactName!);
      if (data != null) {
        setState(() {
          _selectedCompany = data['company'];
          _leadNameController.text = data['name'] ?? widget.contactName ?? '';
          _leadCompanyController.text = data['leadCompany'] ?? '';
          _leadContact1Controller.text = data['contact'] ?? '';
          _leadContact2Controller.text = data['contact2'] ?? '';
          _leadAddressController.text = data['address'] ?? '';
          _leadEmailController.text = data['email'] ?? '';
          _selectedStatus = data['status'];
          _selectedLeadSource = data['leadSource'];
          _selectedPackage = data['package'];
          _selectedAdvisor = data['advisor'];
          _selectedReachedBy = data['reachedBy'];
          _addGST = data['gst'] ?? false;
          _amountController.text = data['amount']?.toString() ?? '';
          _leadRemarkController.text = data['leadRemark'] ?? '';
          _savedDateTime = data['date_time'];
          if (data['imagePath'] != null && data['imagePath'].isNotEmpty) _selectedImage = File(data['imagePath']);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading data')));
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _saveForm() async {
    String currentDateTime = DateFormat('MM/dd/yyyy hh:mm a').format(DateTime.now());
    Map<String, dynamic> formData = {'name': _leadNameController.text, 'date_time': currentDateTime, 'company': _selectedCompany ?? '', 'leadSource': _selectedLeadSource ?? '', 'package': _selectedPackage ?? '', 'imagePath': _selectedImage?.path ?? '', 'leadCompany': _leadCompanyController.text, 'contact': _leadContact1Controller.text, 'contact2': _leadContact2Controller.text, 'address': _leadAddressController.text, 'email': _leadEmailController.text, 'status': _selectedStatus ?? '', 'advisor': _selectedAdvisor ?? '', 'reachedBy': _selectedReachedBy ?? '', 'gst': _addGST ?? false, 'amount': _amountController.text, 'leadRemark': _leadRemarkController.text};
    try {
      await databaseMethods.updateStudentDetails(formData, widget.contactName ?? '');
      widget.onSave(formData);
      setState(() {
        _savedDateTime = currentDateTime;
        _isSaved = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Data saved successfully')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save data')));
    }
  }

  void _showCameraOptions(BuildContext ctx) => showModalBottomSheet(
    context: ctx,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(leading: Icon(Icons.camera_alt), title: Text('Take a photo'), onTap: () async { final img = await _picker.pickImage(source: ImageSource.camera); if (img != null) setState(() => _selectedImage = File(img.path)); Navigator.pop(ctx); }),
          ListTile(leading: Icon(Icons.photo_library), title: Text('Choose from existing'), onTap: () async { final img = await _picker.pickImage(source: ImageSource.gallery); if (img != null) setState(() => _selectedImage = File(img.path)); Navigator.pop(ctx); }),
          ListTile(leading: Icon(Icons.cancel), title: Text('Cancel'), onTap: () => Navigator.pop(ctx)),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Edit Page', style: TextStyle(color: Colors.white)), backgroundColor: Colors.black, iconTheme: IconThemeData(color: Colors.white)),
    body: SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDropdown('Company', _selectedCompany, ['Future interior', 'A Tech Construction Company', 'A Tech IT Company', 'A Tech Educations', 'A Tech Consultancy', 'HLP Activity Centre', 'HLP High School', 'Mango Villa Resort', 'A Tech Developers'], (v) => setState(() => _selectedCompany = v)),
          SizedBox(height: 10),
          Text('Visiting Card Front', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          GestureDetector(onTap: () => _showCameraOptions(context), child: Container(height: 50, decoration: BoxDecoration(border: Border.all(color: Colors.black), borderRadius: BorderRadius.circular(8)), child: Center(child: _selectedImage == null ? Icon(Icons.camera_alt, size: 30, color: Colors.grey) : Image.file(_selectedImage!, fit: BoxFit.cover, width: double.infinity)))),
          SizedBox(height: 10),
          Text('Date & Time', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          Container(width: double.infinity, padding: EdgeInsets.all(12), decoration: BoxDecoration(border: Border.all(color: Colors.black), borderRadius: BorderRadius.circular(8)), child: Text(_isSaved ? _savedDateTime ?? 'No Date & Time Saved Yet' : DateFormat('MM/dd/yyyy hh:mm a').format(DateTime.now()), style: TextStyle(fontSize: 16, color: Colors.grey))),
          SizedBox(height: 10),
          _buildTextField('Lead Name', _leadNameController, readOnly: true),
          _buildTextField('Lead Company', _leadCompanyController),
          _buildTextField('Lead Contact 1', _leadContact1Controller),
          _buildTextField('Lead Contact 2', _leadContact2Controller),
          _buildTextField('Lead Address', _leadAddressController),
          _buildTextField('Lead Email', _leadEmailController),
          SizedBox(height: 10),
          Text('Lead Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: ['Paid', 'Quote', 'Demo', 'Hot', 'Meet'].map((s) => _buildStatusButton(s)).toList()),
          SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: ['Pending', 'Sponsor', 'Thinking', 'RP', 'Out'].map((s) => _buildStatusButton(s)).toList()),
          SizedBox(height: 10),
          _buildDropdown('Lead Source', _selectedLeadSource, ['Poster Marketing', 'Referral', 'Walk In', 'Digital Marketing', 'Event', 'Justdial', 'FB', 'Website', 'Old Enquiry', 'Marketing', 'BNI', 'Google Ads', 'Housing.com', 'Google my business'], (v) => setState(() => _selectedLeadSource = v)),
          SizedBox(height: 10),
          _buildDropdown('Package', _selectedPackage, ['Flat Purchaser', 'Flat Seller', 'Bunglow Purchaser', 'Land Purchaser', 'Land Seller', 'Investor'], (v) => setState(() => _selectedPackage = v)),
          SizedBox(height: 10),
          Text('Amount', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          Container(width: double.infinity, padding: EdgeInsets.all(1), decoration: BoxDecoration(border: Border.all(color: Colors.black), borderRadius: BorderRadius.circular(8)), child: TextField(controller: _amountController, keyboardType: TextInputType.number, decoration: InputDecoration(border: InputBorder.none))),
          SizedBox(height: 10),
          _buildDropdown('Advisor', _selectedAdvisor, ['John Doe', 'Jane Smith', 'Mike Johnson', 'Sarah Williams', 'David Brown'], (v) => setState(() => _selectedAdvisor = v)),
          SizedBox(height: 10),
          _buildDropdown('Reached By', _selectedReachedBy, ['Phone', 'Email', 'WhatsApp', 'In Person', 'Video Call'], (v) => setState(() => _selectedReachedBy = v)),
          SizedBox(height: 10),
          Text('Add GST', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          Row(children: [Expanded(child: ElevatedButton(onPressed: () => setState(() => _addGST = true), style: ElevatedButton.styleFrom(backgroundColor: _addGST == true ? Colors.blue : Colors.grey[300], foregroundColor: _addGST == true ? Colors.white : Colors.black), child: Text('YES'))), SizedBox(width: 10), Expanded(child: ElevatedButton(onPressed: () => setState(() => _addGST = false), style: ElevatedButton.styleFrom(backgroundColor: _addGST == false ? Colors.blue : Colors.grey[300], foregroundColor: _addGST == false ? Colors.white : Colors.black), child: Text('NO')))]),
          SizedBox(height: 10),
          Text('Lead Remark', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          Container(width: double.infinity, padding: EdgeInsets.all(1), decoration: BoxDecoration(border: Border.all(color: Colors.black), borderRadius: BorderRadius.circular(8)), child: TextField(controller: _leadRemarkController, decoration: InputDecoration(border: InputBorder.none))),
          SizedBox(height: 10),
          Row(children: [Expanded(child: ElevatedButton(onPressed: _loadSavedData, child: Text('Cancel'), style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white))), SizedBox(width: 10), Expanded(child: ElevatedButton(onPressed: () { _saveForm(); Navigator.pop(context); }, child: Text("Done"), style: ElevatedButton.styleFrom(foregroundColor: Colors.black, backgroundColor: Colors.white, side: BorderSide(color: Colors.black))))]),
        ],
      ),
    ),
  );

  Widget _buildTextField(String label, TextEditingController controller, {bool readOnly = false}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      SizedBox(height: 10),
      Container(width: double.infinity, padding: EdgeInsets.all(1), decoration: BoxDecoration(border: Border.all(color: Colors.black), borderRadius: BorderRadius.circular(8)), child: TextField(controller: controller, readOnly: readOnly, enabled: !readOnly, decoration: InputDecoration(border: InputBorder.none, fillColor: readOnly ? Colors.grey[200] : null, filled: readOnly))),
      SizedBox(height: 10),
    ],
  );

  Widget _buildStatusButton(String s) => ElevatedButton(onPressed: () => setState(() => _selectedStatus = s), style: ElevatedButton.styleFrom(backgroundColor: _selectedStatus == s ? Colors.blue : Colors.grey[300]), child: Text(s));

  Widget _buildDropdown(String label, String? value, List<String> items, Function(String?) onChange) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      SizedBox(height: 10),
      GestureDetector(
        onTap: () => showModalBottomSheet(
          context: context,
          builder: (ctx) => StatefulBuilder(
            builder: (ctx, setModalState) => Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Select $label', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  Expanded(child: ListView(children: items.map((item) => ListTile(leading: Container(width: 20, height: 20, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.black), color: value == item ? Colors.black : Colors.transparent)), title: Text(item), onTap: () { setModalState(() => value = item); setState(() => onChange(item)); })).toList())),
                  Divider(),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [ElevatedButton(onPressed: () { setModalState(() => value = null); setState(() => onChange(null)); Navigator.pop(ctx); }, child: Text("Clear"), style: ElevatedButton.styleFrom(foregroundColor: Colors.black, backgroundColor: Colors.white, side: BorderSide(color: Colors.black))), ElevatedButton(onPressed: () => Navigator.pop(ctx), child: Text("Done"), style: ElevatedButton.styleFrom(foregroundColor: Colors.black, backgroundColor: Colors.white, side: BorderSide(color: Colors.black)))]),
                  SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
        child: Container(padding: EdgeInsets.all(10), decoration: BoxDecoration(border: Border.all(color: Colors.black), borderRadius: BorderRadius.circular(8)), child: Row(children: [Text(value ?? 'Select $label', style: TextStyle(fontSize: 16)), Spacer(), Icon(Icons.arrow_drop_down)])),
      ),
    ],
  );
}