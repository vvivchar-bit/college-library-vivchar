import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ReturnDateScreen extends StatefulWidget {
  const ReturnDateScreen({super.key});
  @override
  State<ReturnDateScreen> createState() => _ReturnDateScreenState();
}

class _ReturnDateScreenState extends State<ReturnDateScreen> {
  DateTime? _selectedDate;
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Дата повернення')),
      body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(16),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 550),
          child: Column(children: [
            CalendarDatePicker(
              initialDate: _selectedDate ?? now.add(const Duration(days: 7)),
              firstDate: DateTime(now.year, now.month, now.day),
              lastDate: now.add(const Duration(days: 90)),
              onDateChanged: (date) => setState(() => _selectedDate = date),
            ),
            const SizedBox(height: 15),
            FilledButton.icon(
              onPressed: _selectedDate == null ? null : () => context.pop(_selectedDate),
              icon: const Icon(Icons.check),
              label: const Text('Підтвердити дату'),
            ),
          ]),
        ),
      )),
    );
  }
}
