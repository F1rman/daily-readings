import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:flutter/services.dart' show rootBundle;
import 'package:xml/xml.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

// ----------------------------------------------------------------

class Bible {
  Bible({
    required this.b,
  });

  List<Book> b;
}

class Book {
  Book({
    required this.c,
    required this.n,
  });

  List<Chapter> c;
  String n;
}

class Chapter {
  Chapter({
    required this.v,
    required this.n,
  });

  List<Verse> v;
  String n;
}

class Verse {
  Verse({
    required this.n,
    required this.text,
  });

  String n;
  String text;
}

// ----------------------------------------------------------------
class BibleScreen extends StatefulWidget {
  const BibleScreen({Key? key}) : super(key: key);

  static String route = '/bible';

  @override
  State<BibleScreen> createState() => _BibleScreenState();
}

class _BibleScreenState extends State<BibleScreen> {
  late Book _selectedBook;
  late Chapter _selectedChapter;

  final List<String> _books = [];
  final List<String> _chapters = [];
  String _bibleText = '';
  bool _loading = true;

  late Bible bible;

  // late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    asyncLoadBible();
    // _scrollController = ScrollController();
    // _scrollController.addListener(_scrollListener);
  }

  // void _scrollListener() {
  //   // Отримуємо поточне положення прокрутки
  //   final position = _scrollController.position;
  //   // Отримуємо максимальне положення прокрутки
  //   final maxScrollExtent = position.maxScrollExtent;
  //   // Отримуємо поточне положення користувача
  //   final currentScroll = position.pixels;
  //
  //   // Якщо поточне положення користувача більше ніж 100% максимального положення,
  //   // і ми ще не досягли кінця останнього розділу, переходимо до наступного розділу
  //   if (currentScroll >= maxScrollExtent * 1.0 &&
  //       _selectedChapter != _selectedBook.c[_selectedBook.c.length - 1] &&
  //       _selectedChapter ==
  //           _selectedBook.c[_selectedBook.c.indexOf(_selectedChapter)]) {
  //     setState(() {
  //       final nextChapterIndex = _selectedBook.c.indexOf(_selectedChapter) + 1;
  //       _selectedChapter = _selectedBook.c[nextChapterIndex];
  //     });
  //   }
  // }

  void asyncLoadBible() async {
    await _loadBibleData();
    _selectedBook = bible.b.first;
    _selectedChapter = _selectedBook.c.first;
  }

  Future<void> _loadBibleData() async {
    try {
      final xmlString = await rootBundle.loadString('assets/bible/ESV.xml');
      final document = XmlDocument.parse(xmlString);

      var booksXml =
          document.findAllElements('bible').first.findAllElements('b');

      late List<Book> bookList = <Book>[];
      for (final book in booksXml) {
        var bookName = book.getAttribute('n').toString();
        var chaptersXml = book.findAllElements('c');

        late List<Chapter> chapterList = <Chapter>[];

        for (final chapter in chaptersXml) {
          var chapterNumber = chapter.getAttribute('n').toString();
          var versesXml = chapter.findAllElements('v');

          late List<Verse> verseList = <Verse>[];
          for (final verse in versesXml) {
            var verseNumber = verse.getAttribute('n').toString();
            var verseText = verse.text;

            verseList.add(Verse(n: verseNumber, text: verseText));
          }

          chapterList.add(Chapter(v: verseList, n: chapterNumber));
        }
        bookList.add(Book(c: chapterList, n: bookName));
      }
      bible = Bible(b: bookList);
    } catch (e) {
      // Handle errors
      print('Error loading Bible data: $e');
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.bible),
        centerTitle: false,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(110, 0, 0, 0),
                    child: DropdownButton<Book>(
                      value: _selectedBook,
                      items: bible.b.map<DropdownMenuItem<Book>>((Book b) {
                        return DropdownMenuItem<Book>(
                          value: b,
                          child: Text(b.n),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedBook = value!;
                          _selectedChapter = value.c.first;
                        });
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: DropdownButton<Chapter>(
                      value: _selectedChapter,
                      items: _selectedBook.c
                          .map<DropdownMenuItem<Chapter>>((Chapter value) {
                        return DropdownMenuItem<Chapter>(
                          value: value,
                          child: Text(
                            value.n,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedChapter = value!;
                        });
                      },
                    ),
                  ),
                ]),
                Expanded(
                  child: ListView.builder(
                    // controller: _scrollController,
                    itemCount: _selectedChapter.v.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _selectedChapter.v[index].n.padRight(4),
                              textAlign: TextAlign.right,
                            ),
                            const SizedBox(
                              width: 10,
                            ),
                            Expanded(
                              child: Text(
                                _selectedChapter.v[index].text,
                                overflow: TextOverflow.visible,
                                maxLines: 100,
                                softWrap: true,
                                style: const TextStyle(fontSize: 20),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

      // key: Key(_selectedChapter.n),

    );
  }
}
