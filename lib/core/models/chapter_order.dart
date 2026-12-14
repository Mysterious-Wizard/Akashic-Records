import 'chapter_directory_item.dart';

final _number =
    RegExp(r'\b(?:chapter|ch)[\s.#:/_-]*(\d+(?:\.\d+)?)', caseSensitive: false);

double? _parse(String text) => double.tryParse(_number
        .firstMatch(text.replaceAll(RegExp(r',(?=\d{3}\b)'), ''))
        ?.group(1) ??
    '');

List<ChapterDirectoryItem> orderedChapters(
    Iterable<ChapterDirectoryItem> items) {
  final unique = <String, ChapterDirectoryItem>{};
  for (final item in items) {
    // Multipart RoyalRoad chapters can share a printed chapter number.
    final royalRoad = Uri.tryParse(item.url)?.host == 'www.royalroad.com';
    final number = (royalRoad ? item.chapterNumber : null) ??
        _parse(item.title) ??
        item.chapterNumber ??
        _parse(Uri.tryParse(item.url)?.pathSegments.lastOrNull ?? '');
    unique.putIfAbsent(item.url, () => item.copyWith(chapterNumber: number));
  }
  final result = unique.values.toList();
  // Keep unnumbered interludes at their original positions.
  final numbered =
      result.indexed.where((e) => e.$2.chapterNumber != null).toList()
        ..sort((a, b) {
          final cmp = a.$2.chapterNumber!.compareTo(b.$2.chapterNumber!);
          return cmp == 0 ? a.$1.compareTo(b.$1) : cmp;
        });
  int j = 0;
  for (int i = 0; i < result.length; i++) {
    if (result[i].chapterNumber != null) result[i] = numbered[j++].$2;
  }
  return result;
}

/// Fill incomplete online catalogs using the publisher's explicit navigation.
void addLinkedChapter(List<ChapterDirectoryItem> directory,
    ChapterDirectoryItem current, String? link,
    {required bool offline}) {
  if (offline || link == null || link.isEmpty) return;
  final index = directory.indexWhere((item) => item.url == current.url);
  if (index < 0) return;
  final base = Uri.tryParse(current.url);
  final next = Uri.tryParse(link);
  if (base == null ||
      next == null ||
      base.scheme != 'https' ||
      next.scheme != 'https' ||
      !next.hasAuthority ||
      next.userInfo.isNotEmpty ||
      base.origin != next.origin ||
      next.path == base.path ||
      directory.any((x) => x.url == link)) {
    return;
  }
  if (base.host == 'www.royalroad.com') {
    final chapter = RegExp(r'^/fiction/(\d+)/[^/]+/chapter/(\d+)(?:/|$)');
    final from = chapter.firstMatch(base.path);
    final to = chapter.firstMatch(next.path);
    if (index != directory.length - 1 ||
        from == null ||
        to == null ||
        from[1] != to[1] ||
        from[2] == to[2]) {
      return;
    }
    final ordinal = index + 2;
    directory.add(ChapterDirectoryItem(
        id: to[2]!,
        title: 'Chapter $ordinal',
        url: link,
        chapterNumber: ordinal.toDouble()));
    return;
  }
  final number = _parse(next.pathSegments.lastOrNull ?? '');
  final previous = current.chapterNumber;
  if (number == null || previous == null || number <= previous) return;
  if (index + 1 < directory.length &&
      (directory[index + 1].chapterNumber ?? 0) <= number) {
    return;
  }
  final label = number == number.truncateToDouble()
      ? number.toStringAsFixed(0)
      : number.toString();
  directory.insert(
      index + 1,
      ChapterDirectoryItem(
          id: next.pathSegments.last,
          title: 'Chapter $label',
          url: link,
          chapterNumber: number));
}
