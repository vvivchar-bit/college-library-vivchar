import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../models/book.dart';
import '../models/library_state.dart';

class MyBooksScreen extends StatelessWidget {
  const MyBooksScreen({super.key, required this.libraryState});
  final LibraryState libraryState;
  String _date(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}.${value.month.toString().padLeft(2, '0')}.${value.year}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Мої книги')),
      body: AnimatedBuilder(animation: libraryState, builder: (context, child) {
        if (!libraryState.loggedIn) {
          return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.lock_outline, size: 70),
            const SizedBox(height: 12),
            const Text('Увійдіть, щоб переглянути заброньовані книги.'),
            const SizedBox(height: 18),
            FilledButton(onPressed: () => context.go('/login?from=/my-books'),
              child: const Text('Увійти')),
          ]));
        }
        if (libraryState.reservations.isEmpty) {
          return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.menu_book, size: 74, color: Color(0xFFFFDB91)),
            const SizedBox(height: 14),
            const Text('Поки немає заброньованих книг.'),
            const SizedBox(height: 15),
            FilledButton(onPressed: () => context.go('/catalog'),
              child: const Text('До каталогу')),
          ]));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: libraryState.reservations.length,
          itemBuilder: (context, index) {
            final reservation = libraryState.reservations[index];
            final book = findBook(reservation.bookId);
            if (book == null) return const SizedBox.shrink();
            return Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 680),
              child: Card(child: ListTile(
                title: Text(book.title),
                subtitle: Text('${book.author}\nПовернути до ${_date(reservation.returnDate)}'),
                isThreeLine: true,
                leading: const Icon(Icons.book, color: Color(0xFFFFDB91)),
                trailing: IconButton(icon: const Icon(Icons.assignment_return),
                  tooltip: 'Повернути книгу', onPressed: () async {
                    final confirmed = await showDialog<bool>(context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('Повернути книгу?'),
                        content: Text(book.title),
                        actions: [
                          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false),
                            child: const Text('Скасувати')),
                          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true),
                            child: const Text('Повернути')),
                        ],
                      ));
                    if (confirmed == true) libraryState.returnBook(book.id);
                  }),
                onTap: () => context.go('/catalog/book/${book.id}'),
              )),
            ));
          },
        );
      }),
    );
  }
}
