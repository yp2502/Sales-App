import 'package:addmission_app/fifth_page/other_details_currentstaff.dart';
import 'package:flutter/material.dart';

class CurrentStaffForm extends StatefulWidget {
  const CurrentStaffForm({Key? key}) : super(key: key);

  @override
  _CurrentStaffFormState createState() => _CurrentStaffFormState();
}

class _CurrentStaffFormState extends State<CurrentStaffForm> with SingleTickerProviderStateMixin {
  TabController? _tabController;
  String? selectedGender;
  String? selectedCompany;
  String? selectedWorkStatus;
  
  final List<String> companies = ['A Tech Developers', 'A Tech Educations', 'A Tech IT Company', 'Future Interior', 'HLP Activity Centre', 'HLP High School', 'Others'];
  final List<String> workStatuses = ['Full Time', 'Part Time', 'Contract', 'Intern', 'Freelance'];
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }
  
  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  void _navigateToNextTab() {
    if (_tabController!.index < _tabController!.length - 1) {
      _tabController!.animateTo(_tabController!.index + 1);
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.of(context).pop()),
        title: Row(
          children: [
            Text("ATECH", style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(width: 8),
            Text("Current Staff Form", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500, fontSize: 16)),
          ],
        ),
        bottom: _tabController != null ? PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: TabBar(
            controller: _tabController,
            labelColor: Colors.black,
            indicatorColor: Theme.of(context).colorScheme.primary,
            tabs: const [Tab(text: "Details"), Tab(text: "Other Details")],
          ),
        ) : null,
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildDetailsTabContent(), OtherDetailsPage()],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(onPressed: () {}, child: const Text('Cancel', style: TextStyle(color: Colors.black, fontSize: 16))),
            TextButton(onPressed: _navigateToNextTab, child: const Text('Next', style: TextStyle(color: Colors.blue, fontSize: 16, fontWeight: FontWeight.bold))),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsTabContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRequiredFieldLabel("ID"),
          _buildTextField(hint: "", initialValue: "169"),
          SizedBox(height: 16),
          Text("Images", style: TextStyle(fontSize: 16, color: Colors.black87)),
          SizedBox(height: 8),
          _buildImageField(),
          SizedBox(height: 16),
          _buildRequiredFieldLabel("First Name"),
          _buildTextField(hint: ""),
          SizedBox(height: 16),
          Text("Middle Name", style: TextStyle(fontSize: 16, color: Colors.black87)),
          SizedBox(height: 8),
          _buildTextField(hint: ""),
          SizedBox(height: 16),
          _buildRequiredFieldLabel("Last Name"),
          _buildTextField(hint: ""),
          SizedBox(height: 16),
          _buildRequiredFieldLabel("Names"),
          _buildTextField(hint: ""),
          SizedBox(height: 16),
          _buildRequiredFieldLabel("Contacts 1"),
          _buildTextField(hint: ""),
          SizedBox(height: 16),
          Text("Contacts 2", style: TextStyle(fontSize: 16, color: Colors.black87)),
          SizedBox(height: 8),
          _buildTextField(hint: ""),
          SizedBox(height: 16),
          Text("Emails", style: TextStyle(fontSize: 16, color: Colors.black87)),
          SizedBox(height: 8),
          _buildTextField(hint: ""),
          SizedBox(height: 16),
          _buildRequiredFieldLabel("Gender"),
          SizedBox(height: 8),
          _buildGenderSelection(),
          SizedBox(height: 16),
          Text("Company Employed", style: TextStyle(fontSize: 16, color: Colors.black87)),
          SizedBox(height: 8),
          _buildDropdownField(
            value: selectedCompany,
            items: companies,
            onChanged: (value) => setState(() { selectedCompany = value; }),
          ),
          SizedBox(height: 16),
          _buildRequiredFieldLabel("Work Status"),
          SizedBox(height: 8),
          _buildDropdownField(
            value: selectedWorkStatus,
            items: workStatuses,
            onChanged: (value) => setState(() { selectedWorkStatus = value; }),
          ),
        ],
      ),
    );
  }

  Widget _buildRequiredFieldLabel(String label) {
    return Row(
      children: [
        Text(label, style: TextStyle(fontSize: 16, color: Colors.black87)),
        Text("*", style: TextStyle(fontSize: 16, color: Colors.blue, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildTextField({String hint = "", String initialValue = ""}) {
    return Container(
      height: 50,
      decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
      child: TextFormField(
        initialValue: initialValue,
        decoration: InputDecoration(hintText: hint, contentPadding: EdgeInsets.symmetric(horizontal: 16), border: InputBorder.none),
      ),
    );
  }
  
  Widget _buildImageField() {
    return Container(
      height: 50,
      decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
      child: Center(child: Icon(Icons.camera_alt, color: Colors.grey)),
    );
  }

  Widget _buildGenderSelection() {
    return Row(
      children: ["Male", "Female", "Other"].map((gender) => Expanded(
        child: Padding(
          padding: EdgeInsets.only(right: gender != "Other" ? 8 : 0),
          child: GestureDetector(
            onTap: () => setState(() { selectedGender = gender; }),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(4),
                color: selectedGender == gender ? Colors.blue.withOpacity(0.1) : Colors.grey.withOpacity(0.05),
              ),
              child: Center(child: Text(gender, style: TextStyle(color: Colors.black87))),
            ),
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildDropdownField({String? value, required List<String> items, required ValueChanged<String?> onChanged}) {
    return Container(
      height: 50,
      decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text("Select...", style: TextStyle(color: Colors.grey))),
          isExpanded: true,
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text(item)),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}