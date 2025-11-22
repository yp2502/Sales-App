import 'package:addmission_app/first_page/baseform.dart';
import 'package:flutter/material.dart';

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

  Widget _item(CompanyLeadCount c) => Container(
    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade200))),
    child: ListTile(
      title: Text(c.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(4)), child: Text('${c.count}', style: TextStyle(fontSize: 14))),
          SizedBox(width: 8),
          Icon(Icons.chevron_right),
        ],
      ),
      onTap: () => print('Navigating to ${c.name} details'),
    ),
  );

  @override
  Widget build(BuildContext context) {
    Widget content = Column(
      children: [
        if (!widget.isEmbedded)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(icon: Icon(Icons.search, color: Colors.black), onPressed: () {}),
                IconButton(icon: Icon(Icons.refresh, color: Colors.black), onPressed: () => setState(() {})),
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
        title: Row(children: [Text("Leads", style: TextStyle(color: Colors.black, fontSize: 20))]),
        actions: [
          IconButton(icon: Icon(Icons.search, color: Colors.black), onPressed: () {}),
          IconButton(icon: Icon(Icons.refresh, color: Colors.black), onPressed: () => setState(() {})),
        ],
      ),
      body: content,
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (ctx) => CompleteSalesForm(companyName: 'Select a company', onBackPressed: (c) => Navigator.pop(c)))),
        backgroundColor: Colors.blue,
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class CompanyLeadCount {
  final String name;
  final int count;
  CompanyLeadCount(this.name, this.count);
}