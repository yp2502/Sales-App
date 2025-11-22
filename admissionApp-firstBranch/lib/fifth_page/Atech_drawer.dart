import 'package:addmission_app/fifth_page/allstaffsdashboard.dart';
import 'package:addmission_app/fifth_page/projects.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class ATechDrawer extends StatefulWidget {
  @override
  _ATechDrawerState createState() => _ATechDrawerState();
}

class _ATechDrawerState extends State<ATechDrawer> {
  String _selectedOption = 'yuktap2502@gmail.com';

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            decoration: BoxDecoration(color: Colors.black),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Text('A', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
                ),
                SizedBox(height: 10),
                Text('A Tech IT', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedOption,
                    iconEnabledColor: Colors.white,
                    dropdownColor: Theme.of(context).colorScheme.primary,
                    style: TextStyle(color: Colors.white, fontSize: 14),
                    items: [
                      DropdownMenuItem(value: 'yuktap2502@gmail.com', child: Text('yuktap2502@gmail.com')),
                      DropdownMenuItem(value: 'Logout', child: Row(children: [Icon(Icons.logout, color: Colors.white, size: 16), SizedBox(width: 8), Text('Logout')])),
                      DropdownMenuItem(value: 'Delete Account', child: Row(children: [Icon(Icons.delete_forever, color: Colors.white, size: 16), SizedBox(width: 8), Text('Delete My Account')])),
                    ],
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        switch (newValue) {
                          case 'Logout': _showLogoutDialog(); break;
                          case 'Delete Account': _showDeleteAccountDialog(); break;
                          default: setState(() { _selectedOption = newValue; });
                        }
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          _buildDrawerItem(Icons.list, 'All Staffs Dashboard', () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (context) => AllStaffsDashboard()));
          }),
          _buildDrawerItem(Icons.file_copy_outlined, 'Projects', () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (context) => ProjectsPage()));
          }),
          _buildDrawerItem(Icons.groups, 'Reach Dashboard', () => Navigator.pop(context)),
          _buildDrawerItem(Icons.currency_rupee, 'Turnover', () => Navigator.pop(context)),
          _buildDrawerItem(Icons.widgets, 'Packages', () => Navigator.pop(context)),
          _buildDrawerItem(Icons.info_outline, 'About', _showAboutDialog),
          _buildDrawerItem(Icons.feedback_outlined, 'Feedback', _showFeedbackDialog),
          _buildDrawerItem(Icons.share, 'Share', _shareApp),
          _buildDrawerItem(Icons.add_box_outlined, 'Add Shortcut', () => Navigator.pop(context)),
          Divider(),
        ],
      ),
    );
  }

  void _shareApp() {
    final RenderBox box = context.findRenderObject() as RenderBox;
    Share.share(
      'Check out A Tech IT - Business Management App\nManage your sales leads and business efficiently!\nDownload now: [Your App Store Link]',
      sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('About A Tech IT'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Image.asset('assets/atech_logo.png', width: 100, height: 100)),
              SizedBox(height: 10),
              Text('A Tech IT', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
              SizedBox(height: 10),
              Text('Business Management App', style: TextStyle(fontStyle: FontStyle.italic)),
              SizedBox(height: 10),
              Text('This is a business management app in which you can add all your sales lead and track them all at one place. You can use this app on desktop as well as mobile.', textAlign: TextAlign.justify),
            ],
          ),
          actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('OK'))],
        );
      },
    );
  }

  void _showFeedbackDialog() {
    final TextEditingController _feedbackController = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Feedback for the app creator'),
          content: TextField(
            controller: _feedbackController,
            decoration: InputDecoration(hintText: 'please provide your feedback here', border: OutlineInputBorder()),
            maxLines: 4,
          ),
          actions: <Widget>[
            TextButton(child: Text('Discard'), onPressed: () => Navigator.of(context).pop()),
            TextButton(
              child: Text('Done'),
              onPressed: () {
                if (_feedbackController.text.isNotEmpty) {
                  print('Feedback submitted: ${_feedbackController.text}');
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Thank you for your feedback!')));
                }
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Logout'),
          content: Text('Are you sure you want to logout?'),
          actions: <Widget>[
            TextButton(child: Text('Cancel'), onPressed: () => Navigator.of(context).pop()),
            TextButton(child: Text('Logout'), onPressed: () => Navigator.of(context).pop()),
          ],
        );
      },
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Delete Account'),
          content: Text('Are you sure you want to delete your account? This action cannot be undone.'),
          actions: <Widget>[
            TextButton(child: Text('Cancel'), onPressed: () => Navigator.of(context).pop()),
            TextButton(child: Text('Delete', style: TextStyle(color: Colors.red)), onPressed: () => Navigator.of(context).pop()),
          ],
        );
      },
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.black87),
      title: Text(title, style: TextStyle(color: Colors.black87, fontSize: 16)),
      onTap: onTap,
    );
  }
}