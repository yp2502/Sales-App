import 'package:flutter/material.dart';
import 'otherdetails_salesappform.dart';

class CompleteSalesForm extends StatefulWidget {
  final String companyName;
  final Function(BuildContext) onBackPressed;

  const CompleteSalesForm({
    Key? key,
    required this.companyName,
    required this.onBackPressed,
  }) : super(key: key);

  @override
  State<CompleteSalesForm> createState() => _CompleteSalesFormState();
}

class _CompleteSalesFormState extends State<CompleteSalesForm> {
  // Page 1 form data
  String? selectedStatus;
  String? selectedLeadType;
  DateTime selectedDate = DateTime.now();
  late String selectedCompany;
  bool showCompanySelection = false;
  
  // Page 1 controllers
  final TextEditingController leadNameController = TextEditingController();
  final TextEditingController leadProfessionController = TextEditingController();
  final TextEditingController leadWhatsappController = TextEditingController();
  final TextEditingController leadContact2Controller = TextEditingController();
  final TextEditingController leadAddressController = TextEditingController();
  final TextEditingController leadSourceController = TextEditingController();
  final TextEditingController leadRemarkController = TextEditingController();
  
  final List<String> companies = [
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

  @override
  void initState() {
    super.initState();
    selectedCompany = widget.companyName;
    leadNameController.text = "yukta";
  }

  // Method to handle company selection
  void handleCompanySelection(String company) {
    setState(() {
      selectedCompany = company;
      showCompanySelection = false;
    });
  }

  // Widget for lead type option
  Widget buildLeadTypeOption(String type) {
    bool isSelected = selectedLeadType == type;
    
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedLeadType = type;
          });
        },
        child: Container(
          height: 40,
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected ? Colors.blue : Colors.grey,
              width: isSelected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Center(
            child: Text(
              type,
              style: TextStyle(
                fontSize: 14,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  // Widget for lead status option
  Widget buildLeadStatusOption(String status) {
    bool isSelected = selectedStatus == status;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedStatus = status;
          });
        },
        child: Container(
          height: 40,
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected ? Colors.blue : Colors.grey,
              width: isSelected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Center(
            child: Text(
              status,
              style: TextStyle(
                fontSize: 14,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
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
              itemCount: companies.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: Radio<String>(
                    value: companies[index],
                    groupValue: selectedCompany,
                    onChanged: (value) {
                      if (value != null) {
                        handleCompanySelection(value);
                      }
                    },
                  ),
                  title: Text(
                    companies[index],
                    style: TextStyle(fontSize: 16),
                  ),
                  onTap: () {
                    handleCompanySelection(companies[index]);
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

  // Method to navigate to Other Details page
  void navigateToOtherDetails() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OtherDetailsPage(
          // Pass the form data to the next page
          page1Data: {
            'selectedStatus': selectedStatus,
            'selectedLeadType': selectedLeadType,
            'selectedDate': selectedDate,
            'selectedCompany': selectedCompany,
            'leadName': leadNameController.text,
            'leadProfession': leadProfessionController.text,
            'leadWhatsapp': leadWhatsappController.text,
            'leadContact2': leadContact2Controller.text,
            'leadAddress': leadAddressController.text,
            'leadSource': leadSourceController.text,
            'leadRemark': leadRemarkController.text,
          },
          onBackPressed: widget.onBackPressed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Show company selection page if needed
    if (showCompanySelection) {
      return buildCompanySelectionPage();
    }
    
    // Main Page 1 form
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Text(
              "ATech",
              style: TextStyle(
                color: Colors.blue,
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 8),
            Text(
              "Sales App Form - Page 1",
              style: TextStyle(
                color: Colors.black,
                fontSize: 18.0,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            widget.onBackPressed(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Company Field
              Text(
                "Company*",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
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
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          selectedCompany,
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
                  height: 50,
                ),
              ),
              SizedBox(height: 16),

              // Date & Time
              Text(
                "Date & Time*",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8),
              Container(
                height: 50,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${selectedDate.day} ${_getMonthName(selectedDate.month)} ${selectedDate.year} at ${_formatTime(selectedDate)}",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.black,
                        ),
                      ),
                      Icon(
                        Icons.calendar_today,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),

              // Lead Name
              Text(
                "Lead Name*",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8),
              TextFormField(
                controller: leadNameController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
              SizedBox(height: 16),

              // Lead Profession
              Text(
                "Lead Profession",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8),
              TextFormField(
                controller: leadProfessionController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
              SizedBox(height: 16),

              // Lead Whatsapp No
              Text(
                "Lead Whatsapp No.*",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8),
              TextFormField(
                controller: leadWhatsappController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: 16),

              // Lead Contact 2
              Text(
                "Lead Contact 2",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8),
              TextFormField(
                controller: leadContact2Controller,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                keyboardType: TextInputType.phone,
              ),
              
              SizedBox(height: 16),

              // Lead Address
              Text(
                "Lead Address*",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: leadAddressController,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 12),
                          ),
                          maxLines: 1,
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
              SizedBox(height: 16),

              // Lead Type
              Text(
                "Lead Type*",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8),
              
              // First row of lead type options
              Row(
                children: [
                  buildLeadTypeOption("Client"),
                  SizedBox(width: 8),
                  buildLeadTypeOption("RP"),
                  SizedBox(width: 8),
                  buildLeadTypeOption("CP"),
                  SizedBox(width: 8),
                  buildLeadTypeOption("Broker"),
                  SizedBox(width: 8),
                  buildLeadTypeOption("Investor"),
                ],
              ),
              SizedBox(height: 8),
              
              // Second row with Influencer
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: buildLeadTypeOption("Influencer"),
                  ),
                  Expanded(flex: 3, child: Container()),
                ],
              ),
              SizedBox(height: 16),

              // Lead Status
              Text(
                "Lead Status*",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8),
              
              // First row of status options
              Row(
                children: [
                  buildLeadStatusOption("Paid"),
                  SizedBox(width: 8),
                  buildLeadStatusOption("Book"),
                  SizedBox(width: 8),
                  buildLeadStatusOption("Hot"),
                  SizedBox(width: 8),
                  buildLeadStatusOption("Warm"),
                  SizedBox(width: 8),
                  buildLeadStatusOption("Cold"),
                  SizedBox(width: 8),
                  buildLeadStatusOption("Think"),
                ],
              ),
              SizedBox(height: 8),
              
              // Second row of status options
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: buildLeadStatusOption("Hold"),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: buildLeadStatusOption("Out"),
                  ),
                  Expanded(flex: 2, child: Container()),
                ],
              ),
              SizedBox(height: 16),

              // Lead Source
              Text(
                "Lead Source*",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: leadSourceController,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 12),
                          ),
                          maxLines: 1,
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
              SizedBox(height: 16),

              // Lead Remark
              Text(
                "Lead Remark",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8),
              TextFormField(
                controller: leadRemarkController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                maxLines: 3,
              ),
              SizedBox(height: 40),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Colors.grey.shade300,
              width: 1,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () {
                widget.onBackPressed(context);
              },
              child: Text(
                "Cancel",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                ),
              ),
            ),
            TextButton(
              onPressed: navigateToOtherDetails,
              child: Text(
                "Next",
                style: TextStyle(
                  color: Colors.blue,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
  
  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour;
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';
    final hourStr = hour == 0 ? '12' : hour.toString();
    final minuteStr = dateTime.minute.toString().padLeft(2, '0');
    return '$hourStr:$minuteStr $period';
  }
}