import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../models/library_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.libraryState});
  final LibraryState libraryState;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _card = TextEditingController();
  @override
  void dispose() { _name.dispose(); _card.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Вхід до бібліотеки'), leading: IconButton(
        onPressed: () => context.go('/catalog'), icon: const Icon(Icons.close))),
      body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420),
          child: Card(child: Padding(padding: const EdgeInsets.all(22), child: Form(
            key: _form,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Icon(Icons.auto_stories, size: 56, color: Color(0xFFFFDB91)),
              const SizedBox(height: 12),
              const Text('Квиток читача', textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              TextFormField(controller: _name, decoration: const InputDecoration(
                labelText: 'Ім’я та прізвище', border: OutlineInputBorder()),
                validator: (v) => (v?.trim().isEmpty ?? true) ? 'Введіть ім’я' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _card, decoration: const InputDecoration(
                labelText: 'Номер читацького квитка', border: OutlineInputBorder()),
                validator: (v) => (v?.trim().isEmpty ?? true) ? 'Введіть номер' : null),
              const SizedBox(height: 22),
              FilledButton(onPressed: () {
                if (!_form.currentState!.validate()) return;

                // Remember the requested route before notifying GoRouter.
                final requested = GoRouterState.of(context).uri.queryParameters['from'];
                final destination = requested != null &&
                        requested.startsWith('/') &&
                        !requested.startsWith('//') &&
                        !requested.startsWith('/login')
                    ? requested
                    : '/catalog';
                final router = GoRouter.of(context);
                widget.libraryState.login(_name.text, _card.text);
                // Explicit navigation also works if a router refresh does not
                // immediately navigate away from the login form.
                router.go(destination);
              }, child: const Text('Увійти')),
            ]),
          )))),
        ),
      ),
    );
  }
}
