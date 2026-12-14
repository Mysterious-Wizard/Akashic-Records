import 'package:flutter_test/flutter_test.dart';
import 'package:web_reader_client/core/models/chapter_directory_item.dart';
import 'package:web_reader_client/core/models/chapter_order.dart';

ChapterDirectoryItem item(int n) => ChapterDirectoryItem(
    id: '$n',
    title: 'Chapter $n',
    url: 'https://book.example/story/chapter-$n');

void main() {
  test('RoyalRoad keeps multipart order and continues within a fiction', () {
    const base = 'https://www.royalroad.com/fiction/123/story/chapter';
    final list = orderedChapters([
      for (int n = 1; n <= 10; n++)
        item(n).copyWith(
            title: 'Chapter 1 Part $n',
            chapterNumber: n.toDouble(),
            url: '$base/$n/part')
    ]);
    expect(list.last.chapterNumber, 10);
    addLinkedChapter(list, list.last, '$base/11/part', offline: false);
    expect(list.last.chapterNumber, 11);
    addLinkedChapter(
        list, list.last, '$base/12/part'.replaceFirst('/123/', '/456/'),
        offline: false);
    expect(list, hasLength(11));
  });
  test('teasers sort behind chapter 1 through 48 and duplicate URLs disappear',
      () {
    final list = orderedChapters([
      item(1334),
      item(1333),
      item(1332),
      for (int i = 1; i <= 48; i++) item(i),
      item(1)
    ]);
    expect(list.length, 51);
    expect(list.first.chapterNumber, 1);
    addLinkedChapter(list, list[47], item(49).url, offline: false);
    expect(list[48].chapterNumber, 49);
  });
  test('no expansion offline, backwards or across hosts', () {
    final list = orderedChapters([item(2)]);
    addLinkedChapter(list, list.first, item(3).url, offline: true);
    addLinkedChapter(list, list.first, item(1).url, offline: false);
    addLinkedChapter(list, list.first, 'https://other.example/chapter-3',
        offline: false);
    expect(list, hasLength(1));
  });
}
