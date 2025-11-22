import 'package:flutter/material.dart';
import 'otherdetails_salesappform.dart';
import 'package:addmission_app/theme/app_theme.dart';

class CompleteSalesForm extends StatefulWidget {
  final String companyName;
  final Function(BuildContext) onBackPressed;

  const CompleteSalesForm({Key? key, required this.companyName, required this.onBackPressed}) : super(key: key);

  @override
  State<CompleteSalesForm> createState() => _CompleteSalesFormState();
}

class _CompleteSalesFormState extends State<CompleteSalesForm> {
  String? _status, _leadType;
  DateTime _date = DateTime.now();
  late String _company;
  bool _showCompanySelect = false;

  final _ctrls = {
    'name': TextEditingController()..text = "yukta",
    'prof': TextEditingController(),
    'whatsapp': TextEditingController(),
    'contact2': TextEditingController(),
    'address': TextEditingController(),
    'source': TextEditingController(),
    'remark': TextEditingController(),
  };

  final _companies = ['Future Interior', 'A Tech Construction Company', 'A Tech IT Company', 'A Tech Educations', 'A Tech Consultancy', 'HLP Activity Centre', 'HLP High School', 'Mango Villa Resort', 'A Tech Developers'];

  @override
  void initState() {
    super.initState();
    _company = widget.companyName;
  }

  void _selectCompany(String c) => setState(() {
    _company = c;
    _showCompanySelect = false;
  });

  Widget _option(String txt, String? sel, Function(String) onTap, {int flex = 1}) => Expanded(
    flex: flex,
    child: GestureDetector(
      onTap: () => setState(() => onTap(txt)),
      child: Container(
        height: 40,
        decoration: BoxDecoration(border: Border.all(color: sel == txt ? AppColors.primary : AppColors.border, width: sel == txt ? 2 : 1), borderRadius: BorderRadius.circular(AppRadius.sm)),
        child: Center(child: Text(txt, style: AppTextStyles.body2.copyWith(color: sel == txt ? AppColors.primaryDark : AppColors.textPrimary), textAlign: TextAlign.center)),
      ),
    ),
  );

  Widget _companySelect() => Scaffold(
    backgroundColor: AppColors.surface,
    appBar: AppBar(
      title: Text("Company", style: AppTextStyles.h2),
      automaticallyImplyLeading: false,
    ),
    body: Column(
      children: [
        Padding(padding: EdgeInsets.all(AppSpacing.md), child: TextField(decoration: InputDecoration(hintText: "Search", border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))))),
        Expanded(
          child: ListView.builder(
            itemCount: _companies.length,
            itemBuilder: (ctx, i) => ListTile(
              leading: Radio<String>(value: _companies[i], groupValue: _company, onChanged: (v) => v != null ? _selectCompany(v) : null, activeColor: AppColors.primary),
              title: Text(_companies[i], style: AppTextStyles.body1),
              onTap: () => _selectCompany(_companies[i]),
            ),
          ),
        ),
        Padding(padding: EdgeInsets.all(AppSpacing.md), child: Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => setState(() => _showCompanySelect = false), child: Text("Done")))),
      ],
    ),
  );

  void _next() => Navigator.push(context, MaterialPageRoute(builder: (ctx) => OtherDetailsPage(
    page1Data: {
      'selectedStatus': _status,
      'selectedLeadType': _leadType,
      'selectedDate': _date,
      'selectedCompany': _company,
      'leadName': _ctrls['name']!.text,
      'leadProfession': _ctrls['prof']!.text,
      'leadWhatsapp': _ctrls['whatsapp']!.text,
      'leadContact2': _ctrls['contact2']!.text,
      'leadAddress': _ctrls['address']!.text,
      'leadSource': _ctrls['source']!.text,
      'leadRemark': _ctrls['remark']!.text,
    },
    onBackPressed: widget.onBackPressed,
  )));

  String _month(int m) => ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][m - 1];
  String _time(DateTime d) {
    final h = d.hour > 12 ? d.hour - 12 : d.hour;
    final p = d.hour >= 12 ? 'PM' : 'AM';
    final hs = h == 0 ? '12' : h.toString();
    final ms = d.minute.toString().padLeft(2, '0');
    return '$hs:$ms $p';
  }

  Widget _field(String label, TextEditingController ctrl, {int lines = 1, TextInputType type = TextInputType.text}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AppTextStyles.body1),
      SizedBox(height: AppSpacing.sm),
      TextFormField(controller: ctrl, style: AppTextStyles.body2, decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.sm)), contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md)), maxLines: lines, keyboardType: type),
    ],
  );

  @override
  Widget build(BuildContext context) {
    if (_showCompanySelect) return _companySelect();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Row(children: [Text("ATech", style: AppTextStyles.h4.copyWith(color: AppColors.textOnYellow)), SizedBox(width: AppSpacing.sm), Text("Sales App Form - Page 1", style: AppTextStyles.h4.copyWith(color: AppColors.textOnYellow))]),
        leading: IconButton(icon: Icon(Icons.arrow_back), onPressed: () => widget.onBackPressed(context)),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Company*", style: AppTextStyles.body1),
              SizedBox(height: AppSpacing.sm),
              GestureDetector(
                onTap: () => setState(() => _showCompanySelect = true),
                child: Container(
                  decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.sm)),
                  height: 50,
                  child: Padding(padding: EdgeInsets.symmetric(horizontal: AppSpacing.md), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(_company, style: AppTextStyles.body1), Icon(Icons.arrow_drop_down, color: AppColors.textSecondary)])),
                ),
              ),
              SizedBox(height: AppSpacing.md),
              Text("Date & Time*", style: AppTextStyles.body1),
              SizedBox(height: AppSpacing.sm),
              Container(height: 50, decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.sm)), child: Padding(padding: EdgeInsets.symmetric(horizontal: AppSpacing.md), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("${_date.day} ${_month(_date.month)} ${_date.year} at ${_time(_date)}", style: AppTextStyles.body1), Icon(Icons.calendar_today, color: AppColors.textSecondary)]))),
              SizedBox(height: AppSpacing.md),
              _field("Lead Name*", _ctrls['name']!),
              SizedBox(height: AppSpacing.md),
              _field("Lead Profession", _ctrls['prof']!),
              SizedBox(height: AppSpacing.md),
              _field("Lead Whatsapp No.*", _ctrls['whatsapp']!, type: TextInputType.phone),
              SizedBox(height: AppSpacing.md),
              _field("Lead Contact 2", _ctrls['contact2']!, type: TextInputType.phone),
              SizedBox(height: AppSpacing.md),
              Text("Lead Address*", style: AppTextStyles.body1),
              SizedBox(height: AppSpacing.sm),
              Container(
                decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.sm)),
                child: Padding(padding: EdgeInsets.symmetric(horizontal: AppSpacing.md), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Expanded(child: TextFormField(controller: _ctrls['address']!, style: AppTextStyles.body2, decoration: InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: AppSpacing.md)), maxLines: 1)), Icon(Icons.arrow_drop_down, color: AppColors.textSecondary)])),
              ),
              SizedBox(height: AppSpacing.md),
              Text("Lead Type*", style: AppTextStyles.body1),
              SizedBox(height: AppSpacing.sm),
              Row(children: [_option("Client", _leadType, (v) => _leadType = v), SizedBox(width: AppSpacing.sm), _option("RP", _leadType, (v) => _leadType = v), SizedBox(width: AppSpacing.sm), _option("CP", _leadType, (v) => _leadType = v), SizedBox(width: AppSpacing.sm), _option("Broker", _leadType, (v) => _leadType = v), SizedBox(width: AppSpacing.sm), _option("Investor", _leadType, (v) => _leadType = v)]),
              SizedBox(height: AppSpacing.sm),
              Row(children: [_option("Influencer", _leadType, (v) => _leadType = v, flex: 2), Expanded(flex: 3, child: Container())]),
              SizedBox(height: AppSpacing.md),
              Text("Lead Status*", style: AppTextStyles.body1),
              SizedBox(height: AppSpacing.sm),
              Row(children: [_option("Paid", _status, (v) => _status = v), SizedBox(width: AppSpacing.sm), _option("Book", _status, (v) => _status = v), SizedBox(width: AppSpacing.sm), _option("Hot", _status, (v) => _status = v), SizedBox(width: AppSpacing.sm), _option("Warm", _status, (v) => _status = v), SizedBox(width: AppSpacing.sm), _option("Cold", _status, (v) => _status = v), SizedBox(width: AppSpacing.sm), _option("Think", _status, (v) => _status = v)]),
              SizedBox(height: AppSpacing.sm),
              Row(children: [_option("Hold", _status, (v) => _status = v, flex: 2), SizedBox(width: AppSpacing.sm), _option("Out", _status, (v) => _status = v, flex: 2), Expanded(flex: 2, child: Container())]),
              SizedBox(height: AppSpacing.md),
              Text("Lead Source*", style: AppTextStyles.body1),
              SizedBox(height: AppSpacing.sm),
              Container(
                decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.sm)),
                child: Padding(padding: EdgeInsets.symmetric(horizontal: AppSpacing.md), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Expanded(child: TextFormField(controller: _ctrls['source']!, style: AppTextStyles.body2, decoration: InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: AppSpacing.md)), maxLines: 1)), Icon(Icons.arrow_drop_down, color: AppColors.textSecondary)])),
              ),
              SizedBox(height: AppSpacing.md),
              _field("Lead Remark", _ctrls['remark']!, lines: 3),
              SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: AppColors.border, width: 1))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(onPressed: () => widget.onBackPressed(context), child: Text("Cancel")),
            ElevatedButton(onPressed: _next, child: Text("Next")),
          ],
        ),
      ),
    );
  }
}