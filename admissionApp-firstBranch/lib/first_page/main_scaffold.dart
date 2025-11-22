import 'package:addmission_app/fourth_page/summary.dart';
import 'package:flutter/material.dart';
import 'package:addmission_app/fifth_page/Atech_drawer.dart';
import 'package:addmission_app/first_page/salesapp_form.dart';
import 'package:addmission_app/first_page/home.dart';
import 'package:addmission_app/third_page/map_page.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({Key? key}) : super(key: key);

  @override
  _MainScaffoldState createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selectedIndex = 0;

  // List of pages to navigate between
  final List<Widget> _pages = [
    const Home(),
    const MapPage(),
    const SummaryPage(),
  ];

  // Page titles for dynamic app bar
  final List<String> _pageTitles = [
    'A Tech IT App',
    'Location Map',
    'Summary Report',
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Method to check if FloatingActionButton should be shown
  bool _shouldShowFloatingActionButton() {
    return _selectedIndex == 0; // Only show on Home/Leads page (index 0)
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Conditionally add FloatingActionButton only for Home/Leads page
      floatingActionButton: _shouldShowFloatingActionButton()
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const Student()),
                );
              },
              backgroundColor:Color(0xFFFFC107),
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      drawer: ATechDrawer(),
      appBar: AppBar(
        backgroundColor: Color(0xFFFFC107),
        foregroundColor: Colors.white,
        leading: Builder(
          builder: (BuildContext context) {
            return IconButton(
              icon: const Icon(Icons.menu, color: Colors.white, size: 28),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
        title: Text(
          _pageTitles[_selectedIndex],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Color(0xFFFFC107),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            activeIcon: Icon(Icons.home),
            label: 'Leads',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            activeIcon: Icon(Icons.map),
            label: 'Map',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.summarize_outlined),
            activeIcon: Icon(Icons.summarize),
            label: 'Summary',
          ),
        ],
      ),
    );
  }
}