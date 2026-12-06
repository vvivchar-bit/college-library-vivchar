import 'package:material_ui/material_ui.dart';

class BookReservation {
  const BookReservation({required this.bookId, required this.returnDate});
  final String bookId;
  final DateTime returnDate;
}

class LibraryState extends ChangeNotifier {
  bool _loggedIn = false;
  String _readerName = '';
  String _cardNumber = '';
  final List<BookReservation> _reservations = [];

  bool get loggedIn => _loggedIn;
  String get readerName => _readerName;
  String get cardNumber => _cardNumber;
  List<BookReservation> get reservations => List.unmodifiable(_reservations);

  void login(String name, String cardNumber) {
    _readerName = name.trim();
    _cardNumber = cardNumber.trim();
    _loggedIn = true;
    notifyListeners();
  }

  void logout() {
    _loggedIn = false;
    _readerName = '';
    _cardNumber = '';
    _reservations.clear();
    notifyListeners();
  }

  void updateProfile(String name, String cardNumber) {
    _readerName = name.trim();
    _cardNumber = cardNumber.trim();
    notifyListeners();
  }

  bool reserveBook(String bookId, DateTime returnDate) {
    if (!_loggedIn || _reservations.any((r) => r.bookId == bookId)) {
      return false;
    }
    _reservations.add(BookReservation(bookId: bookId, returnDate: returnDate));
    notifyListeners();
    return true;
  }

  bool isReserved(String bookId) =>
      _reservations.any((reservation) => reservation.bookId == bookId);

  void returnBook(String bookId) {
    _reservations.removeWhere((reservation) => reservation.bookId == bookId);
    notifyListeners();
  }
}
