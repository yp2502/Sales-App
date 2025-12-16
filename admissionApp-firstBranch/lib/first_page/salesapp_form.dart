import 'package:addmission_app/first_page/ATechDevelopersPage.dart';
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
  
  final List<String> companies = const [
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

  // Navigate to the ATechDevelopersPage regardless of selected company
  void navigateToCompanyPage(String company) {
    // 1. Update state FIRST (close selection, set company)
    setState(() {
      showCompanySelection = false;
      selectedCompany = company; // Update the selected company name
    });
    
    // 2. Navigate
    // Navigate directly to ATechDevelopersPage for ALL companies
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ATechDevelopersPage()),
    );
  }

  // Company selection page
  Widget buildCompanySelectionPage() {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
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
           Padding( // Removed redundant const from padding to satisfy linter
            padding: EdgeInsets.all(16.0),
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
                      // Navigate directly when a radio button is selected
                      if (value != null) {
                        navigateToCompanyPage(value);
                      }
                    },
                  ),
                  title: Text(
                    companies[index],
                    style: const TextStyle(fontSize: 16),
                  ),
                  onTap: () {
                    // Navigate directly when a list item is tapped
                    navigateToCompanyPage(companies[index]);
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
                child: const Text(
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
        title: const Row(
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
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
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
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      selectedCompany ?? "Select a company",
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                      ),
                    ),
                    const Icon(
                      Icons.arrow_drop_down,
                      color: Colors.blue,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text(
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