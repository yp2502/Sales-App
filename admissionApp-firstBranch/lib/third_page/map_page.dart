import 'package:addmission_app/services/database.dart';
import 'package:addmission_app/third_page/task_model.dart';
import 'package:addmission_app/third_page/today_task_only_form.dart';
import 'package:flutter/material.dart';

class MapPage extends StatefulWidget {
  const MapPage({Key? key}) : super(key: key);

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  
  final DatabaseMethods databaseMethods = DatabaseMethods();
  List<TaskModel> tasks = [];
  bool isLoading = true;
  
  
  final List<String> _topNavItems = [
    'My Work',
    'Done Work', 
    'All Work', 
    'Work Days', 
    'Monitor',
    'Assign',
    'Deadline'
  ];
  int _selectedTopNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    try {
      List<TaskModel> loadedTasks = await databaseMethods.fetchAllTasks();
      setState(() {
        tasks = loadedTasks;
        isLoading = false;
      });
    } catch (e) {
      print('Error loading tasks: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  

  Widget _buildTopNavigationBar() {
    return Container(
      height: 50,
      color: Colors.white,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _topNavItems.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedTopNavIndex = index;
              });
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: _selectedTopNavIndex == index 
                      ? Colors.blue 
                      : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
              child: Text(
                _topNavItems[index],
                style: TextStyle(
                  color: _selectedTopNavIndex == index 
                    ? Colors.blue 
                    : Colors.black,
                  fontWeight: _selectedTopNavIndex == index 
                    ? FontWeight.bold 
                    : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          "MAP",
          style: TextStyle(color: Colors.white),
        ),
        
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: Colors.white),
            onPressed: () {
              // Add search functionality
            },
          ),
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              _loadTasks(); // Refresh tasks
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildTopNavigationBar(),
          Expanded(
            child: _buildTaskList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black,
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const TodayTaskOnlyForm(
                contactId: '',
                defaultRefClient: 'Personal',
              ),
            ),
          );
          if (result == true) {
            _loadTasks();
          }
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),);
      
  }
        

  Widget _buildTaskList() {
    // Existing task list building method remains the same
    // ... (keep the previous implementation)
    return Container(); // Ensure a non-nullable Widget is returned
  }
}