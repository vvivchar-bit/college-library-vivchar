import 'package:flutter_test/flutter_test.dart';
import 'package:college_library_app/models/book.dart';

void main() {
  test('Каталог містить 16 книг', () {
    expect(books.length, 16);
    expect(findBook('1')?.title, 'Володар перснів');
    expect(findBook('999'), isNull);
  });
}
