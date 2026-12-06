import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../models/book.dart';
import '../models/library_state.dart';

class BookScreen extends StatelessWidget {
  const BookScreen({super.key, required this.bookId, required this.libraryState});
  final String bookId;
  final LibraryState libraryState;

  @override
  Widget build(BuildContext context) {
    final book = findBook(bookId);
    if (book == null) {
      return Scaffold(appBar: AppBar(title: const Text('Книгу не знайдено')),
        body: Center(child: FilledButton(
          onPressed: () => context.go('/catalog'),
          child: const Text('Назад до каталогу'),
        )));
    }
    final id = book.id.padLeft(2, '0');
    return Scaffold(
      appBar: AppBar(title: const Text('Про книгу'), leading: IconButton(
        tooltip: 'До каталогу',
        onPressed: () => context.go('/catalog'),
        icon: const Icon(Icons.arrow_back),
      )),
      body: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: SingleChildScrollView(padding: const EdgeInsets.all(22),
          child: LayoutBuilder(builder: (context, limits) {
            final wide = limits.maxWidth > 580;
            final cover = ClipRRect(borderRadius: BorderRadius.circular(14),
              child: Image.asset('assets/fantasy/covers/cover_$id.jpg',
                fit: BoxFit.cover, width: wide ? 240 : 195));
            final text = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(book.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: const Color(0xFFFFDB91), fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(book.author, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 9),
              Chip(label: Text(book.genre)),
              const SizedBox(height: 20),
              Text(book.description, style: const TextStyle(fontSize: 17, height: 1.5)),
              const SizedBox(height: 24),
              AnimatedBuilder(animation: libraryState, builder: (context, _) {
                final reserved = libraryState.isReserved(book.id);
                return FilledButton.icon(
                  onPressed: reserved ? null : () => context.push('/catalog/book/$bookId/reserve'),
                  icon: const Icon(Icons.bookmark_add),
                  label: Text(reserved ? 'Вже заброньовано' : 'Забронювати'),
                );
              }),
              const SizedBox(height: 8),
              if (!libraryState.loggedIn)
                const Text('Для бронювання потрібен вхід у профіль читача.'),
            ]);
            return wide
                ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    cover, const SizedBox(width: 25), Expanded(child: text)])
                : Column(children: [cover, const SizedBox(height: 22), text]);
          }),
        ),
      )),
    );
  }
}
