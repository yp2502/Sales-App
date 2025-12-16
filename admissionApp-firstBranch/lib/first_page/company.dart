import 'package:addmission_app/first_page/baseform.dart';
import 'package:flutter/material.dart';
// Assuming ATechDevelopersPage is imported alongside baseform
import 'package:addmission_app/first_page/ATechDevelopersPage.dart'; 

class CompanyPage extends StatefulWidget {
  final bool isEmbedded;
  const CompanyPage({Key? key, this.isEmbedded = false}) : super(key: key);
  @override
  _CompanyPageState createState() => _CompanyPageState();
}

class _CompanyPageState extends State<CompanyPage> {
  final _leads = [
    CompanyLeadCount('All', 604),
    CompanyLeadCount('A Tech Construction Company', 28),
    CompanyLeadCount('A Tech Consultancy', 1),
    CompanyLeadCount('A Tech Developers', 120),
    CompanyLeadCount('A Tech Educations', 13),
    CompanyLeadCount('A Tech IT Company', 124),
    CompanyLeadCount('Future Interior', 87),
    CompanyLeadCount('HLP Activity Centre', 16),
    CompanyLeadCount('Mango Villa Resort', 5),
  ];

  // --- NEW NAVIGATION LOGIC (Always goes to ATechDevelopersPage) ---
  void _navigateToLeadForm(String companyName) {
    // Navigate to ATechDevelopersPage regardless of company name
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => const ATechDevelopersPage(),
      ),
    );
  }

  Widget _item(CompanyLeadCount c) => Container(
    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade200))),
    child: ListTile(
      title: Text(c.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(4)), child: Text('${c.count}', style: const TextStyle(fontSize: 14))),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right),
        ],
      ),
      // Apply the standardized navigation logic here
      onTap: () => _navigateToLeadForm(c.name),
    ),
  );

  @override
  Widget build(BuildContext context) {
    Widget content = Column(
      children: [
        if (!widget.isEmbedded)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(icon: const Icon(Icons.search, color: Colors.black), onPressed: () {}),
                IconButton(icon: const Icon(Icons.refresh, color: Colors.black), onPressed: () => setState(() {})),
              ],
            ),
          ),
        Expanded(child: ListView.builder(itemCount: _leads.length, itemBuilder: (ctx, i) => _item(_leads[i]))),
      ],
    );

    if (widget.isEmbedded) return content;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Row(children: [Text("Leads", style: TextStyle(color: Colors.black, fontSize: 20))]),
        actions: [
          IconButton(icon: const Icon(Icons.search, color: Colors.black), onPressed: () {}),
          IconButton(icon: const Icon(Icons.refresh, color: Colors.black), onPressed: () => setState(() {})),
        ],
      ),
      body: content,
      // FAB navigation also points to the standardized function
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToLeadForm('Default Selection'),
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class CompanyLeadCount {
  final String name;
  final int count;
  CompanyLeadCount(this.name, this.count);
}