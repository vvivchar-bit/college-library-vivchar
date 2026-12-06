class Book {
  final String id;
  final String title;
  final String author;
  final String genre;
  final String description;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.genre,
    required this.description,
  });
}

// The catalog matches the 16 numbered spines in the approved illustration.
const books = <Book>[
  Book(
    id: '1',
    title: 'Володар перснів',
    author: 'Дж. Р. Р. Толкін',
    genre: 'Фантастика',
    description: 'Епічна подорож Середзем’ям, дружба і боротьба за майбутнє світу.',
  ),
  Book(
    id: '2',
    title: 'Острів скарбів',
    author: 'Роберт Луїс Стівенсон',
    genre: 'Пригоди',
    description: 'Морська подорож, пірати та пошуки загадкового скарбу.',
  ),
  Book(
    id: '3',
    title: 'Червоне і чорне',
    author: 'Стендаль',
    genre: 'Класика',
    description: 'Роман про амбіції, почуття та суспільство Франції XIX століття.',
  ),
  Book(
    id: '4',
    title: 'Основи програмування на Dart',
    author: 'С. М. Петренко',
    genre: 'Програмування',
    description: 'Навчальний посібник із синтаксису Dart та основ розробки.',
  ),
  Book(
    id: '5',
    title: 'Дюна',
    author: 'Френк Герберт',
    genre: 'Фантастика',
    description: 'Науково-фантастична сага про Арракіс, владу та пророцтва.',
  ),
  Book(
    id: '6',
    title: 'Гордість і упередження',
    author: 'Джейн Остін',
    genre: 'Класика',
    description: 'Історія Елізабет Беннет, її родини та несподіваного кохання.',
  ),
  Book(
    id: '7',
    title: '451° за Фаренгейтом',
    author: 'Рей Бредбері',
    genre: 'Фантастика',
    description: 'Антиутопія про світ, у якому книги опинилися під забороною.',
  ),
  Book(
    id: '8',
    title: 'Чистий код',
    author: 'Роберт Мартін',
    genre: 'Програмування',
    description: 'Практичні принципи зрозумілого та підтримуваного програмного коду.',
  ),
  Book(
    id: '9',
    title: 'Гамлет',
    author: 'Вільям Шекспір',
    genre: 'Класика',
    description: 'Трагедія про данського принца, сумніви та пошук справедливості.',
  ),
  Book(
    id: '10',
    title: 'Майстер і Маргарита',
    author: 'Михайло Булгаков',
    genre: 'Класика',
    description: 'Роман, у якому переплітаються містика, сатира та любов.',
  ),
  Book(
    id: '11',
    title: '1984',
    author: 'Джордж Орвелл',
    genre: 'Фантастика',
    description: 'Антиутопія про контроль, свободу та суспільство майбутнього.',
  ),
  Book(
    id: '12',
    title: 'Алхімік',
    author: 'Пауло Коельйо',
    genre: 'Пригоди',
    description: 'Притча про подорож, мрію та пошуки власного шляху.',
  ),
  Book(
    id: '13',
    title: 'Ігри розуму',
    author: 'Даніел Канеман',
    genre: 'Класика',
    description: 'Книга про мислення, рішення та особливості людського сприйняття.',
  ),
  Book(
    id: '14',
    title: 'Гаррі Поттер',
    author: 'Джоан Роулінг',
    genre: 'Фантастика',
    description: 'Пригоди юного чарівника у школі магії Гоґвортс.',
  ),
  Book(
    id: '15',
    title: 'Відьмак',
    author: 'Анджей Сапковський',
    genre: 'Фантастика',
    description: 'Фентезійні пригоди Ґеральта з Рівії у світі чудовиськ та магії.',
  ),
  Book(
    id: '16',
    title: 'Архітектура комп’ютера',
    author: 'Ендрю Таненбаум',
    genre: 'Програмування',
    description: 'Основи структури комп’ютерних систем та їхньої організації.',
  ),
];

Book? findBook(String id) {
  for (final book in books) {
    if (book.id == id) return book;
  }
  return null;
}
