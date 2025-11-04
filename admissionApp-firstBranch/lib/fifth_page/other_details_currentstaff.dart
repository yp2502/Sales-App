import 'package:flutter/material.dart';

class OtherDetailsPage extends StatefulWidget {
  const OtherDetailsPage({Key? key}) : super(key: key);

  @override
  State<OtherDetailsPage> createState() => _OtherDetailsPageState();
}

class _OtherDetailsPageState extends State<OtherDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final _controllers = {
    'remark': TextEditingController(),
    'nameCompany': TextEditingController(),
    'departmentPost': TextEditingController(),
    'height': TextEditingController(),
    'weight': TextEditingController(),
    'qualifications': TextEditingController(),
    'posts2': TextEditingController(),
    'posts3': TextEditingController(),
  };
  
  // Form data
  final _formData = {
    'bankDetailsSubmitted': 'N',
    'aadhaarSubmitted': 'N',
    'panCardSubmitted': 'N',
    'marriedStatus': 'NO',
    'numberOfChildren': 0,
    'updateValue': 0,
    'workExperience': 0,
    'yearsWithUs': '0 years 0 months',
    'rating': 0,
    'appRole': 'Staff',
    'selectedStaffCompany': null,
    'selectedDepartment': null,
    'selectedPost': null,
    'selectedFinalReference': null,
    'selectedLocation': null,
    'startWorkingDate': null,
    'dateOfJoining': null,
    'dateOfBirth': null,
  };

  @override
  void dispose() {
    _controllers.values.forEach((controller) => controller.dispose());
    super.dispose();
  }

  Future<void> _selectDate(String key) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _formData[key] = picked);
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDropdown('Staffs Company', 'selectedStaffCompany', ['Company A', 'Company B', 'Company C'], true),
            _buildDropdown('Departments', 'selectedDepartment', ['HR', 'IT', 'Finance', 'Operations'], true),
            _buildDropdown('Posts', 'selectedPost', ['Manager', 'Senior Officer', 'Officer', 'Assistant'], true),
            _buildTextField('Posts2', 'posts2'),
            _buildTextField('Posts3', 'posts3'),
            _buildDropdown('References', 'selectedFinalReference', ['Reference 1', 'Reference 2', 'Reference 3'], true),
            _buildDropdown('Locations', 'selectedLocation', ['Mumbai', 'Delhi', 'Bangalore', 'Chennai'], true),
            _buildSlider('Ratings', 'rating', 5, true),
            _buildDropdown('App Role', 'appRole', ['Staff', 'Admin', 'Manager', 'Supervisor'], true),
            _buildDateField('Date Of Birth', 'dateOfBirth'),
            _buildTextField('Qualifications', 'qualifications', maxLines: 3),
            _buildDateField('Started Working in Year', 'startWorkingDate', required: true),
            _buildReadOnlyField('Work Experience in Years', '${_formData['workExperience']} Years', true),
            _buildDateField('Date of Joining', 'dateOfJoining', required: true),
            _buildReadOnlyField('Years With Us', _formData['yearsWithUs'] as String),
            _buildTextField('Height', 'height'),
            _buildTextField('Weight', 'weight'),
            _buildRadioGroup('Married', 'marriedStatus', ['NO', 'Yes']),
            _buildSlider('No of Children', 'numberOfChildren', 10),
            _buildRadioGroup('Aadhaar Submitted', 'aadhaarSubmitted', ['N', 'Y'], true),
            _buildRadioGroup('Pan Card Submitted', 'panCardSubmitted', ['N', 'Y'], true),
            _buildRadioGroup('Bank Details Submitted', 'bankDetailsSubmitted', ['N', 'Y'], true),
            _buildTextField('Remark', 'remark', maxLines: 3),
            _buildTextField('Label Name+Company', 'nameCompany'),
            _buildReadOnlyField('Label+Rating+Experience', '( Stars, Experience : ${_formData['workExperience']} Years )'),
            _buildTextField('Label Department Post', 'departmentPost'),
            _buildCounter('Update', 'updateValue', true),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          text: text,
          style: const TextStyle(fontSize: 14, color: Colors.black87),
          children: required ? [const TextSpan(text: ' *', style: TextStyle(color: Colors.blue))] : [],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, String key, {int maxLines = 1, bool required = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label, required: required),
        Container(
          decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
          child: TextFormField(
            controller: _controllers[key],
            maxLines: maxLines,
            decoration: InputDecoration(hintText: 'Enter $label', border: InputBorder.none, contentPadding: const EdgeInsets.all(12)),
            validator: required ? (value) => value?.isEmpty == true ? 'This field is required' : null : null,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildDropdown(String label, String key, List<String> items, [bool required = false]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label, required: required),
        Container(
          height: 50,
          decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
          child: DropdownButtonFormField<String>(
            value: _formData[key] as String?,
            decoration: InputDecoration(hintText: 'Select $label', border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(horizontal: 12)),
            items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
            onChanged: (value) => setState(() => _formData[key] = value),
            validator: required ? (value) => value == null ? 'Please select an option' : null : null,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildDateField(String label, String key, {bool required = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label, required: required),
        GestureDetector(
          onTap: () => _selectDate(key),
          child: Container(
            height: 50,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _formatDate(_formData[key] as DateTime?) == '' ? 'Select $label' : _formatDate(_formData[key] as DateTime?),
                    style: TextStyle(fontSize: 16, color: _formatDate(_formData[key] as DateTime?) == '' ? Colors.grey : Colors.black87),
                  ),
                ),
                const Icon(Icons.calendar_today, color: Colors.grey),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildRadioGroup(String label, String key, List<String> options, [bool required = false]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label, required: required),
        Row(
          children: options.map((option) {
            bool isSelected = _formData[key] == option;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _formData[key] = option),
                child: Container(
                  height: 50,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(4),
                    color: isSelected ? Colors.blue.withOpacity(0.1) : Colors.grey.withOpacity(0.05),
                  ),
                  child: Center(child: Text(option, style: TextStyle(fontSize: 16, color: Colors.black87, fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal))),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildSlider(String label, String key, int max, [bool required = false]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label, required: required),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Text('${_formData[key]}', style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 16),
              Expanded(
                child: Slider(
                  value: (_formData[key] as int).toDouble(),
                  min: 0,
                  max: max.toDouble(),
                  divisions: max,
                  onChanged: (value) => setState(() => _formData[key] = value.round()),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildReadOnlyField(String label, String value, [bool required = false]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label, required: required),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
          child: Text(value, style: const TextStyle(fontSize: 16)),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildCounter(String label, String key, [bool required = false]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label, required: required),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
          child: Row(
            children: [
              Expanded(child: Text('${_formData[key]}', style: const TextStyle(fontSize: 16))),
              IconButton(icon: const Icon(Icons.remove), onPressed: () => setState(() => _formData[key] = (_formData[key] as int) > 0 ? (_formData[key] as int) - 1 : 0)),
              IconButton(icon: const Icon(Icons.add), onPressed: () => setState(() => _formData[key] = (_formData[key] as int) + 1)),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  void _saveForm() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Form saved successfully!')));
    }
  }
}