import 'package:addmission_app/first_page/ATechDevelopersPage.dart';
import 'package:addmission_app/first_page/baseform.dart';
import 'package:flutter/material.dart';


class Student extends StatefulWidget {
  const Student({super.key});

  @override
  State<Student> createState() => _StudentState();
}

class _StudentState extends State<Student> {
  // Company selection related variables
  String? selectedCompany;
  bool showCompanySelection = false;
  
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

  // Navigate to the appropriate page based on selected company
  void navigateToCompanyPage(String company) {
    // Close the company selection dialog if it's open
    setState(() {
      showCompanySelection = false;
    });
    
    // Special handling for A Tech Developers
    if (company == 'A Tech Developers') {
      // Navigate to the A Tech Developers specific page
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ATechDevelopersPage()), // Navigate to special page
      );
    } else {
      // For all other companies, use the original CompanyFormBase
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => CompleteSalesForm(
          companyName: company,
          onBackPressed: (BuildContext ctx) {
            Navigator.pop(ctx);
          },
        )),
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
              itemCount: companies.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: Radio<String>(
                    value: companies[index],
                    groupValue: selectedCompany,
                    onChanged: (value) {
                      setState(() {
                        selectedCompany = value;
                        // Navigate directly when a radio button is selected
                        navigateToCompanyPage(value!);
                      });
                    },
                  ),
                  title: Text(
                    companies[index],
                    style: TextStyle(fontSize: 16),
                  ),
                  onTap: () {
                    setState(() {
                      selectedCompany = companies[index];
                      // Navigate directly when a list item is tapped
                      navigateToCompanyPage(companies[index]);
                    });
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

  // Main screen with only dropdown
  Widget buildMainScreen() {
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
              "Sales App Form",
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
            Navigator.pop(context);
          },
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              "Company",
              style: TextStyle(
                color: Colors.black,
                fontSize: 16.0,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  showCompanySelection = true;
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      selectedCompany ?? "Select a company",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                      ),
                    ),
                    Icon(
                      Icons.arrow_drop_down,
                      color: Colors.blue,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Spacer(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(
                    "Cancel",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                    ),
                  ),
                ),
               
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Determine which screen to show
    if (showCompanySelection) {
      return buildCompanySelectionPage();
    } else {
      return buildMainScreen();
    }
  }
}