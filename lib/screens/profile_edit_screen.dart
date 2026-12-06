import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../models/library_state.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key, required this.libraryState});
  final LibraryState libraryState;

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  late final TextEditingController _name;
  late final TextEditingController _card;
  bool _exitDialogOpen = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.libraryState.readerName);
    _card = TextEditingController(text: widget.libraryState.cardNumber);
  }

  @override
  void dispose() {
    _name.dispose();
    _card.dispose();
    super.dispose();
  }

  bool get _dirty =>
      _name.text.trim() != widget.libraryState.readerName ||
      _card.text.trim() != widget.libraryState.cardNumber;

  Future<void> _leaveEditor() async {
    if (_exitDialogOpen) return;
    if (_dirty) {
      _exitDialogOpen = true;
      final shouldLeave = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Незбережені зміни'),
          content: const Text('Вийти без збереження змін профілю?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Залишитися'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Вийти'),
            ),
          ],
        ),
      );
      _exitDialogOpen = false;
      if (!mounted || shouldLeave != true) return;
    }
    if (!mounted) return;
    context.go('/profile');
  }

  void _save() {
    if (_name.text.trim().isEmpty || _card.text.trim().isEmpty) return;
    widget.libraryState.updateProfile(_name.text, _card.text);
    context.go('/profile');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _leaveEditor();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Редагування профілю'),
          leading: IconButton(
            tooltip: 'Назад',
            icon: const Icon(Icons.arrow_back),
            onPressed: _leaveEditor,
          ),
        ),
        body: Center(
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
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Ім’я та прізвище',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _card,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Читацький квиток',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: _name.text.trim().isEmpty ||
                                _card.text.trim().isEmpty
                            ? null
                            : _save,
                        child: const Text('Зберегти зміни'),
                      ),
                      TextButton(
                        onPressed: _leaveEditor,
                        child: const Text('Скасувати'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
