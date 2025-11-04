import 'package:addmission_app/first_page/baseform.dart';
import 'package:flutter/material.dart';

class ATechDevelopersPage extends StatefulWidget {
  const ATechDevelopersPage({Key? key}) : super(key: key);

  @override
  _ATechDevelopersPageState createState() => _ATechDevelopersPageState();
}

class _ATechDevelopersPageState extends State<ATechDevelopersPage> {
  // Form controllers
  final TextEditingController _leadNameController = TextEditingController();
  final TextEditingController _leadCompanyController = TextEditingController();
  final TextEditingController _leadContact1Controller = TextEditingController();
  final TextEditingController _leadContact2Controller = TextEditingController();
  final TextEditingController _leadEmailController = TextEditingController();
  final TextEditingController _roomNumberController = TextEditingController();

  // Selected values
  String _selectedCompany = "A Tech Developers";
  String _selectedSubCompany = "P2";
  String? selectedBHK;
  String? demoStatus = "N";
  String? leadStatus;
  int downPayment = 0;
  double ratePerSqFt = 0;
  double finalAmount = 0;
  DateTime? bookingDate;
  TimeOfDay? freeTime;
  String _selectedLivingStatus = "";
  String _selectedLeadAddress = "";
  String _selectedScheme = "";
  
  // Company selection related variables
  bool showCompanySelection = false;
  
  final List<String> _companyOptions = [
    'Future Interior',
    'A Tech Construction Company',
    'A Tech IT Company',
    'A Tech Educations',
    'A Tech Consultancy',
    'HLP Activity Centre',
    'HLP High School',
    'Mango Villa Resort',
    'A Tech Developers',
  ];
  
  // For sub-dropdown
  final List<String> _subCompanyOptions = ["P1", "P2", "P3"];
  final List<String> _livingStatusOptions = ["Rental", "Owned", "With Family", "Other"];
  final List<String> _addressOptions = ["Mumbai", "Pune", "Bangalore", "Delhi", "Other"];
  final List<String> _schemeOptions = ["Regular", "Premium", "Luxury", "Budget"];

  // Current date and time
  DateTime _currentDate = DateTime.now();
  TimeOfDay _currentTime = TimeOfDay.now();

  @override
  void initState() {
    super.initState();
    bookingDate = _currentDate;
    freeTime = _currentTime;
  }

  @override
  void dispose() {
    _leadNameController.dispose();
    _leadCompanyController.dispose();
    _leadContact1Controller.dispose();
    _leadContact2Controller.dispose();
    _leadEmailController.dispose();
    _roomNumberController.dispose();
    super.dispose();
  }
  
  // Handle company selection from dropdown
  void handleCompanySelection(String company) {
    setState(() {
      _selectedCompany = company;
      showCompanySelection = false;
    });
    
    // Navigate to appropriate form based on selected company
    if (company != "A Tech Developers") {
      // Navigate to CompanyFormBase for other companies
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>CompleteSalesForm(
            companyName: company,
            onBackPressed: (context) {
              Navigator.pop(context);
            },
          ),
        ),
      );
    }
  }
  
  // Company selection page
  Widget buildCompanySelectionPage() {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          "Company",
          style: TextStyle(
            color: Colors.black,
            fontSize: 25.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _companyOptions.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: Radio<String>(
                    value: _companyOptions[index],
                    groupValue: _selectedCompany,
                    onChanged: (value) {
                      if (value != null) {
                        handleCompanySelection(value);
                      }
                    },
                  ),
                  title: Text(
                    _companyOptions[index],
                    style: TextStyle(fontSize: 16),
                  ),
                  onTap: () {
                    handleCompanySelection(_companyOptions[index]);
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  setState(() {
                    showCompanySelection = false;
                  });
                },
                child: Text(
                  "Done",
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Show company selection page if needed
    if (showCompanySelection) {
      return buildCompanySelectionPage();
    }
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Text(
              "ATECH",
              style: TextStyle(
                color: Colors.blue,
                fontSize: 16.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 8),
            Text(
              "Sales App Form",
              style: TextStyle(
                color: Colors.black,
                fontSize: 18.0,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDivider(),
            
            // Company Selection Field (replaces the previous dropdown)
            Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Company*",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  SizedBox(height: 8),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        showCompanySelection = true;
                      });
                    },
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _selectedCompany,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.black,
                              ),
                            ),
                            Icon(
                              Icons.arrow_drop_down,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Sub Company dropdown (existing dropdown style)
            _buildDropdownField("Sub Company", _selectedSubCompany, _subCompanyOptions),
            _buildImageField("Visiting Card Front"),
            _buildDateTimeField("Date & Time*", "${_formatDate(_currentDate)} at ${_formatTime(_currentTime)}"),
            _buildTextField("Lead Name*", _leadNameController),
            _buildTextField("Lead Company", _leadCompanyController),
            _buildTextField("Lead Contact 1*", _leadContact1Controller, keyboardType: TextInputType.phone),
            
            // Rest of your form (unchanged)
            _buildDivider(),
            _buildTextField("Lead Contact 2", _leadContact2Controller, keyboardType: TextInputType.phone),
            _buildDropdownField("Lead Address", _selectedLeadAddress, _addressOptions),
            _buildTextField("Lead Email", _leadEmailController, keyboardType: TextInputType.emailAddress),
            
            // Lead Status section
            Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Lead Status*",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  SizedBox(height: 8),
                  _buildSelectionChipGroup([
                    "Paid", "Quote", "Demo", "Hot", "Meet"
                  ], leadStatus, topRow: true, onSelected: (value) {
                    setState(() {
                      leadStatus = value;
                    });
                  }),
                  SizedBox(height: 8),
                  _buildSelectionChipGroup([
                    "Pending", "Sponsor", "Thinking", "RP", "Out"
                  ], leadStatus, onSelected: (value) {
                    setState(() {
                      leadStatus = value;
                    });
                  }),
                ],
              ),
            ),
            
            // Demo Done section
            Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Demo Done",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDemoButton("N", demoStatus == "N"),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: _buildDemoButton("Y", demoStatus == "Y"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            _buildDropdownField("Currently Living", _selectedLivingStatus, _livingStatusOptions),
            
            // Needs BHK section
            Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Needs BHK",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  SizedBox(height: 8),
                  _buildSelectionChipGroup([
                    "1RK", "1BHK", "2BHK", "3BHK"
                  ], selectedBHK, onSelected: (value) {
                    setState(() {
                      selectedBHK = value;
                    });
                  }),
                ],
              ),
            ),
            
            // Third screen - Room details
            _buildDivider(),
            _buildTextField("Room Number", _roomNumberController),
            _buildDropdownField("Scheme", _selectedScheme, _schemeOptions),
            
            // Down Payment section
            Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Down Payment",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  SizedBox(height: 8),
                  _buildSelectionChipGroup([
                    "3L", "5L", "10L", "15L", "20L", "25L", "30L"
                  ], downPayment.toString(), topRow: true, onSelected: (value) {
                    setState(() {
                      downPayment = int.parse(value.replaceAll("L", ""));
                    });
                  }),
                  SizedBox(height: 8),
                  _buildSelectionChip("50L", downPayment == 50, onTap: () {
                    setState(() {
                      downPayment = 50;
                    });
                  }, isFullWidth: true),
                ],
              ),
            ),
            
            // Rate Per Sq Ft
            _buildNumberField("Rate Per Sq Ft", ratePerSqFt, onIncrement: () {
              setState(() {
                ratePerSqFt += 100;
                _updateFinalAmount();
              });
            }, onDecrement: () {
              setState(() {
                if (ratePerSqFt >= 100) ratePerSqFt -= 100;
                _updateFinalAmount();
              });
            }),
            
            // Final Amount
            _buildNumberField("Final Amount", finalAmount, onIncrement: () {
              setState(() {
                finalAmount += 100000;
              });
            }, onDecrement: () {
              setState(() {
                if (finalAmount >= 100000) finalAmount -= 100000;
              });
            }),
            
            // Booking Date
            _buildDatePickerField("Booking Date", bookingDate != null ? _formatDate(bookingDate!) : "Select date"),
            
            // Free Time
            _buildTimePickerField("Free Time", freeTime != null ? _formatTime(freeTime!) : "Select time"),
            
            // Only save/cancel buttons at the end
            _buildBigButton("Cancel", "Save"),
          ],
        ),
      ),
    );
  }
  
  // Rest of your helper methods (unchanged)
  void _updateFinalAmount() {
    // Sample calculation (adjust based on your requirements)
    int sqFt = 0;
    switch (selectedBHK) {
      case "1RK":
        sqFt = 350;
        break;
      case "1BHK":
        sqFt = 500;
        break;
      case "2BHK":
        sqFt = 800;
        break;
      case "3BHK":
        sqFt = 1200;
        break;
      default:
        sqFt = 0;
    }
    finalAmount = ratePerSqFt * sqFt;
  }
  
  // Helper method to build text fields
  Widget _buildTextField(String label, TextEditingController controller, {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.normal,
            ),
          ),
          SizedBox(height: 8),
          Container(
            height: 50,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(4),
            ),
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(horizontal: 12),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // Helper method to build dropdown fields
  Widget _buildDropdownField(String label, String selectedValue, List<String> options) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.normal,
            ),
          ),
          SizedBox(height: 8),
          Container(
            height: 50,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(4),
            ),
            child: DropdownButtonHideUnderline(
              child: ButtonTheme(
                alignedDropdown: true,
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: selectedValue.isEmpty ? null : selectedValue,
                  hint: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text("Select ${label.split('*')[0].trim()}"),
                  ),
                  onChanged: (newValue) {
                    setState(() {
                      if (label.contains("Sub Company")) {
                        _selectedSubCompany = newValue!;
                      } else if (label.contains("Lead Address")) {
                        _selectedLeadAddress = newValue!;
                      } else if (label.contains("Currently Living")) {
                        _selectedLivingStatus = newValue!;
                      } else if (label.contains("Scheme")) {
                        _selectedScheme = newValue!;
                      }
                    });
                  },
                  items: options.map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 0),
                        child: Text(value),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // Helper method to build image field
  Widget _buildImageField(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.normal,
            ),
          ),
          SizedBox(height: 8),
          InkWell(
            onTap: () {
              // Add image picker functionality here
              _showImagePickerDialog();
            },
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Center(
                child: Icon(Icons.camera_alt, color: Colors.grey),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // Helper method to build date time field
  Widget _buildDateTimeField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.normal,
            ),
          ),
          SizedBox(height: 8),
          Container(
            height: 50,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Icon(Icons.calendar_today, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  // Helper method to build selection chip group
  Widget _buildSelectionChipGroup(List<String> options, String? selectedOption, {bool topRow = false, required Function(String) onSelected}) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        bool isSelected = selectedOption == option;
        return GestureDetector(
          onTap: () => onSelected(option),
          child: Container(
            width: topRow ? 72 : (option == "RP" || option == "Out") ? 58 : 98,
            height: 42,
            decoration: BoxDecoration(
              color: isSelected ? Colors.blue.withOpacity(0.1) : Colors.transparent,
              border: Border.all(color: isSelected ? Colors.blue : Colors.grey.shade300),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Center(
              child: Text(
                option,
                style: TextStyle(
                  color: isSelected ? Colors.blue : Colors.grey.shade700,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
  
  // Helper method to build large chip for 50L
  Widget _buildSelectionChip(String text, bool isSelected, {required Function() onTap, bool isFullWidth = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: isFullWidth ? double.infinity : null,
        height: 42,
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.withOpacity(0.1) : Colors.transparent,
          border: Border.all(color: isSelected ? Colors.blue : Colors.grey.shade300),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              color: isSelected ? Colors.blue : Colors.grey.shade700,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
  
  // Helper method to build demo buttons
  Widget _buildDemoButton(String text, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          demoStatus = text;
        });
      },
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.withOpacity(0.1) : Colors.transparent,
          border: Border.all(color: isSelected ? Colors.blue : Colors.grey.shade300),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              color: isSelected ? Colors.blue : Colors.grey.shade700,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
  
  // Helper method to build number field with plus/minus buttons
  Widget _buildNumberField(String label, double value, {required Function() onIncrement, required Function() onDecrement}) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.normal,
            ),
          ),
          SizedBox(height: 8),
          Container(
            height: 50,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      label.contains("Rate") ? value.toStringAsFixed(0) : value.toStringAsFixed(0),
                      style: TextStyle(
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.remove, color: Colors.grey),
                  onPressed: onDecrement,
                ),
                IconButton(
                  icon: Icon(Icons.add, color: Colors.grey),
                  onPressed: onIncrement,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  // Helper method to build date picker field
  Widget _buildDatePickerField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.normal,
            ),
          ),
          SizedBox(height: 8),
          InkWell(
            onTap: () => _selectDate(context),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        value,
                        style: TextStyle(
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Icon(Icons.calendar_today, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // Helper method to build time picker field
  Widget _buildTimePickerField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.normal,
            ),
          ),
          SizedBox(height: 8),
          InkWell(
            onTap: () => _selectTime(context),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        value,
                        style: TextStyle(
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Icon(Icons.access_time, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // Helper method to build the save/cancel buttons at bottom
  Widget _buildBigButton(String cancelText, String saveText) {
    return Padding(
      padding: const EdgeInsets.only(top: 24.0, bottom: 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text(
              cancelText,
              style: TextStyle(
                fontSize: 16,
                color: Colors.black87,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              // Save logic here
              _saveForm();
            },
            child: Text(
              saveText,
              style: TextStyle(
                fontSize: 16,
                color: Colors.blue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // Helper method to build divider
  Widget _buildDivider() {
    return Divider(
      color: Colors.grey.shade300,
      height: 1,
    );
  }
  
  // Helper methods for date and time formatting
  String _formatDate(DateTime date) {
    return "${date.day} ${_getMonthName(date.month)} ${date.year}";
  }
  
  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return "$hour:$minute $period";
  }
  
  String _getMonthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
  
  // Date picker function
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: bookingDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != bookingDate) {
      setState(() {
        bookingDate = picked;
      });
    }
  }
  
  // Time picker function
  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: freeTime ?? TimeOfDay.now(),
    );
    if (picked != null && picked != freeTime) {
      setState(() {
        freeTime = picked;
      });
    }
  }
  
  // Image picker dialog
  void _showImagePickerDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Select Image Source"),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                GestureDetector(
                  child: Text("Camera"),
                  onTap: () {
                    Navigator.of(context).pop();
                    // Add camera picker functionality
                  },
                ),
                Padding(padding: EdgeInsets.all(8.0)),
                GestureDetector(
                  child: Text("Gallery"),
                  onTap: () {
                    Navigator.of(context).pop();
                    // Add gallery picker functionality
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  // Save form function
  void _saveForm() {
    // Validate required fields
    if (_leadNameController.text.isEmpty || 
        _leadContact1Controller.text.isEmpty ||
        leadStatus == null) {
      _showErrorDialog("Required fields missing!");
      return;
    }
    
    // Process form data
    final formData = {
      'company': _selectedCompany,
      'subCompany': _selectedSubCompany,
      'leadName': _leadNameController.text,
      'leadCompany': _leadCompanyController.text,
      'leadContact1': _leadContact1Controller.text,
      'leadContact2': _leadContact2Controller.text,
      'leadAddress': _selectedLeadAddress,
      'leadEmail': _leadEmailController.text,
      'leadStatus': leadStatus,
      'demoStatus': demoStatus,
      'livingStatus': _selectedLivingStatus,
      'bhkNeeded': selectedBHK,
      'roomNumber': _roomNumberController.text,
      'scheme': _selectedScheme,
      'downPayment': downPayment,
      'ratePerSqFt': ratePerSqFt,
      'finalAmount': finalAmount,
      'bookingDate': bookingDate != null ? _formatDate(bookingDate!) : "",
      'freeTime': freeTime != null ? _formatTime(freeTime!) : "",
    };
    
    // Show success message (replace with actual API call in production)
    _showSuccessDialog("Form saved successfully!");
    print(formData);
  }
  
  // Error dialog
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Error"),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: Text("OK"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
  
  // Success dialog
  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Success"),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: Text("OK"),
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(); // Go back to previous screen
              },
            ),
          ],
        );
      },
    );
  }
}