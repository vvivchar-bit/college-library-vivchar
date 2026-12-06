import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../models/library_state.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.libraryState});
  final LibraryState libraryState;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _card;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.libraryState.readerName);
    _card = TextEditingController(text: widget.libraryState.cardNumber);
    widget.libraryState.addListener(_syncProfile);
  }

  void _syncProfile() {
    if (!mounted) return;
    _name.text = widget.libraryState.readerName;
    _card.text = widget.libraryState.cardNumber;
    setState(() {});
  }

  @override
  void dispose() {
    widget.libraryState.removeListener(_syncProfile);
    _name.dispose();
    _card.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Профіль читача')),
      body: AnimatedBuilder(
        animation: widget.libraryState,
        builder: (context, _) {
          if (!widget.libraryState.loggedIn) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.person_outline, size: 74),
                  const SizedBox(height: 14),
                  const Text('Для перегляду профілю увійдіть до бібліотеки.'),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: () => context.go('/login?from=/profile'),
                    child: const Text('Увійти'),
                  ),
                ],
              ),
            );
          }

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 550),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.account_circle,
                            color: Color(0xFFFFDB91), size: 72),
                        const SizedBox(height: 18),
                        TextField(
                          controller: _name,
                          enabled: false,
                          decoration: const InputDecoration(
                            labelText: 'Ім’я та прізвище',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 15),
                        TextField(
                          controller: _card,
                          enabled: false,
                          decoration: const InputDecoration(
                            labelText: 'Читацький квиток',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: () => context.push('/profile/edit'),
                          icon: const Icon(Icons.edit),
                          label: const Text('Редагувати профіль'),
                        ),
                        const SizedBox(height: 9),
                        OutlinedButton(
                          onPressed: () {
                            widget.libraryState.logout();
                            context.go('/catalog');
                          },
                          child: const Text('Вийти з акаунта'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
