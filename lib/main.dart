import 'package:flutter/material.dart';

void main() => runApp(const StudyPlannerApp());

class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'My Study Planner',
        theme: ThemeData(useMaterial3: true, fontFamily: 'Roboto', scaffoldBackgroundColor: const Color(0xFFF4F5F2), colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF315B50))),
        home: const PlannerHomePage(),
      );
}

class PlannerHomePage extends StatefulWidget {
  const PlannerHomePage({super.key});
  @override
  State<PlannerHomePage> createState() => _PlannerHomePageState();
}

class _PlannerHomePageState extends State<PlannerHomePage> {
  // LOGIC: Goals are held in memory for this phase.
  final List<Map<String, dynamic>> _goals = [
    {'subject': 'Biology', 'task': 'Cell structure and functions', 'hours': 2.5, 'done': false, 'icon': Icons.biotech_rounded, 'tint': const Color(0xFFE3EEE9)},
    {'subject': 'Mathematics', 'task': 'Practice integration problems', 'hours': 1.5, 'done': true, 'icon': Icons.functions_rounded, 'tint': const Color(0xFFF4EAD8)},
    {'subject': 'English', 'task': 'Read and annotate chapter 4', 'hours': 1.0, 'done': false, 'icon': Icons.auto_stories_rounded, 'tint': const Color(0xFFEAE7F2)},
  ];

  final TextEditingController _searchController = TextEditingController();
  String _filter = 'All';

  List<Map<String, dynamic>> get _visibleGoals => _goals.where((g) {
    final matchesSearch = ((g['subject'] as String) + ' ' + (g['task'] as String)).toLowerCase().contains(_searchController.text.toLowerCase());
    final matchesFilter = _filter == 'All' || (_filter == 'Open' && g['done'] == false) || (_filter == 'Done' && g['done'] == true);
    return matchesSearch && matchesFilter;
  }).toList();

  double get _totalHours => _goals.fold(0, (sum, goal) => sum + (goal['hours'] as num).toDouble());
  int get _completed => _goals.where((goal) => goal['done'] == true).length;
  int get _remaining => _goals.length - _completed;

  // LOGIC: Shows a small validated form and adds its result to the in-memory list.
  Future<void> _addGoal() async {
    final subject = TextEditingController();
    final task = TextEditingController();
    final hours = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Plan a study session', style: TextStyle(fontWeight: FontWeight.w800)),
        content: Form(key: formKey, child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(controller: subject, decoration: const InputDecoration(labelText: 'Subject', prefixIcon: Icon(Icons.school_outlined)), validator: (v) => v == null || v.trim().isEmpty ? 'Enter a subject' : null),
          TextFormField(controller: task, decoration: const InputDecoration(labelText: 'What will you study?', prefixIcon: Icon(Icons.edit_note_rounded))),
          TextFormField(controller: hours, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Planned hours', prefixIcon: Icon(Icons.schedule_rounded)), validator: (v) { final n = double.tryParse(v ?? ''); return n == null || n <= 0 ? 'Enter hours greater than 0' : null; }),
        ])),
        actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')), FilledButton(onPressed: () { if (formKey.currentState!.validate()) Navigator.pop(dialogContext, {'subject': subject.text.trim(), 'task': task.text.trim().isEmpty ? 'Focused study session' : task.text.trim(), 'hours': double.parse(hours.text), 'done': false, 'icon': Icons.menu_book_rounded, 'tint': const Color(0xFFE3EEE9)}); }, child: const Text('Add session'))],
      ),
    );
    subject.dispose(); task.dispose(); hours.dispose();
    if (result != null && mounted) setState(() => _goals.add(result));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(backgroundColor: const Color(0xFFF4F5F2), title: const Text('My Study Planner', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -.5)), actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.account_circle_outlined), tooltip: 'Profile'), const SizedBox(width: 8)]),
        body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 820), child: ListView(padding: const EdgeInsets.fromLTRB(22, 10, 22, 110), children: [
          Row(children: [const Icon(Icons.wb_sunny_outlined, size: 17, color: Color(0xFFAF7E34)), const SizedBox(width: 8), Text('TUESDAY  ·  16 DECEMBER', style: TextStyle(fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w800, color: Colors.blueGrey.shade600))]),
          const SizedBox(height: 15),
          // STATIC: Branded focus panel sets the planner's visual identity.
          Container(height: 190, padding: const EdgeInsets.all(23), clipBehavior: Clip.antiAlias, decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF18382F), Color(0xFF315B50), Color(0xFF54705A)]), borderRadius: BorderRadius.circular(27), boxShadow: [BoxShadow(color: const Color(0xFF203D34).withValues(alpha: .18), blurRadius: 24, offset: const Offset(0, 12))]), child: Stack(children: [
            Positioned(right: -20, top: -55, child: Container(width: 185, height: 185, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: .10), width: 28)))),
            Positioned(right: 27, top: 16, child: Container(width: 92, height: 92, decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF315A4B)), child: const Icon(Icons.school_rounded, color: Color(0xFFE9C982), size: 42))),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .10), borderRadius: BorderRadius.circular(30)), child: const Text('YOUR DAILY STUDY RITUAL', style: TextStyle(color: Color(0xFFD7E3DA), fontSize: 9, letterSpacing: 1.3, fontWeight: FontWeight.bold))), const Spacer(), const Text('Make room\nfor curiosity.', style: TextStyle(color: Colors.white, fontSize: 29, height: 1.04, fontWeight: FontWeight.w700, letterSpacing: -.6)), const SizedBox(height: 10), Text('$_remaining sessions ready when you are', style: const TextStyle(color: Color(0xFFC4D1C9), fontSize: 12))]),
          ])),
          const SizedBox(height: 20),
          // STATIC: Summary cards show live values from the goal list.
          Row(children: [Expanded(child: _SummaryCard(label: 'PLANNED', value: _totalHours.toStringAsFixed(_totalHours % 1 == 0 ? 0 : 1), suffix: 'hrs', icon: Icons.timelapse_rounded, tint: const Color(0xFFE6EEE9))), const SizedBox(width: 9), Expanded(child: _SummaryCard(label: 'DONE', value: '$_completed', suffix: 'goals', icon: Icons.check_circle_outline_rounded, tint: const Color(0xFFF2EAD9))), const SizedBox(width: 9), Expanded(child: _SummaryCard(label: 'TO GO', value: '$_remaining', suffix: 'goals', icon: Icons.flag_outlined, tint: const Color(0xFFEAE7F1)))]),
          const SizedBox(height: 24),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Today’s focus', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, letterSpacing: -.5, color: Color(0xFF202923))), Text('${_goals.length.toString().padLeft(2, '0')} SESSIONS', style: const TextStyle(fontSize: 9, letterSpacing: 1.2, fontWeight: FontWeight.w800, color: Color(0xFF718078)))]),
          const SizedBox(height: 12),
          TextField(controller: _searchController, onChanged: (_) => setState(() {}), decoration: InputDecoration(hintText: 'Search subjects or tasks', prefixIcon: const Icon(Icons.search_rounded), filled: true, fillColor: Colors.white, contentPadding: const EdgeInsets.symmetric(vertical: 12), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none))),
          const SizedBox(height: 10),
          Wrap(spacing: 8, children: ['All', 'Open', 'Done'].map((f) => ChoiceChip(label: Text(f), selected: _filter == f, onSelected: (_) => setState(() => _filter = f), selectedColor: const Color(0xFFDCE8E1))).toList()),
          const SizedBox(height: 5), const Text('A considered plan for a clearer mind.', style: TextStyle(color: Color(0xFF7C837D), fontSize: 13)), const SizedBox(height: 13),
          // CONNECTION: Goal changes update the interface through setState.
          if (_goals.isEmpty) const Padding(padding: EdgeInsets.all(28), child: Center(child: Text('A fresh page. Add your first study goal.'))),
          ..._visibleGoals.map((goal) { final i = _goals.indexOf(goal); final done = goal['done'] as bool; return Card(elevation: 1, shadowColor: const Color(0xFF203D34).withValues(alpha: .07), color: const Color(0xFFFEFFFD), margin: const EdgeInsets.only(bottom: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)), child: ListTile(onTap: () => setState(() => goal['done'] = !done), contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6), leading: Container(width: 44, height: 44, decoration: BoxDecoration(color: goal['tint'] as Color, borderRadius: BorderRadius.circular(14)), child: Icon(goal['icon'] as IconData, color: const Color(0xFF315A4B), size: 21)), title: Text(goal['subject'] as String, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, decoration: done ? TextDecoration.lineThrough : null, color: done ? Colors.blueGrey : const Color(0xFF202923))), subtitle: Padding(padding: const EdgeInsets.only(top: 4), child: Text(goal['task'] as String, style: const TextStyle(fontSize: 11, color: Color(0xFF7C837D)))), trailing: Row(mainAxisSize: MainAxisSize.min, children: [Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [Text('${goal['hours']}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF315A4B))), const Text('HRS', style: TextStyle(fontSize: 8, letterSpacing: 1, color: Color(0xFF929A93), fontWeight: FontWeight.bold))]), const SizedBox(width: 5), Checkbox(value: done, activeColor: const Color(0xFF315A4B), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)), onChanged: (_) => setState(() => goal['done'] = !done)), IconButton(tooltip: 'Delete goal', onPressed: () => setState(() => _goals.removeAt(i)), icon: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF929A93))) ]))); }),
          const SizedBox(height: 6),
          Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: const Color(0xFFE9E9DF), borderRadius: BorderRadius.circular(18)), child: const Row(children: [Icon(Icons.tips_and_updates_outlined, size: 20, color: Color(0xFF8C713D)), SizedBox(width: 11), Expanded(child: Text('A short break between subjects can help ideas settle.', style: TextStyle(color: Color(0xFF59645C), fontSize: 12, height: 1.3)))])),
        ])))),
        floatingActionButton: FloatingActionButton.extended(onPressed: _addGoal, backgroundColor: const Color(0xFFE9C982), foregroundColor: const Color(0xFF203D34), icon: const Icon(Icons.add_rounded), label: const Text('New goal', style: TextStyle(fontWeight: FontWeight.w700))),
      );
}

// STATIC: Reusable compact summary tile.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.label, required this.value, required this.suffix, required this.icon, required this.tint});
  final String label, value, suffix;
  final IconData icon;
  final Color tint;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Colors.white, Color(0xFFF8FAF6)]), borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFFE6EBE5)), boxShadow: [BoxShadow(color: const Color(0xFF203D34).withValues(alpha: .045), blurRadius: 14, offset: const Offset(0, 5))]), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(width: 29, height: 29, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(9)), child: Icon(icon, size: 16, color: const Color(0xFF315A4B))), const SizedBox(height: 9), Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [Text(value, style: const TextStyle(fontSize: 20, height: 1, fontWeight: FontWeight.w800, color: Color(0xFF203D34))), const SizedBox(width: 4), Flexible(child: Text(suffix, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9, color: Color(0xFF7C837D))))]), const SizedBox(height: 5), Text(label, style: const TextStyle(fontSize: 8, letterSpacing: 1, fontWeight: FontWeight.w800, color: Color(0xFF929A93)))]));
}




