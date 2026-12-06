import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/book.dart';

/// The agreed design is used as one complete, unmodified illustration.
/// Hit areas are placed at the corresponding positions on its 1671x941 canvas.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, this.genre});

  final String? genre;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen>
    with SingleTickerProviderStateMixin {
  static const double _artWidth = 1671;
  static const double _artHeight = 941;
  static const _gold = Color(0xFFFFDB91);

  static const _genres = <String>[
    'Усі',
    'Класика',
    'Пригоди',
    'Фантастика',
    'Програмування',
  ];

  static const _categoryRects = <Rect>[
    Rect.fromLTWH(347, 184, 132, 59),
    Rect.fromLTWH(493, 184, 177, 59),
    Rect.fromLTWH(682, 184, 165, 59),
    Rect.fromLTWH(860, 184, 224, 59),
    Rect.fromLTWH(1095, 184, 261, 59),
  ];

  // 16 spines, in the exact order shown in the approved image.
  static const _bookRects = <Rect>[
    Rect.fromLTWH(434, 303, 109, 232),
    Rect.fromLTWH(552, 303, 117, 232),
    Rect.fromLTWH(674, 303, 108, 232),
    Rect.fromLTWH(782, 303, 119, 232),
    Rect.fromLTWH(902, 303, 122, 232),
    Rect.fromLTWH(1025, 303, 117, 232),
    Rect.fromLTWH(1139, 303, 117, 232),
    Rect.fromLTWH(1259, 303, 100, 232),
    Rect.fromLTWH(434, 571, 109, 228),
    Rect.fromLTWH(552, 571, 117, 228),
    Rect.fromLTWH(674, 571, 108, 228),
    Rect.fromLTWH(782, 571, 119, 228),
    Rect.fromLTWH(902, 571, 122, 228),
    Rect.fromLTWH(1025, 571, 117, 228),
    Rect.fromLTWH(1139, 571, 117, 228),
    Rect.fromLTWH(1259, 571, 100, 228),
  ];

  final GlobalKey _canvasKey = GlobalKey();
  final TextEditingController _search = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  late final AnimationController _turn;
  OverlayEntry? _turnOverlay;
  String _query = '';
  bool _openingBook = false;

  @override
  void initState() {
    super.initState();
    _turn = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
  }

  @override
  void dispose() {
    _turnOverlay?.remove();
    _turnOverlay?.dispose();
    _turn.dispose();
    _searchFocus.dispose();
    _search.dispose();
    super.dispose();
  }

  bool _matches(Book book, String selectedGenre) {
    if (selectedGenre != 'Усі' && book.genre != selectedGenre) return false;
    final query = _query.toLowerCase().trim();
    if (query.isEmpty) return true;
    return book.title.toLowerCase().contains(query) ||
        book.author.toLowerCase().contains(query);
  }

  void _changeGenre(String genre) {
    _searchFocus.unfocus();
    if (genre == 'Усі') {
      context.go('/catalog');
    } else {
      context.go(Uri(
        path: '/catalog',
        queryParameters: {'genre': genre},
      ).toString());
    }
  }

  Future<void> _openBook(int index) async {
    if (index < 0 || index >= books.length) return;
    final canvasBox = _canvasKey.currentContext?.findRenderObject();
    if (canvasBox is! RenderBox) return;
    final bookRect = _bookRects[index];
    final start = Rect.fromPoints(
      canvasBox.localToGlobal(bookRect.topLeft),
      canvasBox.localToGlobal(bookRect.bottomRight),
    );
    await _animateBook(index, start);
  }

  Future<void> _openMobileBook(int index, BuildContext bookContext) async {
    final box = bookContext.findRenderObject();
    if (box is! RenderBox) return;
    final start = box.localToGlobal(Offset.zero) & box.size;
    await _animateBook(index, start);
  }

  Future<void> _animateBook(int index, Rect start) async {
    if (_openingBook || index < 0 || index >= books.length) return;
    final book = books[index];
    _searchFocus.unfocus();
    _openingBook = true;

    final screen = MediaQuery.sizeOf(context);
    final coverWidth = math.min(300.0, screen.width * .76);
    final coverHeight = math.min(410.0, screen.height * .70);
    final end = Rect.fromCenter(
      center: Offset(screen.width / 2, screen.height / 2),
      width: coverWidth,
      height: coverHeight,
    );

    _turnOverlay = OverlayEntry(
      builder: (context) => _BookTurnOverlay(
        animation: _turn,
        start: start,
        end: end,
        book: book,
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(_turnOverlay!);
    try {
      await _turn.forward(from: 0).orCancel;
    } on TickerCanceled {
      return;
    } finally {
      _turnOverlay?.remove();
      _turnOverlay?.dispose();
      _turnOverlay = null;
      _openingBook = false;
    }

    if (!mounted) return;
    context.go('/catalog/book/${book.id}');
  }

  Widget _hitArea(Rect rect, VoidCallback onTap, String label) {
    return Positioned.fromRect(
      rect: rect,
      child: Semantics(
        button: true,
        label: label,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }

  Widget _canvas(String selectedGenre) {
    final visible = [
      for (final book in books) _matches(book, selectedGenre),
    ];

    return SizedBox(
      key: _canvasKey,
      width: _artWidth,
      height: _artHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Everything in this illustration comes from the user's approved mockup.
          Positioned.fill(
            child: Image.asset(
              'assets/fantasy/approved_catalog.png',
              width: _artWidth,
              height: _artHeight,
              fit: BoxFit.fill,
            ),
          ),

          // Built-in sidebar in the image, with real GoRouter navigation.
          _hitArea(
            const Rect.fromLTWH(26, 248, 244, 73),
            () => context.go('/catalog'),
            'Каталог',
          ),
          _hitArea(
            const Rect.fromLTWH(31, 322, 230, 58),
            () => context.go('/my-books'),
            'Мої книги',
          ),
          _hitArea(
            const Rect.fromLTWH(31, 387, 230, 64),
            () => context.go('/profile'),
            'Профіль',
          ),

          // Search overlays only the text inside the existing glowing field.
          // The field frame, dragon and all other decorations remain untouched.
          Positioned(
            left: 1020,
            top: 121,
            width: 368,
            height: 41,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7),
              decoration: BoxDecoration(
                color: const Color(0xFF131329),
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                controller: _search,
                focusNode: _searchFocus,
                onChanged: (value) => setState(() => _query = value),
                style: const TextStyle(color: Colors.white, fontSize: 19),
                cursorColor: _gold,
                decoration: const InputDecoration(
                  hintText: 'Пошук книги чи автора...',
                  hintStyle: TextStyle(color: Color(0xFFECE3F4), fontSize: 17),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 9),
                ),
              ),
            ),
          ),

          for (var i = 0; i < _categoryRects.length; i++) ...[
            if (selectedGenre == _genres[i] && i != 0)
              Positioned.fromRect(
                rect: _categoryRects[i],
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(40),
                      border: Border.all(
                        color: const Color(0xFFEAB3FF),
                        width: 4,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x88BD5BFF),
                          blurRadius: 17,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            _hitArea(
              _categoryRects[i],
              () => _changeGenre(_genres[i]),
              'Жанр ${_genres[i]}',
            ),
          ],

          // When filtering, the still-image shelves remain identical, but
          // nonmatching books become dim and cannot be opened.
          for (var i = 0; i < _bookRects.length; i++) ...[
            if (!visible[i])
              Positioned.fromRect(
                rect: _bookRects[i],
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xD60A0715),
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                ),
              )
            else
              _hitArea(
                _bookRects[i],
                () => _openBook(i),
                '${books[i].title}, ${books[i].author}',
              ),
          ],
        ],
      ),
    );
  }

  // Compact responsive mobile catalogue. All book artwork is the original,
  // approved asset; this changes only how the pieces are laid out on phones.
  Widget _mobileCatalog(String selectedGenre, double width) {
    final indices = <int>[
      for (var i = 0; i < books.length; i++)
        if (_matches(books[i], selectedGenre)) i,
    ];
    final columns = width < 300 ? 3 : width < 380 ? 4 : width < 600 ? 5 : width < 850 ? 6 : 8;
    final rows = (indices.length + columns - 1) ~/ columns;

    void showKeyboard() {
      _searchFocus.requestFocus();
      SystemChannels.textInput.invokeMethod<void>('TextInput.show');
    }

    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: Image.asset(
              'assets/fantasy/approved_catalog.png',
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),
        ),
        const Positioned.fill(
          child: IgnorePointer(
            child: ColoredBox(color: Color(0xE51A1026)),
          ),
        ),
        SafeArea(
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.only(bottom: 22),
            children: [
              SizedBox(
                height: 112,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRect(
                      child: Image.asset(
                        'assets/fantasy/approved_catalog.png',
                        fit: BoxFit.cover,
                        alignment: Alignment.centerRight,
                      ),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [Color(0xF5160D21), Color(0x89160D21)],
                        ),
                      ),
                    ),
                    const Positioned(
                      left: 14,
                      right: 14,
                      bottom: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Бібліотека коледжу',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Color(0xFFFFDB91),
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'serif',
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Чарівний каталог • 16 книг',
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 5),
                child: SizedBox(
                  height: 48,
                  child: TextField(
                    controller: _search,
                    focusNode: _searchFocus,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.search,
                    onTap: showKeyboard,
                    onChanged: (value) => setState(() => _query = value),
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                    cursorColor: _gold,
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'Назва книги або автор',
                      hintStyle: const TextStyle(
                        color: Color(0xFFCEC5D9),
                        fontSize: 14,
                      ),
                      prefixIcon: const Icon(Icons.search, color: _gold, size: 20),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _query.isEmpty ? Icons.keyboard_alt_outlined : Icons.close,
                          size: 19,
                          color: _gold,
                        ),
                        tooltip: _query.isEmpty ? 'Ввести текст' : 'Очистити пошук',
                        onPressed: () {
                          if (_query.isNotEmpty) {
                            _search.clear();
                            setState(() => _query = '');
                          }
                          showKeyboard();
                        },
                      ),
                      filled: true,
                      fillColor: const Color(0xFF21142E),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFFB879E8)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFFE5A4FF), width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 3, 12, 7),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 2,
                  children: [
                    for (final genre in _genres)
                      ChoiceChip(
                        label: Text(genre),
                        selected: genre == selectedGenre,
                        showCheckmark: false,
                        onSelected: (_) => _changeGenre(genre),
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                        backgroundColor: const Color(0xFF1E1429),
                        selectedColor: const Color(0xFFB86DEC),
                        side: BorderSide(
                          color: genre == selectedGenre
                              ? const Color(0xFFF2B9FF)
                              : const Color(0xFF9167A8),
                        ),
                        labelStyle: TextStyle(
                          fontSize: 11,
                          color: genre == selectedGenre
                              ? Colors.black
                              : Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(13, 2, 13, 10),
                child: Row(
                  children: [
                    const Icon(Icons.auto_stories, color: _gold, size: 17),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'КНИЖКОВІ ПОЛИЦІ • ${indices.length}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _gold,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          letterSpacing: .5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (indices.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(28),
                  child: Center(
                    child: Text(
                      'Книг не знайдено',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
              for (var row = 0; row < rows; row++)
                Padding(
                  padding: const EdgeInsets.fromLTRB(9, 0, 9, 14),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (var col = 0; col < columns; col++)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 2),
                                child: row * columns + col < indices.length
                                    ? Builder(
                                        builder: (bookContext) {
                                          final index = indices[row * columns + col];
                                          final id = books[index].id.padLeft(2, '0');
                                          return GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () => _openMobileBook(
                                              index, bookContext,
                                            ),
                                            child: Semantics(
                                              button: true,
                                              label: books[index].title,
                                              child: AspectRatio(
                                                aspectRatio: 103 / 230,
                                                child: Image.asset(
                                                  'assets/fantasy/approved_spine_$id.png',
                                                  fit: BoxFit.contain,
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ),
                        ],
                      ),
                      Container(
                        height: 10,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0xFFDCAB60),
                              Color(0xFF8D4C22),
                              Color(0xFF3B1D12),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black87,
                              blurRadius: 7,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: Text(
                    'Натисніть на корінець, щоб відкрити книгу',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _gold, fontSize: 11),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedGenre = _genres.contains(widget.genre)
        ? widget.genre!
        : 'Усі';
    return Scaffold(
      backgroundColor: const Color(0xFF110B1B),
      body: LayoutBuilder(
        builder: (context, bounds) {
          final heightScale = bounds.maxHeight / _artHeight;
          final widthScale = bounds.maxWidth / _artWidth;
          final scale = math.min(heightScale, widthScale);

          // Desktop: no crops, no extra panels; the complete approved artwork.
          if (bounds.maxWidth >= 950) {
            return Center(
              child: SizedBox(
                width: _artWidth * scale,
                height: _artHeight * scale,
                child: FittedBox(
                  fit: BoxFit.fill,
                  child: _canvas(selectedGenre),
                ),
              ),
            );
          }

          // Mobile/tablet: readable shelves and controls, no horizontal crop.
          return _mobileCatalog(selectedGenre, bounds.maxWidth);
        },
      ),
    );
  }
}

class _BookTurnOverlay extends StatelessWidget {
  const _BookTurnOverlay({
    required this.animation,
    required this.start,
    required this.end,
    required this.book,
  });

  final Animation<double> animation;
  final Rect start;
  final Rect end;
  final Book book;

  @override
  Widget build(BuildContext context) {
    final index = (int.tryParse(book.id) ?? 1).clamp(1, 16);
    final id = index.toString().padLeft(2, '0');
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final progress = Curves.easeInOutCubic.transform(animation.value);
        final rect = Rect.lerp(start, end, progress)!;
        final isCover = progress >= .5;
        final angle = isCover
            ? -math.pi * (1 - progress)
            : math.pi * progress;

        return Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: ColoredBox(
                  color: Color.lerp(
                    Colors.transparent,
                    const Color(0xC910081A),
                    progress,
                  )!,
                ),
              ),
            ),
            Positioned.fromRect(
              rect: rect,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, .001)
                  ..rotateY(angle),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFFEAC787),
                      width: 3,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black87,
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: isCover
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              'assets/fantasy/covers/cover_$id.jpg',
                              fit: BoxFit.cover,
                            ),
                            Container(
                              color: const Color(0x5514081B),
                              alignment: Alignment.center,
                              padding: const EdgeInsets.all(18),
                              child: Text(
                                book.title,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFFFFE6A5),
                                  fontFamily: 'serif',
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black,
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      : Image.asset(
                          'assets/fantasy/approved_spine_$id.png',
                          fit: BoxFit.fill,
                        ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
