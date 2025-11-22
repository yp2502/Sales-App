import 'package:addmission_app/fifth_page/current_staff_form.dart';
import 'package:flutter/material.dart';

class AllStaffsDashboard extends StatefulWidget {
  @override
  _AllStaffsDashboardState createState() => _AllStaffsDashboardState();
}

class _AllStaffsDashboardState extends State<AllStaffsDashboard> {
  Map<String, bool> categoryExpanded = {
    "All": false, "A Tech Developers": false, "A Tech Educations": false,
    "A Tech IT Company": false, "Future Interior": false, "HLP Activity centre": false,
    "HLP High School": false, "Others": false,
  };

  Map<String, int> staffCounts = {
    "All": 134, "Android Developer": 7, "Carpenter": 10, "Cleaning staff": 8,
    "Dance": 1, "Designing": 11, "Electric": 12, "Glass Material": 4,
    "Hardware": 1, "Intern": 2, "Junior Developer": 7, "Karate": 1,
    "Management": 3, "Marketing": 4, "Moulding": 1, "Office": 6,
    "Others": 6, "Painting": 2, "Ply Material": 6, "POP": 1,
    "R & D": 2, "RCC": 7, "RCC Core Cutting": 1, "Security": 1,
    "Structural Engineering": 1, "Teaching": 31, "Tiles Fitting": 1,
    "Tiles Material": 1, "Video Editor": 1, "Welding": 3, "Wire Material": 1
  };

  Map<String, Map<String, int>> categoryStaffCounts = {
    "A Tech Developers": {"All": 3, "Marketing": 1, "Others": 2},
    "A Tech Educations": {"All": 2, "Junior Developer": 1, "Office": 1},
    "A Tech IT Company": {"All": 27, "Android Developer": 7, "Intern": 2, "Junior Developer": 6, "Marketing": 3, "Office": 3, "Others": 3, "R & D": 2, "Video Editor": 1},
    "Future Interior": {"All": 27, "Carpenter": 2, "Designing": 2, "Electric": 2, "Glass Material": 2, "Hardware": 2, "Moulding": 2, "Painting": 2, "Ply Material": 2, "POP": 2, "RCC": 2, "RCC Core Cutting": 2, "Structural Engineering": 2, "Tiles Fitting": 2, "Tiles Material": 2, "Welding": 2, "Wire Material": 2},
    "HLP Activity centre": {"All": 2, "Karate": 1, "Office": 1},
    "HLP High School": {"All": 2, "Cleaning Staff": 1, "Dance": 1, "Management": 1, "Office": 1, "Security": 1, "Teaching": 1},
    "Others": {"Others": 2},
  };
  
  Map<String, int> categoryCounts = {
    "A Tech Developers": 3, "A Tech Educations": 2, "A Tech IT Company": 27,
    "Future Interior": 63, "HLP Activity centre": 2, "HLP High School": 47, "Others": 1,
  };

  void toggleCategory(String category) {
    setState(() {
      bool wasExpanded = categoryExpanded[category] ?? false;
      categoryExpanded.forEach((key, value) { categoryExpanded[key] = false; });
      if (!wasExpanded) categoryExpanded[category] = true;
    });
  }

  Widget buildCountBadge(int count) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(4)),
      child: Text(count.toString(), style: TextStyle(color: Colors.black)),
    );
  }

  Widget buildStaffTile(String title, int count, {VoidCallback? onTap}) {
    return ListTile(
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [buildCountBadge(count), SizedBox(width: 8), Icon(Icons.chevron_right, color: Colors.grey)],
      ),
      onTap: onTap ?? () {},
    );
  }

  Widget buildCategoryTile(String category) {
    return ListTile(
      title: Text(category),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (category != "All") buildCountBadge(categoryCounts[category] ?? 0),
          if (category != "All") SizedBox(width: 8),
          Icon((categoryExpanded[category] ?? false) ? Icons.keyboard_arrow_down : Icons.chevron_right, color: Colors.grey),
        ],
      ),
      onTap: () => toggleCategory(category),
    );
  }

  List<Widget> buildExpandedCategoryContent(String category) {
    if (category == "All") {
      return staffCounts.keys.where((key) => key != 'All').map((staffType) => buildStaffTile(staffType, staffCounts[staffType] ?? 0)).toList();
    } else {
      final Map<String, int> staffMap = categoryStaffCounts[category] ?? {};
      return staffMap.keys.map((staffType) => buildStaffTile(staffType, staffMap[staffType] ?? 0)).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            SizedBox(width: 40),
            Text('All Staffs Dashboard', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(icon: Icon(Icons.search, color: Colors.black), onPressed: () {}),
          IconButton(icon: Icon(Icons.refresh, color: Colors.black), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          Container(
            alignment: Alignment.centerLeft,
            padding: EdgeInsets.only(left: 16, top: 16, bottom: 8),
            child: Text('All Staffs', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          Container(height: 2, color: Theme.of(context).colorScheme.primary),
          Expanded(
            child: ListView(
              children: [
                if (categoryExpanded.values.contains(true))
                  ...categoryExpanded.keys.where((category) => categoryExpanded[category] == true).map((category) {
                    return Column(children: [buildCategoryTile(category), ...buildExpandedCategoryContent(category)]);
                  }).toList()
                else
                  ...categoryExpanded.keys.map((category) => buildCategoryTile(category)).toList(),
                if (!categoryExpanded.values.contains(true)) Container(height: 800, color: Colors.grey[200]),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => CurrentStaffForm())),
        child: Icon(Icons.add, color: Colors.white),
        backgroundColor: Colors.black,
      ),
    );
  }
}