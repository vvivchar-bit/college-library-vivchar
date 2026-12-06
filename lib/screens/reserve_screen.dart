import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../models/book.dart';
import '../models/library_state.dart';

class ReserveScreen extends StatefulWidget {
  const ReserveScreen({super.key, required this.bookId, required this.libraryState});
  final String bookId;
  final LibraryState libraryState;
  @override
  State<ReserveScreen> createState() => _ReserveScreenState();
}

class _ReserveScreenState extends State<ReserveScreen> {
  DateTime? _returnDate;
  String _date(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}.${value.month.toString().padLeft(2, '0')}.${value.year}';

  @override
  Widget build(BuildContext context) {
    final book = findBook(widget.bookId);
    if (book == null) {
      return Scaffold(appBar: AppBar(title: const Text('Бронювання')),
        body: const Center(child: Text('Книгу не знайдено')));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Бронювання книги')),
      body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(20),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 500),
          child: Card(child: Padding(padding: const EdgeInsets.all(24), child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.bookmark_add, color: Color(0xFFFFDB91), size: 58),
              const SizedBox(height: 15),
              Text(book.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Читач: ${widget.libraryState.readerName}'),
              const SizedBox(height: 20),
              OutlinedButton.icon(onPressed: () async {
                final date = await context.push<DateTime>(
                  '/catalog/book/${widget.bookId}/reserve/date',
                );
                if (mounted && date != null) setState(() => _returnDate = date);
              }, icon: const Icon(Icons.calendar_month),
                label: Text(_returnDate == null ? 'Обрати дату повернення'
                  : 'Повернути до ${_date(_returnDate!)}')),
              const SizedBox(height: 22),
              FilledButton(onPressed: _returnDate == null ? null : () {
                final added = widget.libraryState.reserveBook(widget.bookId, _returnDate!);
                if (added) {
                  context.go('/my-books');
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Не вдалося забронювати книгу')));
                }
              }, child: const Text('Підтвердити бронювання')),
            ],
          )))),
        ),
      ),
    );
  }
}
