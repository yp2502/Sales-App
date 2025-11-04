import 'package:addmission_app/first_page/baseform.dart';
import 'package:flutter/material.dart';

class CompanyPage extends StatefulWidget {
  final bool isEmbedded;
  
  const CompanyPage({Key? key, this.isEmbedded = false}) : super(key: key);
  @override
  _CompanyPageState createState() => _CompanyPageState();
}

class _CompanyPageState extends State<CompanyPage> {
  
  // Mock data for company leads - in a real app, this would come from your database
  final List<CompanyLeadCount> companyLeads = [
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

  @override
  Widget build(BuildContext context) {
    // Main content of the company page
    Widget content = Column(
      children: [
        // Optional search and refresh actions if not embedded
        if (!widget.isEmbedded)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: Icon(Icons.search, color: Colors.black),
                  onPressed: () {
                    // Implement search functionality
                  },
                ),
                IconButton(
                  icon: Icon(Icons.refresh, color: Colors.black),
                  onPressed: () {
                    // Implement refresh functionality
                    setState(() {
                      // Refresh data
                    });
                  },
                ),
              ],
            ),
          ),
        
        // Company list
        Expanded(
          child: ListView.builder(
            itemCount: companyLeads.length,
            itemBuilder: (context, index) {
              return _buildCompanyItem(companyLeads[index]);
            },
          ),
        ),
      ],
    );

    // If embedded in LeadsMainPage, return just the content
    // Otherwise, wrap it in a Scaffold with AppBar
    if (widget.isEmbedded) {
      return content;
    } else {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Row(
            children: [
              Text(
                "Leads",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20.0,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.search, color: Colors.black),
              onPressed: () {
                // Implement search functionality
              },
            ),
            IconButton(
              icon: Icon(Icons.refresh, color: Colors.black),
              onPressed: () {
                // Implement refresh functionality
                setState(() {
                  // Refresh data
                });
              },
            ),
          ],
        ),
        body: content,
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            // Navigate to form page to add new lead
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => CompleteSalesForm(
                companyName: 'Select a company',
                onBackPressed: (BuildContext ctx) {
                  Navigator.pop(ctx);
                },
              )),
            );
          },
          backgroundColor: Colors.blue,
          child: Icon(Icons.add, color: Colors.white),
        ),
      );
    }
  }

  Widget _buildCompanyItem(CompanyLeadCount company) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: ListTile(
        title: Text(
          company.name,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '${company.count}',
                style: TextStyle(
                  fontSize: 14,
                ),
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.chevron_right),
          ],
        ),
        onTap: () {
          // Navigate to company detail page
          print('Navigating to ${company.name} details');
          // You would implement your navigation here
        },
      ),
    );
  }
}

// Model class for company lead count
class CompanyLeadCount {
  final String name;
  final int count;

  CompanyLeadCount(this.name, this.count);
}