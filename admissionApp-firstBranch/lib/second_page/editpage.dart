import 'package:addmission_app/services/database.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'package:intl/intl.dart'; // For date & time formatting

class EditPage extends StatefulWidget {
  final Function(Map<String, dynamic>) onSave;
  final String? contactName;

  EditPage({
    required this.onSave,
     this.contactName,
    });

  @override
  _EditPageState createState() => _EditPageState();
  
}

class _EditPageState extends State<EditPage> {
  String? _selectedCompany;
  String? _selectedLeadSource;
  String? _selectedPackage;
  File? _selectedImage;
  String? _savedDateTime;
  bool _isSaved = false; 
  DatabaseMethods databaseMethods = DatabaseMethods();
  bool isLoading = true;// Flag to track if the form is saved

  String? _selectedStatus; // Variable to hold the selected lead status
  String? _selectedAdvisor;
  String? _selectedReachedBy;
  bool? _addGST;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _leadRemarkController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  final TextEditingController _leadNameController = TextEditingController();
  final TextEditingController _leadCompanyController = TextEditingController();
  final TextEditingController _leadContact1Controller = TextEditingController();
  final TextEditingController _leadContact2Controller = TextEditingController();
  final TextEditingController _leadAddressController = TextEditingController();
  final TextEditingController _leadEmailController = TextEditingController();



@override


  void initState() {
    super.initState();
    if (widget.contactName != null) {
      _leadNameController.text = widget.contactName!;
      
       _loadSavedData();
    }
  }

  Future<void> _loadSavedData() async {
    setState(() {
      isLoading = true;
    });

    try {
      Map<String, dynamic>? data = await databaseMethods.fetchStudentDetailById(widget.contactName!);
      
      if (data != null) {
        setState(() {
          // Load all saved data into form fields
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
          
          // If there's an image path saved, load it
          if (data['imagePath'] != null && data['imagePath'].isNotEmpty) {
            _selectedImage = File(data['imagePath']);
          }
        });
      }
    } catch (e) {
      print('Error loading saved data: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading saved data')),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

    void _saveForm() async {
    String currentDateTime = _getCurrentDateTime();
    
    Map<String, dynamic> formData = {
      'name': _leadNameController.text,
      'date_time': currentDateTime,
      'company': _selectedCompany ?? '',
      'leadSource': _selectedLeadSource ?? '',
      'package': _selectedPackage ?? '',
      'imagePath': _selectedImage?.path ?? '',
      'leadCompany': _leadCompanyController.text,
      'contact': _leadContact1Controller.text,
      'contact2': _leadContact2Controller.text,
      'address': _leadAddressController.text,
      'email': _leadEmailController.text,
      'status': _selectedStatus ?? '',
      'advisor': _selectedAdvisor ?? '',
      'reachedBy': _selectedReachedBy ?? '',
      'gst': _addGST ?? false,
      'amount': _amountController.text,
      'leadRemark': _leadRemarkController.text,
    };

    try {
      await databaseMethods.updateStudentDetails(formData, widget.contactName ?? '');
      widget.onSave(formData);
      
      setState(() {
        _savedDateTime = currentDateTime;
        _isSaved = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Data saved successfully')),
      );
    } catch (e) {
      print('Error saving data: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save data. Please try again.')),
      );
    }
  }

  
  // Function to show camera options
  void _showCameraOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text('Take a photo'),
                onTap: () async {
                  final XFile? image = await _picker.pickImage(source: ImageSource.camera);
                  if (image != null) {
                    setState(() {
                      _selectedImage = File(image.path);
                    });
                  }
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text('Choose from existing'),
                onTap: () async {
                  final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                  if (image != null) {
                    setState(() {
                      _selectedImage = File(image.path);
                    });
                  }
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.cancel),
                title: Text('Cancel'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  String _getCurrentDateTime() {
    final now = DateTime.now();
    return DateFormat('MM/dd/yyyy hh:mm a').format(now);
  }

void _handleCancel() {
    // Instead of clearing all fields, reload the last saved data
    _loadSavedData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Page', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Company',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            SizedBox(height: 10),
            GestureDetector(
              onTap: () {
                _showCompanySelectionSheet(context);
              },
              child: Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black, width: 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Text(
                      _selectedCompany ?? 'Select a Company',
                      style: TextStyle(fontSize: 16),
                    ),
                    Spacer(),
                    Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Visiting Card Front',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            SizedBox(height: 10),
            GestureDetector(
              onTap: () {
                _showCameraOptions(context);
              },
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black, width: 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: _selectedImage == null
                      ? Icon(Icons.camera_alt, size: 30, color: Colors.grey)
                      : Image.file(
                          _selectedImage!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                ),
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Date & Time',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
               
                border: Border.all(color: Colors.black, width: 1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _isSaved
                    ? _savedDateTime ?? 'No Date & Time Saved Yet'
                    : _getCurrentDateTime(),
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
            SizedBox(height: 10),
            _buildTextField('Lead Name', _leadNameController),
            SizedBox(height: 10),
            _buildTextField('Lead Company', _leadCompanyController),
            SizedBox(height: 10),
            _buildTextField('Lead Contact 1', _leadContact1Controller),
            SizedBox(height: 10),
            _buildTextField('Lead Contact 2', _leadContact2Controller),
            SizedBox(height: 10),
            _buildTextField('Lead Address', _leadAddressController),
            SizedBox(height: 10),
            _buildTextField('Lead Email', _leadEmailController),
            SizedBox(height: 10),
            Text(
              'Lead Status',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            SizedBox(height: 10),
            Column(
              children: [
                // First row of buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatusButton('Paid'),
                    _buildStatusButton('Quote'),
                    _buildStatusButton('Demo'),
                    _buildStatusButton('Hot'),
                    _buildStatusButton('Meet'),
                  ],
                ),
                SizedBox(height: 10),
                // Second row of buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatusButton('Pending'),
                    _buildStatusButton('Sponsor'),
                    _buildStatusButton('Thinking'),
                    _buildStatusButton('RP'),
                    _buildStatusButton('Out'),
                  ],
                ),
              ],
            ),
            SizedBox(height: 10),
            Text(
              'Lead Source',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            SizedBox(height: 10),
            GestureDetector(
              onTap: () {
                _showLeadSourceSelectionSheet(context);
              },
              child: Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black, width: 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Text(
                      _selectedLeadSource ?? 'Select Lead Source',
                      style: TextStyle(fontSize: 16),
                    ),
                    Spacer(),
                    Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Package',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            SizedBox(height: 10),
            GestureDetector(
              onTap: () {
                _showPackageSelectionSheet(context);
              },
              child: Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black, width: 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Text(
                      _selectedPackage ?? 'Select Package',
                      style: TextStyle(fontSize: 16),
                    ),
                    Spacer(),
                    Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Amount',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(1),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black, width: 1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(border: InputBorder.none),
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Advisor',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            SizedBox(height: 10),
            GestureDetector(
              onTap: () {
                _showAdvisorSelectionSheet(context);
              },
              child: Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black, width: 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Text(
                      _selectedAdvisor ?? 'Select Advisor',
                      style: TextStyle(fontSize: 16),
                    ),
                    Spacer(),
                    Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Reached By',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            SizedBox(height: 10),
            GestureDetector(
              onTap: () {
                _showReachedBySelectionSheet(context);
              },
              child: Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black, width: 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Text(
                      _selectedReachedBy ?? 'Select Reached By',
                      style: TextStyle(fontSize: 16),
                    ),
                    Spacer(),
                    Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Add GST',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _addGST = true;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _addGST == true ? Colors.blue : Colors.grey[300],
                      foregroundColor: _addGST == true ? Colors.white : Colors.black,
                    ),
                    child: Text('YES'),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _addGST = false;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _addGST == false ? Colors.blue : Colors.grey[300],
                      foregroundColor: _addGST == false ? Colors.white : Colors.black,
                    ),
                    child: Text('NO'),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Text(
              'Lead Remark',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(1),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black, width: 1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                controller: _leadRemarkController,
                
                decoration: InputDecoration(border: InputBorder.none),
              ),
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _selectedCompany = null;
                        _selectedImage = null;
                        _savedDateTime = null;
                        _isSaved = false;
                        _leadNameController.clear();
                        _leadCompanyController.clear();
                        _leadContact1Controller.clear();
                        _leadContact2Controller.clear();
                        _leadAddressController.clear();
                        _leadEmailController.clear();
                        _selectedStatus = null; // Reset Lead Status
                        _selectedLeadSource = null; // Reset Lead Source
                        _selectedPackage = null; // Reset Package
                      });
                    },
                    
                    child: Text('Cancel'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
               
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      _saveForm();
                      Navigator.pop(context);
                    },
                    child: Text("Done"),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.black,
                      backgroundColor: Colors.white,
                      side: BorderSide(color: Colors.black),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

   Widget _buildTextField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
        ),
        SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(1),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black, width: 1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            controller: controller,
            readOnly: label == 'Lead Name', // Make lead name field read-only
            enabled: label != 'Lead Name', // Disable editing for lead name
            decoration: InputDecoration(
              border: InputBorder.none,
              fillColor: label == 'Lead Name' ? Colors.grey[200] : null,
              filled: label == 'Lead Name',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusButton(String status) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          _selectedStatus = status;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: _selectedStatus == status ? Colors.blue : Colors.grey[300],
      ),
      child: Text(status),
    );
  }

  // Function to show company selection
  void _showCompanySelectionSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {  // Renamed to avoid confusion
          return Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Select Company',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                ),
                SizedBox(height: 10),
                Expanded(
                  child: ListView(
                    children: [
                      'Future interior',
                      'A Tech Construction Company',
                      'A Tech IT Company',
                      'A Tech Educations',
                      'A Tech Consultancy',
                      'HLP Activity Centre',
                      'HLP High School',
                      'Mango Villa Resort',
                      'A Tech Developers',
                    ].map((String company) {
                      return ListTile(
                        leading: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black, width: 1),
                            color: _selectedCompany == company ? Colors.black : Colors.transparent,
                          ),
                        ),
                        title: Text(company),
                        onTap: () {
                          // Update both the modal state and the parent widget state
                          setModalState(() {
                            _selectedCompany = company;
                          });
                          setState(() {
                            _selectedCompany = company;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
                Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        // Clear both states
                        setModalState(() {
                          _selectedCompany = null;
                        });
                        setState(() {
                          _selectedCompany = null;
                        });
                        Navigator.pop(context);
                      },
                      child: Text("Clear"),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                        side: BorderSide(color: Colors.black),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text("Done"),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                        side: BorderSide(color: Colors.black),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
              ],
            ),
          );
        },
      );
    },
  );
}

  // Function to show Lead Source selection
// Lead Source Selection
void _showLeadSourceSelectionSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Select Lead Source',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                ),
                SizedBox(height: 10),
                Expanded(
                  child: ListView(
                    children: [
                      'Poster Marketing',
                      'Referral',
                      'Walk In',
                      'Digital Marketing',
                      'Event',
                      'Justdial',
                      'FB',
                      'Website',
                      'Old Enquiry',
                      'Marketing',
                      'BNI',
                      'Google Ads',
                      'Housing.com',
                      'Google my business',
                    ].map((String source) {
                      return ListTile(
                        leading: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black, width: 1),
                            color: _selectedLeadSource == source ? Colors.black : Colors.transparent,
                          ),
                        ),
                        title: Text(source),
                        onTap: () {
                          setModalState(() {
                            _selectedLeadSource = source;
                          });
                          setState(() {
                            _selectedLeadSource = source;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
                Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        setModalState(() {
                          _selectedLeadSource = null;
                        });
                        setState(() {
                          _selectedLeadSource = null;
                        });
                        Navigator.pop(context);
                      },
                      child: Text("Clear"),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                        side: BorderSide(color: Colors.black),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text("Done"),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                        side: BorderSide(color: Colors.black),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
              ],
            ),
          );
        },
      );
    },
  );
}

// Package Selection
void _showPackageSelectionSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Select Package',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                ),
                SizedBox(height: 10),
                Expanded(
                  child: ListView(
                    children: [
                      'Flat Purchaser',
                      'Flat Seller',
                      'Bunglow Purchaser',
                      'Land Purchaser',
                      'Land Seller',
                      'Investor',
                    ].map((String package) {
                      return ListTile(
                        leading: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black, width: 1),
                            color: _selectedPackage == package ? Colors.black : Colors.transparent,
                          ),
                        ),
                        title: Text(package),
                        onTap: () {
                          setModalState(() {
                            _selectedPackage = package;
                          });
                          setState(() {
                            _selectedPackage = package;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
                Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        setModalState(() {
                          _selectedPackage = null;
                        });
                        setState(() {
                          _selectedPackage = null;
                        });
                        Navigator.pop(context);
                      },
                      child: Text("Clear"),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                        side: BorderSide(color: Colors.black),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text("Done"),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                        side: BorderSide(color: Colors.black),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
              ],
            ),
          );
        },
      );
    },
  );
}

// Advisor Selection
void _showAdvisorSelectionSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Select Advisor',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                ),
                SizedBox(height: 10),
                Expanded(
                  child: ListView(
                    children: [
                      'John Doe',
                      'Jane Smith',
                      'Mike Johnson',
                      'Sarah Williams',
                      'David Brown',
                    ].map((String advisor) {
                      return ListTile(
                        leading: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black, width: 1),
                            color: _selectedAdvisor == advisor ? Colors.black : Colors.transparent,
                          ),
                        ),
                        title: Text(advisor),
                        onTap: () {
                          setModalState(() {
                            _selectedAdvisor = advisor;
                          });
                          setState(() {
                            _selectedAdvisor = advisor;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
                Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        setModalState(() {
                          _selectedAdvisor = null;
                        });
                        setState(() {
                          _selectedAdvisor = null;
                        });
                        Navigator.pop(context);
                      },
                      child: Text("Clear"),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                        side: BorderSide(color: Colors.black),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text("Done"),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                        side: BorderSide(color: Colors.black),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
              ],
            ),
          );
        },
      );
    },
  );
}

// Reached By Selection
void _showReachedBySelectionSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Select Reached By',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                ),
                SizedBox(height: 10),
                Expanded(
                  child: ListView(
                    children: [
                      'Phone',
                      'Email',
                      'WhatsApp',
                      'In Person',
                      'Video Call',
                    ].map((String reachedBy) {
                      return ListTile(
                        leading: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black, width: 1),
                            color: _selectedReachedBy == reachedBy ? Colors.black : Colors.transparent,
                          ),
                        ),
                        title: Text(reachedBy),
                        onTap: () {
                          setModalState(() {
                            _selectedReachedBy = reachedBy;
                          });
                          setState(() {
                            _selectedReachedBy = reachedBy;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
                Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        setModalState(() {
                          _selectedReachedBy = null;
                        });
                        setState(() {
                          _selectedReachedBy = null;
                        });
                        Navigator.pop(context);
                      },
                      child: Text("Clear"),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                        side: BorderSide(color: Colors.black),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text("Done"),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                        side: BorderSide(color: Colors.black),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
              ],
            ),
          );
        },
      );
    },
  );
}}