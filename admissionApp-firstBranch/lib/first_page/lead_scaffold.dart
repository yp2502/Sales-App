import 'package:flutter/material.dart';

class LeadScaffold extends StatefulWidget {
  const LeadScaffold({Key? key}) : super(key: key);

  @override
  State<LeadScaffold> createState() => _LeadScaffoldState();
}

class _LeadScaffoldState extends State<LeadScaffold> {
  String selectedLeadType = 'All Leads';
  int _selectedIndex = 0; // This should be 0 for Leads since we're on the Leads page

  // Method to build inline leads sections (top navigation bar)
  Widget _buildLeadsSections() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildLeadsPill('LA Leads', 1, isSelected: selectedLeadType == 'LA Leads'),
          _buildLeadsPill('All Leads', 393, isSelected: selectedLeadType == 'All Leads'),
          _buildLeadsPill('Company', 0, isSelected: selectedLeadType == 'Company'),
          _buildLeadsPill('Paid', 0, isSelected: selectedLeadType == 'Paid'),
          _buildLeadsPill('Demo', 0, isSelected: selectedLeadType == 'Demo'),
          _buildLeadsPill('Pending', 0, isSelected: selectedLeadType == 'Pending'),
          _buildLeadsPill('RP', 0, isSelected: selectedLeadType == 'RP'),
        ],
      ),
    );
  }

  Widget _buildLeadsPill(String title, int count, {required bool isSelected}) {
    return InkWell(
      onTap: () {
        setState(() {
          selectedLeadType = title; // Update the selected lead type
        });
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 5),
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.white,
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            if (count > 0) 
              Padding(
                padding: EdgeInsets.only(left: 5),
                child: Text(
                  count.toString(),
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.blue,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return; // Don't navigate if already on the page
    
    // Navigate to respective pages based on the tapped index
    switch (index) {
      case 0: // Leads
        // We're already on the Leads page
        break;
      case 1: // Map
        Navigator.pushReplacementNamed(context, '/map');
        break;
      case 2: // Projects
        Navigator.pushReplacementNamed(context, '/projects');
        break;
      case 3: // EMI
        Navigator.pushReplacementNamed(context, '/emi');
        break;
      case 4: // Summary
        Navigator.pushReplacementNamed(context, '/summary');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/student_form');
        },
        backgroundColor: Colors.black,
        child: Icon(Icons.add, color: Colors.white),
      ),
      drawer: null, // Replace with your ATechDrawer if needed
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: Builder(
          builder: (BuildContext context) {
            return IconButton(
              icon: Icon(Icons.list, color: Colors.white, size: 40),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center, 
          children: [
            Text(
              "A Tech IT ",
              style: TextStyle(color: Colors.white, fontSize: 30.0, fontWeight: FontWeight.bold),
            ),
            Text(
              " App",
              style: TextStyle(color: Colors.white, fontSize: 30.0, fontWeight: FontWeight.bold),
            ),
          ]
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Show Leads sections (top navigation)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: _buildLeadsSections(),
          ),
          
          // Content area for leads
          Expanded(
            child: Center(
              child: Text(
                'Lead content for $selectedLeadType will be shown here',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.black,
        showUnselectedLabels: true, 
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.list, color: Colors.black),
            label: 'Leads',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map, color: Colors.black),
            label: 'Map',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.task, color: Colors.black),
            label: 'Projects',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.attach_money, color: Colors.black),
            label: 'EMI',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.summarize, color: Colors.black),
            label: 'Summary',
          ),
        ],
        currentIndex: 0, // Set to 0 for Leads tab
        onTap: _onItemTapped,
      ),
    );
  }
}