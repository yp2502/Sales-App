import 'package:addmission_app/first_page/baseform.dart';
import 'package:flutter/material.dart';
import 'package:addmission_app/theme/app_theme.dart';

class ATechDevelopersPage extends StatefulWidget {
  const ATechDevelopersPage({Key? key}) : super(key: key);

  @override
  _ATechDevelopersPageState createState() => _ATechDevelopersPageState();
}

class _ATechDevelopersPageState extends State<ATechDevelopersPage> {
  final _controllers = {
    'name': TextEditingController(),
    'company': TextEditingController(),
    'contact1': TextEditingController(),
    'contact2': TextEditingController(),
    'email': TextEditingController(),
    'room': TextEditingController(),
  };

  String _company = "A Tech Developers", _subCompany = "P2", _living = "", _address = "", _scheme = "";
  String? _bhk, _demo = "N", _leadStatus;
  int _downPayment = 0;
  double _rate = 0, _finalAmount = 0;
  DateTime? _bookingDate;
  TimeOfDay? _freeTime;
  bool _showCompanySelect = false;

  final _companies = ['Future Interior', 'A Tech Construction Company', 'A Tech IT Company', 'A Tech Educations', 'A Tech Consultancy', 'HLP Activity Centre', 'HLP High School', 'Mango Villa Resort', 'A Tech Developers'];
  final _subs = ["P1", "P2", "P3"];
  final _livingOpts = ["Rental", "Owned", "With Family", "Other"];
  final _addresses = ["Mumbai", "Pune", "Bangalore", "Delhi", "Other"];
  final _schemes = ["Regular", "Premium", "Luxury", "Budget"];

  @override
  void initState() {
    super.initState();
    _bookingDate = DateTime.now();
    _freeTime = TimeOfDay.now();
  }

  @override
  void dispose() {
    _controllers.values.forEach((c) => c.dispose());
    super.dispose();
  }

  void _selectCompany(String c) {
    setState(() {
      _company = c;
      _showCompanySelect = false;
    });
    if (c != "A Tech Developers") {
      Navigator.pushReplacement(context, MaterialPageRoute(
        builder: (ctx) => CompleteSalesForm(companyName: c, onBackPressed: (ctx) => Navigator.pop(ctx))
      ));
    }
  }

  Widget _companySelect() => Scaffold(
    backgroundColor: AppColors.surface,
    appBar: AppBar(
      title: Text("Company", style: AppTextStyles.h2),
      automaticallyImplyLeading: false,
    ),
    body: Column(
      children: [
        Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: TextField(decoration: InputDecoration(hintText: "Search", border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
        ),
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
        Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: () => setState(() => _showCompanySelect = false), child: Text("Done")),
          ),
        ),
      ],
    ),
  );

  Widget _field(String label, TextEditingController ctrl, {TextInputType type = TextInputType.text}) => Padding(
    padding: EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.md, top: AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.body1),
        SizedBox(height: AppSpacing.sm),
        Container(
          height: 50,
          decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.sm)),
          child: TextField(controller: ctrl, keyboardType: type, style: AppTextStyles.body2, decoration: InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.md), border: InputBorder.none)),
        ),
      ],
    ),
  );

  Widget _dropdown(String label, String val, List<String> opts, Function(String) onChange) => Padding(
    padding: EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.md, top: AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.body1),
        SizedBox(height: AppSpacing.sm),
        Container(
          height: 50,
          decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.sm)),
          child: DropdownButtonHideUnderline(
            child: ButtonTheme(
              alignedDropdown: true,
              child: DropdownButton<String>(
                isExpanded: true,
                value: val.isEmpty ? null : val,
                hint: Padding(padding: EdgeInsets.symmetric(horizontal: AppSpacing.md), child: Text("Select ${label.split('*')[0].trim()}", style: AppTextStyles.body2)),
                onChanged: (v) => setState(() => onChange(v!)),
                style: AppTextStyles.body2,
                items: opts.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _chips(List<String> opts, String? sel, Function(String) onSel, {bool top = false}) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: opts.map((o) {
      bool isSel = sel == o;
      return GestureDetector(
        onTap: () => onSel(o),
        child: Container(
          width: top ? 72 : (o == "RP" || o == "Out") ? 58 : 98,
          height: 42,
          decoration: BoxDecoration(color: isSel ? AppColors.primary.withOpacity(0.2) : Colors.transparent, border: Border.all(color: isSel ? AppColors.primary : AppColors.border), borderRadius: BorderRadius.circular(AppRadius.sm)),
          child: Center(child: Text(o, style: AppTextStyles.body2.copyWith(color: isSel ? AppColors.primaryDark : AppColors.textSecondary, fontWeight: isSel ? FontWeight.bold : FontWeight.normal))),
        ),
      );
    }).toList(),
  );

  Widget _numberField(String label, double val, Function() inc, Function() dec) => Padding(
    padding: EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.md, top: AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.body1),
        SizedBox(height: AppSpacing.sm),
        Container(
          height: 50,
          decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.sm)),
          child: Row(
            children: [
              Expanded(child: Padding(padding: EdgeInsets.symmetric(horizontal: AppSpacing.md), child: Text(val.toStringAsFixed(0), style: AppTextStyles.body1))),
              IconButton(icon: Icon(Icons.remove, color: AppColors.textSecondary), onPressed: dec),
              IconButton(icon: Icon(Icons.add, color: AppColors.textSecondary), onPressed: inc),
            ],
          ),
        ),
      ],
    ),
  );

  String _fmtDate(DateTime d) => "${d.day} ${['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][d.month - 1]} ${d.year}";
  String _fmtTime(TimeOfDay t) => "${t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod}:${t.minute.toString().padLeft(2, '0')} ${t.period == DayPeriod.am ? 'AM' : 'PM'}";

  void _save() {
    if (_controllers['name']!.text.isEmpty || _controllers['contact1']!.text.isEmpty || _leadStatus == null) {
      _showDialog("Error", "Required fields missing!");
      return;
    }
    _showDialog("Success", "Form saved successfully!", pop2: true);
  }

  void _showDialog(String title, String msg, {bool pop2 = false}) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(title, style: AppTextStyles.h4),
        content: Text(msg, style: AppTextStyles.body2),
        actions: [TextButton(child: Text("OK"), onPressed: () {
          Navigator.pop(ctx);
          if (pop2) Navigator.pop(context);
        })],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_showCompanySelect) return _companySelect();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Row(children: [Text("ATECH", style: AppTextStyles.h4.copyWith(color: AppColors.textOnYellow)), SizedBox(width: AppSpacing.sm), Text("Sales App Form", style: AppTextStyles.h4.copyWith(color: AppColors.textOnYellow))]),
        leading: IconButton(icon: Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Divider(color: AppColors.border, height: 1),
            Padding(
              padding: EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.md, top: AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Company*", style: AppTextStyles.body1),
                  SizedBox(height: AppSpacing.sm),
                  GestureDetector(
                    onTap: () => setState(() => _showCompanySelect = true),
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.sm)),
                      child: Padding(padding: EdgeInsets.symmetric(horizontal: AppSpacing.md), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(_company, style: AppTextStyles.body1), Icon(Icons.arrow_drop_down, color: AppColors.textSecondary)])),
                    ),
                  ),
                ],
              ),
            ),
            _dropdown("Sub Company", _subCompany, _subs, (v) => _subCompany = v),
            Padding(padding: EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.md, top: AppSpacing.md), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("Visiting Card Front", style: AppTextStyles.body1), SizedBox(height: AppSpacing.sm), InkWell(onTap: () {}, child: Container(height: 50, decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.sm)), child: Center(child: Icon(Icons.camera_alt, color: AppColors.textSecondary))))])),
            Padding(padding: EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.md, top: AppSpacing.md), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("Date & Time*", style: AppTextStyles.body1), SizedBox(height: AppSpacing.sm), Container(height: 50, decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.sm)), child: Row(children: [Expanded(child: Padding(padding: EdgeInsets.symmetric(horizontal: AppSpacing.md), child: Text("${_fmtDate(_bookingDate ?? DateTime.now())} at ${_fmtTime(_freeTime ?? TimeOfDay.now())}", style: AppTextStyles.body1))), Padding(padding: EdgeInsets.only(right: AppSpacing.md), child: Icon(Icons.calendar_today, color: AppColors.textSecondary))]))])),
            _field("Lead Name*", _controllers['name']!),
            _field("Lead Company", _controllers['company']!),
            _field("Lead Contact 1*", _controllers['contact1']!, type: TextInputType.phone),
            Divider(color: AppColors.border, height: 1),
            _field("Lead Contact 2", _controllers['contact2']!, type: TextInputType.phone),
            _dropdown("Lead Address", _address, _addresses, (v) => _address = v),
            _field("Lead Email", _controllers['email']!, type: TextInputType.emailAddress),
            Padding(padding: EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.md, top: AppSpacing.md), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("Lead Status*", style: AppTextStyles.body1), SizedBox(height: AppSpacing.sm), _chips(["Paid", "Quote", "Demo", "Hot", "Meet"], _leadStatus, (v) => setState(() => _leadStatus = v), top: true), SizedBox(height: AppSpacing.sm), _chips(["Pending", "Sponsor", "Thinking", "RP", "Out"], _leadStatus, (v) => setState(() => _leadStatus = v))])),
            Padding(padding: EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.md, top: AppSpacing.md), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("Demo Done", style: AppTextStyles.body1), SizedBox(height: AppSpacing.sm), Row(children: [Expanded(child: GestureDetector(onTap: () => setState(() => _demo = "N"), child: Container(height: 42, decoration: BoxDecoration(color: _demo == "N" ? AppColors.primary.withOpacity(0.2) : Colors.transparent, border: Border.all(color: _demo == "N" ? AppColors.primary : AppColors.border), borderRadius: BorderRadius.circular(AppRadius.sm)), child: Center(child: Text("N", style: AppTextStyles.body2.copyWith(color: _demo == "N" ? AppColors.primaryDark : AppColors.textSecondary, fontWeight: _demo == "N" ? FontWeight.bold : FontWeight.normal)))))), SizedBox(width: AppSpacing.sm), Expanded(child: GestureDetector(onTap: () => setState(() => _demo = "Y"), child: Container(height: 42, decoration: BoxDecoration(color: _demo == "Y" ? AppColors.primary.withOpacity(0.2) : Colors.transparent, border: Border.all(color: _demo == "Y" ? AppColors.primary : AppColors.border), borderRadius: BorderRadius.circular(AppRadius.sm)), child: Center(child: Text("Y", style: AppTextStyles.body2.copyWith(color: _demo == "Y" ? AppColors.primaryDark : AppColors.textSecondary, fontWeight: _demo == "Y" ? FontWeight.bold : FontWeight.normal))))))])])),
            _dropdown("Currently Living", _living, _livingOpts, (v) => _living = v),
            Padding(padding: EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.md, top: AppSpacing.md), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("Needs BHK", style: AppTextStyles.body1), SizedBox(height: AppSpacing.sm), _chips(["1RK", "1BHK", "2BHK", "3BHK"], _bhk, (v) => setState(() => _bhk = v))])),
            Divider(color: AppColors.border, height: 1),
            _field("Room Number", _controllers['room']!),
            _dropdown("Scheme", _scheme, _schemes, (v) => _scheme = v),
            Padding(padding: EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.md, top: AppSpacing.md), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("Down Payment", style: AppTextStyles.body1), SizedBox(height: AppSpacing.sm), _chips(["3L", "5L", "10L", "15L", "20L", "25L", "30L"], _downPayment.toString() + "L", (v) => setState(() => _downPayment = int.parse(v.replaceAll("L", ""))), top: true), SizedBox(height: AppSpacing.sm), GestureDetector(onTap: () => setState(() => _downPayment = 50), child: Container(width: double.infinity, height: 42, decoration: BoxDecoration(color: _downPayment == 50 ? AppColors.primary.withOpacity(0.2) : Colors.transparent, border: Border.all(color: _downPayment == 50 ? AppColors.primary : AppColors.border), borderRadius: BorderRadius.circular(AppRadius.sm)), child: Center(child: Text("50L", style: AppTextStyles.body2.copyWith(color: _downPayment == 50 ? AppColors.primaryDark : AppColors.textSecondary, fontWeight: _downPayment == 50 ? FontWeight.bold : FontWeight.normal)))))])),
            _numberField("Rate Per Sq Ft", _rate, () => setState(() => _rate += 100), () => setState(() {if (_rate >= 100) _rate -= 100;})),
            _numberField("Final Amount", _finalAmount, () => setState(() => _finalAmount += 100000), () => setState(() {if (_finalAmount >= 100000) _finalAmount -= 100000;})),
            Padding(padding: EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.md, top: AppSpacing.md), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("Booking Date", style: AppTextStyles.body1), SizedBox(height: AppSpacing.sm), InkWell(onTap: () async {final d = await showDatePicker(context: context, initialDate: _bookingDate ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2030)); if (d != null) setState(() => _bookingDate = d);}, child: Container(height: 50, decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.sm)), child: Row(children: [Expanded(child: Padding(padding: EdgeInsets.symmetric(horizontal: AppSpacing.md), child: Text(_bookingDate != null ? _fmtDate(_bookingDate!) : "Select date", style: AppTextStyles.body1))), Padding(padding: EdgeInsets.only(right: AppSpacing.md), child: Icon(Icons.calendar_today, color: AppColors.textSecondary))])))])),
            Padding(padding: EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.md, top: AppSpacing.md), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("Free Time", style: AppTextStyles.body1), SizedBox(height: AppSpacing.sm), InkWell(onTap: () async {final t = await showTimePicker(context: context, initialTime: _freeTime ?? TimeOfDay.now()); if (t != null) setState(() => _freeTime = t);}, child: Container(height: 50, decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(AppRadius.sm)), child: Row(children: [Expanded(child: Padding(padding: EdgeInsets.symmetric(horizontal: AppSpacing.md), child: Text(_freeTime != null ? _fmtTime(_freeTime!) : "Select time", style: AppTextStyles.body1))), Padding(padding: EdgeInsets.only(right: AppSpacing.md), child: Icon(Icons.access_time, color: AppColors.textSecondary))])))])),
            Padding(padding: EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.lg), child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")), ElevatedButton(onPressed: _save, child: Text("Save"))])),
          ],
        ),
      ),
    );
  }
}