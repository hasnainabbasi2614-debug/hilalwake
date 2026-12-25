import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'bundled_quran.dart';
import 'design.dart';
import 'device.dart';
import 'quran_api.dart';
import 'quran_data.dart';
import 'quran_marks.dart';
import 'store.dart';

/// Quran section: home/index, mushaf page reader, surah reader,
/// bookmarks, translation picker and reading options.
/// Saaf professional design: ivory background, safed cards, deep green
/// primary, brass sirf chhota accent. Quran home ki tartib hamesha:
/// Continue Reading, phir index (juzz/surah/goto/bookmarks ek grouped
/// card mein), phir translation — har section ka apna header.
typedef Translate = String Function(String key);

Future<void> _openMushaf(
  BuildContext context,
  AppStore store,
  Translate t,
  Future<void> Function() onChanged,
  int page,
) {
  return Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => MushafReaderPage(
        store: store,
        t: t,
        onChanged: onChanged,
        initialPage: clampMushafPage(page),
      ),
    ),
  );
}

void _openSurah(
  BuildContext context,
  AppStore store,
  Translate t,
  Future<void> Function() onChanged,
  SurahMeta meta,
) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) =>
          SurahReaderPage(store: store, t: t, meta: meta, onChanged: onChanged),
    ),
  );
}

// Dark reading mode ke rang (kala background, halka text) — baqi app
// ke light palette se alag, sirf reader ke andar istemal hote hain.
const _darkText = Color(0xFFF2EFE6);
const _darkMuted = Color(0xFFB8C0B9);
const _darkAccent = Color(0xFFD8B36A);
const _darkSurface = Color(0xFF141414);
const _darkBorder = Color(0xFF2E2E2E);

/// Primary green button, safed text, koi chamak/shadow nahi.
ButtonStyle _primaryButtonStyle({EdgeInsetsGeometry? padding}) {
  return FilledButton.styleFrom(
    backgroundColor: HW.primary,
    foregroundColor: HW.onPrimary,
    elevation: 0,
    padding: padding,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );
}

/// Search field: safed fill, halki border, focus par primary green.
InputDecoration _searchDecoration(String hint, {bool icon = true}) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: HW.muted),
    prefixIcon: icon ? Icon(Icons.search, color: HW.muted) : null,
    filled: true,
    fillColor: HW.surface,
    enabledBorder: border(HW.border),
    focusedBorder: border(HW.primary),
  );
}

/// Number ke liye saada soft-sage circle (surah/juzz/ayah number).
Widget _numberBadge(String label, {double size = 42, bool dark = false}) {
  return Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    padding: EdgeInsets.all(size * 0.16),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: dark ? const Color(0xFF1E2A24) : HW.surfaceSoft,
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label,
        style: TextStyle(
          color: dark ? _darkAccent : HW.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

/// Section header: chhota brass nishan + saaf label, har section se pehle.
Widget _sectionHeader(String label) {
  return Row(
    children: [
      Container(
        width: 3,
        height: 16,
        decoration: BoxDecoration(
          color: HW.accent,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: HW.ink,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

Widget _errorRetry(Translate t, VoidCallback onRetry, {bool dark = false}) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.cloud_off_outlined,
            color: dark ? _darkMuted : HW.muted,
            size: 44,
          ),
          const SizedBox(height: 12),
          Text(
            t('loadError'),
            textAlign: TextAlign.center,
            style: TextStyle(color: dark ? _darkText : HW.ink, height: 1.45),
          ),
          const SizedBox(height: 14),
          FilledButton(
            style: _primaryButtonStyle(),
            onPressed: onRetry,
            child: Text(t('retry')),
          ),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------- Quran home

class QuranHomePage extends StatefulWidget {
  const QuranHomePage({
    super.key,
    required this.store,
    required this.t,
    required this.onChanged,
  });
  final AppStore store;
  final Translate t;
  final Future<void> Function() onChanged;

  @override
  State<QuranHomePage> createState() => _QuranHomePageState();
}

class _QuranHomePageState extends State<QuranHomePage> {
  AppStore get store => widget.store;
  Translate get t => widget.t;

  Future<void> _refresh() async {
    await widget.onChanged();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final lastSurah = surahInfo(store.lastReadSurah);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          ScreenTitle(
            title: t('quran'),
            icon: Icons.menu_book_outlined,
            subtitle: '604 ${t('page')} • 30 ${t('juzz')} • 114',
          ),
          const SizedBox(height: 24),
          // 1) Continue reading.
          _sectionHeader(
            store.hasLastRead ? t('continueReading') : t('startReading'),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: HW.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: HW.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const IconBadge(Icons.menu_book_outlined, size: 52),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${lastSurah.arabicName} • ${lastSurah.englishName}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: HW.ink,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${t('page')} ${store.lastReadPage} • '
                            '${t('juzz')} ${juzzForPage(store.lastReadPage)}',
                            style: TextStyle(color: HW.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: store.lastReadPage / 604,
                    minHeight: 6,
                    backgroundColor: HW.surfaceSoft,
                    color: HW.primary,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: _primaryButtonStyle(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.play_arrow, size: 21),
                  label: Text(t('resume')),
                  onPressed: () async {
                    await _openMushaf(
                      context,
                      store,
                      t,
                      widget.onChanged,
                      store.lastReadPage,
                    );
                    // Refresh continue-reading card on return.
                    if (mounted) setState(() {});
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Bookmark ki hidayat wazeh likhi hui (long-press).
          Container(
            padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
            decoration: BoxDecoration(
              color: HW.surfaceSoft,
              borderRadius: BorderRadius.circular(HW.radiusSmall),
              border: Border.all(color: HW.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.bookmark_add_outlined, color: HW.primary, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    t('bookmarkHint'),
                    style: TextStyle(
                      color: HW.ink,
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // 2) Indexes — chaaron ek hi grouped card mein, bikhre tiles nahi.
          _sectionHeader('${t('juzzIndex')} • ${t('surahIndex')}'),
          const SizedBox(height: 10),
          GlassCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _indexRow(
                  icon: Icons.format_list_numbered_rtl,
                  label: t('juzzIndex'),
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => JuzzIndexPage(
                          store: store,
                          t: t,
                          onChanged: widget.onChanged,
                        ),
                      ),
                    );
                    if (mounted) setState(() {});
                  },
                ),
                _rowDivider(),
                _indexRow(
                  icon: Icons.list_alt_outlined,
                  label: t('surahIndex'),
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SurahIndexPage(
                          store: store,
                          t: t,
                          onChanged: widget.onChanged,
                        ),
                      ),
                    );
                    if (mounted) setState(() {});
                  },
                ),
                _rowDivider(),
                _indexRow(
                  icon: Icons.find_in_page_outlined,
                  label: t('gotoPage'),
                  onTap: () => _gotoPageDialog(context),
                ),
                _rowDivider(),
                _indexRow(
                  icon: Icons.bookmarks_outlined,
                  label: t('bookmarks'),
                  badge: store.bookmarks.isEmpty
                      ? null
                      : '${store.bookmarks.length}',
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => BookmarksPage(
                          store: store,
                          t: t,
                          onChanged: widget.onChanged,
                        ),
                      ),
                    );
                    if (mounted) setState(() {});
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // 3) Translation settings.
          _sectionHeader(t('sectionLanguage')),
          const SizedBox(height: 10),
          GlassCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  secondary: Icon(Icons.translate, color: HW.primary),
                  title: Text(
                    t('translation'),
                    style: TextStyle(
                      color: HW.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    store.translationOn
                        ? store.translationEditionName
                        : t('translationOff'),
                    style: TextStyle(color: HW.muted),
                  ),
                  value: store.translationOn,
                  activeThumbColor: HW.primary,
                  activeTrackColor: HW.surfaceSoft,
                  onChanged: (v) async {
                    store.translationOn = v;
                    await _refresh();
                  },
                ),
                _rowDivider(),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  leading: Icon(Icons.language_outlined, color: HW.primary),
                  title: Text(
                    t('chooseTranslation'),
                    style: TextStyle(
                      color: HW.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    store.translationEditionName,
                    style: TextStyle(color: HW.muted),
                  ),
                  trailing: Icon(Icons.chevron_right, color: HW.muted),
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TranslationPickerPage(
                          store: store,
                          t: t,
                          onChanged: widget.onChanged,
                        ),
                      ),
                    );
                    if (mounted) setState(() {});
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rowDivider() {
    return Divider(color: HW.border, height: 1, indent: 72, endIndent: 16);
  }

  Widget _indexRow({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    String? badge,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: IconBadge(icon, size: 42),
      title: Text(
        label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: HW.ink,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badge != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: HW.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  color: HW.onPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Icon(Icons.chevron_right, color: HW.muted),
        ],
      ),
      onTap: onTap,
    );
  }

  Future<void> _gotoPageDialog(BuildContext context) async {
    final controller = TextEditingController();
    final page = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: HW.surface,
        title: Text(t('gotoPage'), style: TextStyle(color: HW.ink)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          style: TextStyle(color: HW.ink, fontSize: 20),
          decoration: _searchDecoration(t('gotoPageHint'), icon: false),
          onSubmitted: (v) =>
              Navigator.of(dialogContext).pop(int.tryParse(v.trim())),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: HW.primary),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(t('close')),
          ),
          FilledButton(
            style: _primaryButtonStyle(),
            onPressed: () =>
                Navigator.of(dialogContext)
                    .pop(int.tryParse(controller.text.trim())),
            child: Text(t('openPage')),
          ),
        ],
      ),
    );
    if (page == null || !context.mounted) return;
    if (!isValidMushafPage(page)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t('invalidPage'))));
      return;
    }
    _openMushaf(context, store, t, widget.onChanged, page);
  }
}

// ---------------------------------------------------------- Juzz index

class JuzzIndexPage extends StatelessWidget {
  const JuzzIndexPage({
    super.key,
    required this.store,
    required this.t,
    required this.onChanged,
  });
  final AppStore store;
  final Translate t;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HW.background,
      appBar: AppBar(
        backgroundColor: HW.background,
        foregroundColor: HW.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(t('juzzIndex')),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 10),
        itemCount: ajza.length,
        itemBuilder: (context, i) {
          final j = ajza[i];
          final s = surahInfo(j.startSurah);
          return GlassCard(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            padding: EdgeInsets.zero,
            radius: HW.radiusSmall,
            child: ListTile(
              leading: _numberBadge('${j.number}'),
              title: Text(
                '${t('juzz')} ${j.number}',
                style: TextStyle(color: HW.ink, fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                '${s.englishName} • ${t('ayah')} ${j.startAyah}',
                style: TextStyle(color: HW.muted),
              ),
              trailing: Text(
                '${t('page')} ${j.startPage}',
                style: TextStyle(color: HW.muted),
              ),
              onTap: () =>
                  _openMushaf(context, store, t, onChanged, j.startPage),
            ),
          );
        },
      ),
    );
  }
}

// --------------------------------------------------------- Surah index

class SurahIndexPage extends StatefulWidget {
  const SurahIndexPage({
    super.key,
    required this.store,
    required this.t,
    required this.onChanged,
  });
  final AppStore store;
  final Translate t;
  final Future<void> Function() onChanged;

  @override
  State<SurahIndexPage> createState() => _SurahIndexPageState();
}

class _SurahIndexPageState extends State<SurahIndexPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    // English, Arabic aur Urdu naam se talash (maslan "Kahf",
    // "الکہف", "yaseen" ya surah number).
    final list = QuranApi(widget.store)
        .surahList()
        .where((s) => surahMatchesSearch(surahInfo(s.number), _query))
        .toList();
    return Scaffold(
      backgroundColor: HW.background,
      appBar: AppBar(
        backgroundColor: HW.background,
        foregroundColor: HW.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(t('surahIndex')),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              style: TextStyle(color: HW.ink),
              decoration: _searchDecoration(t('searchSurah')),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 12),
              itemCount: list.length,
              itemBuilder: (context, i) {
                final s = list[i];
                return GlassCard(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 5,
                  ),
                  padding: EdgeInsets.zero,
                  radius: HW.radiusSmall,
                  child: ListTile(
                    leading: _numberBadge('${s.number}'),
                    title: Text(
                      s.englishName,
                      style: TextStyle(
                        color: HW.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${surahInfo(s.number).urduName} • ${s.ayahCount} ${t('ayahs')} • '
                      '${s.revelation} • ${t('page')} ${s.startPage}',
                      style: TextStyle(color: HW.muted),
                    ),
                    trailing: Text(
                      s.arabicName,
                      style: TextStyle(
                        color: HW.primary,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: () => _openSurah(
                      context,
                      widget.store,
                      t,
                      widget.onChanged,
                      s,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ Bookmarks

class BookmarksPage extends StatefulWidget {
  const BookmarksPage({
    super.key,
    required this.store,
    required this.t,
    required this.onChanged,
  });
  final AppStore store;
  final Translate t;
  final Future<void> Function() onChanged;

  @override
  State<BookmarksPage> createState() => _BookmarksPageState();
}

class _BookmarksPageState extends State<BookmarksPage> {
  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final store = widget.store;
    return Scaffold(
      backgroundColor: HW.background,
      appBar: AppBar(
        backgroundColor: HW.background,
        foregroundColor: HW.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(t('bookmarks')),
      ),
      body: store.bookmarks.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bookmark_border, color: HW.muted, size: 52),
                    const SizedBox(height: 14),
                    Text(
                      t('noBookmarks'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: HW.muted, height: 1.5),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 10),
              itemCount: store.bookmarks.length,
              itemBuilder: (context, i) {
                final b = store.bookmarks[i];
                final s = surahInfo(b.surah);
                return GlassCard(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 5,
                  ),
                  padding: EdgeInsets.zero,
                  radius: HW.radiusSmall,
                  child: ListTile(
                    leading: Icon(Icons.bookmark, color: HW.primary),
                    title: Text(
                      '${s.englishName} • ${t('ayah')} ${b.ayah}',
                      style: TextStyle(
                        color: HW.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${s.arabicName} • ${t('page')} ${b.page} • '
                      '${t('juzz')} ${juzzForPage(b.page)}',
                      style: TextStyle(color: HW.muted),
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.delete_outline, color: HW.muted),
                      tooltip: t('delete'),
                      onPressed: () async {
                        await store.removeBookmark(b);
                        await widget.onChanged();
                        if (mounted) setState(() {});
                      },
                    ),
                    onTap: () => _openMushaf(
                      context,
                      store,
                      t,
                      widget.onChanged,
                      b.page,
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// --------------------------------------------------- Translation picker

class TranslationPickerPage extends StatefulWidget {
  const TranslationPickerPage({
    super.key,
    required this.store,
    required this.t,
    required this.onChanged,
  });
  final AppStore store;
  final Translate t;
  final Future<void> Function() onChanged;

  @override
  State<TranslationPickerPage> createState() => _TranslationPickerPageState();
}

class _TranslationPickerPageState extends State<TranslationPickerPage> {
  late Future<List<TranslationEdition>> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = QuranApi(widget.store).translationEditions();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final store = widget.store;
    return Scaffold(
      backgroundColor: HW.background,
      appBar: AppBar(
        backgroundColor: HW.background,
        foregroundColor: HW.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(t('chooseTranslation')),
      ),
      body: Column(
        children: [
          // Upar: on/off switch, phir search, phir list — ek hi tartib.
          GlassCard(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              secondary: Icon(Icons.translate, color: HW.primary),
              title: Text(
                t('translation'),
                style: TextStyle(color: HW.ink, fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                store.translationOn
                    ? store.translationEditionName
                    : t('translationOff'),
                style: TextStyle(color: HW.muted),
              ),
              value: store.translationOn,
              activeThumbColor: HW.primary,
              activeTrackColor: HW.surfaceSoft,
              onChanged: (v) async {
                store.translationOn = v;
                await widget.onChanged();
                if (mounted) setState(() {});
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              style: TextStyle(color: HW.ink),
              decoration: _searchDecoration(t('searchTranslation')),
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<TranslationEdition>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const LoadingState();
                }
                final editions = (snap.data ?? fallbackTranslationEditions)
                    .where(
                      (e) =>
                          _query.isEmpty ||
                          e.languageName.toLowerCase().contains(_query) ||
                          e.englishName.toLowerCase().contains(_query) ||
                          e.name.contains(_query),
                    )
                    .toList();
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 14),
                  itemCount: editions.length,
                  itemBuilder: (context, i) {
                    final e = editions[i];
                    final selected = store.translationEdition == e.identifier;
                    final showLanguageHeader =
                        i == 0 ||
                        editions[i - 1].languageName != e.languageName;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (showLanguageHeader)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
                            child: Text(
                              e.languageName.toUpperCase(),
                              style: TextStyle(
                                color: HW.muted,
                                fontSize: 12,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        GlassCard(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          padding: EdgeInsets.zero,
                          radius: HW.radiusSmall,
                          child: ListTile(
                            tileColor: selected ? HW.surfaceSoft : null,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                HW.radiusSmall,
                              ),
                            ),
                            leading: Icon(
                              selected
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: selected ? HW.primary : HW.muted,
                            ),
                            title: Text(
                              e.englishName,
                              style: TextStyle(
                                color: HW.ink,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              e.name,
                              style: TextStyle(color: HW.muted),
                            ),
                            onTap: () async {
                              store
                                ..translationEdition = e.identifier
                                ..translationEditionName = e.displayName
                                ..translationOn = true;
                              await widget.onChanged();
                              if (mounted) setState(() {});
                            },
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------- Reading options

/// Apply brightness + orientation from the reading options.
Future<void> _applyReadingEnvironment(
  AppStore store,
  DeviceService device,
) async {
  await device.setBrightness(
    store.quranBrightnessOn ? store.quranBrightness : null,
  );
  await SystemChrome.setPreferredOrientations(
    store.quranLockOrientation
        ? const [DeviceOrientation.portraitUp]
        : DeviceOrientation.values,
  );
}

/// Restore system brightness/orientation when leaving the reader.
Future<void> _restoreReadingEnvironment(DeviceService device) async {
  await device.setBrightness(null);
  await SystemChrome.setPreferredOrientations(DeviceOrientation.values);
}

Future<void> showReadingOptions(
  BuildContext context, {
  required AppStore store,
  required Translate t,
  required Future<void> Function() onChanged,
  required VoidCallback onApply,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: HW.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _ReadingOptionsSheet(
      store: store,
      t: t,
      onChanged: onChanged,
      onApply: onApply,
    ),
  );
}

class _ReadingOptionsSheet extends StatefulWidget {
  const _ReadingOptionsSheet({
    required this.store,
    required this.t,
    required this.onChanged,
    required this.onApply,
  });
  final AppStore store;
  final Translate t;
  final Future<void> Function() onChanged;
  final VoidCallback onApply;

  @override
  State<_ReadingOptionsSheet> createState() => _ReadingOptionsSheetState();
}

class _ReadingOptionsSheetState extends State<_ReadingOptionsSheet> {
  AppStore get store => widget.store;
  Translate get t => widget.t;

  Future<void> _save() async {
    await widget.onChanged();
    widget.onApply();
    if (mounted) setState(() {});
  }

  Widget _switch({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      secondary: Icon(icon, color: HW.primary),
      title: Text(
        title,
        style: TextStyle(color: HW.ink, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(subtitle, style: TextStyle(color: HW.muted)),
      value: value,
      activeThumbColor: HW.primary,
      activeTrackColor: HW.surfaceSoft,
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(8, 18, 8, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                t('readingOptions'),
                style: TextStyle(
                  color: HW.ink,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            _switch(
              icon: Icons.dark_mode_outlined,
              title: t('darkMode'),
              subtitle: t('darkModeSub'),
              value: store.quranDarkMode,
              onChanged: (v) async {
                store.quranDarkMode = v;
                await _save();
              },
            ),
            _switch(
              icon: Icons.brightness_6_outlined,
              title: t('screenBrightness'),
              subtitle: t('screenBrightnessSub'),
              value: store.quranBrightnessOn,
              onChanged: (v) async {
                store.quranBrightnessOn = v;
                await _save();
              },
            ),
            if (store.quranBrightnessOn)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Icon(Icons.brightness_low, color: HW.muted, size: 20),
                    Expanded(
                      child: Slider(
                        value: store.quranBrightness,
                        min: 0.05,
                        max: 1,
                        activeColor: HW.primary,
                        inactiveColor: HW.border,
                        onChanged: (v) {
                          store.quranBrightness = v;
                          widget.onApply();
                          setState(() {});
                        },
                        onChangeEnd: (_) => _save(),
                      ),
                    ),
                    Icon(Icons.brightness_high, color: HW.muted, size: 20),
                  ],
                ),
              ),
            _switch(
              icon: Icons.screen_lock_portrait_outlined,
              title: t('lockOrientation'),
              subtitle: t('lockOrientationSub'),
              value: store.quranLockOrientation,
              onChanged: (v) async {
                store.quranLockOrientation = v;
                await _save();
              },
            ),
            _switch(
              icon: Icons.vibration,
              title: t('vibrationSwipe'),
              subtitle: t('vibrationSwipeSub'),
              value: store.quranVibration,
              onChanged: (v) async {
                store.quranVibration = v;
                await _save();
              },
            ),
            _switch(
              icon: Icons.swap_vert,
              title: t('verticalScroll'),
              subtitle: t('verticalScrollSub'),
              value: store.quranVerticalScroll,
              onChanged: (v) async {
                store.quranVerticalScroll = v;
                await _save();
              },
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              leading: Icon(Icons.format_size, color: HW.primary),
              title: Text(
                t('fontSize'),
                style: TextStyle(color: HW.ink, fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                t('fontSizeSub'),
                style: TextStyle(color: HW.muted),
              ),
              trailing: Text(
                '${(store.quranFontScale * 100).round()}%',
                style: TextStyle(color: HW.ink, fontWeight: FontWeight.w700),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Text(
                    'A',
                    style: TextStyle(color: HW.muted, fontSize: 14),
                  ),
                  Expanded(
                    child: Slider(
                      value: store.quranFontScale,
                      min: 0.85,
                      max: 1.5,
                      divisions: 13,
                      activeColor: HW.primary,
                      inactiveColor: HW.border,
                      onChanged: (v) {
                        store.quranFontScale = v;
                        setState(() {});
                      },
                      onChangeEnd: (_) => _save(),
                    ),
                  ),
                  Text(
                    'A',
                    style: TextStyle(
                      color: HW.muted,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            _switch(
              icon: Icons.play_circle_outline,
              title: t('autoScroll'),
              subtitle: t('autoScrollSub'),
              value: store.quranAutoScroll,
              onChanged: (v) async {
                store.quranAutoScroll = v;
                await _save();
              },
            ),
            if (store.quranAutoScroll)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Text(
                      t('autoScrollSpeed'),
                      style: TextStyle(color: HW.muted),
                    ),
                    Expanded(
                      child: Slider(
                        value: store.quranAutoScrollSpeed,
                        min: 1,
                        max: 5,
                        divisions: 4,
                        activeColor: HW.primary,
                        inactiveColor: HW.border,
                        onChanged: (v) {
                          store.quranAutoScrollSpeed = v;
                          setState(() {});
                        },
                        onChangeEnd: (_) => _save(),
                      ),
                    ),
                    Text(
                      '${store.quranAutoScrollSpeed.round()}',
                      style: TextStyle(color: HW.ink),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------- Mushaf reader

class MushafReaderPage extends StatefulWidget {
  const MushafReaderPage({
    super.key,
    required this.store,
    required this.t,
    required this.onChanged,
    required this.initialPage,
  });
  final AppStore store;
  final Translate t;
  final Future<void> Function() onChanged;
  final int initialPage;

  @override
  State<MushafReaderPage> createState() => _MushafReaderPageState();
}

class _MushafReaderPageState extends State<MushafReaderPage> {
  final _device = DeviceService();
  late int _page;
  late final PageController _pageController;
  final ScrollController _scrollController = ScrollController();
  final _pageFutures = <int, Future<MushafPage>>{};
  final _translationFutures = <String, Future<Map<String, String>>>{};
  bool _showTranslation = false;
  QuranMarks _marks = QuranMarks.empty;
  Timer? _autoTimer;
  Timer? _resumeTimer;
  bool _autoPaused = false;
  bool _verticalJumped = false;

  /// Maujooda page zoom mein hai: page swipe band, ghaseetna
  /// (pan) sirf zoom ke andar hoga.
  bool _pageZoomed = false;

  AppStore get store => widget.store;
  Translate get t => widget.t;
  QuranApi get _api => QuranApi(store);

  @override
  void initState() {
    super.initState();
    _page = clampMushafPage(widget.initialPage);
    _pageController = PageController(initialPage: _page - 1);
    _scrollController.addListener(_onVerticalScroll);
    _applyEnvironment();
    BundledQuran.marks()
        .then((m) {
          if (mounted) setState(() => _marks = m);
        })
        .catchError((_) {});
    store.rememberLastRead(_page, surahForPage(_page).number);
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _resumeTimer?.cancel();
    _pageController.dispose();
    _scrollController.dispose();
    _restoreReadingEnvironment(_device);
    super.dispose();
  }

  Future<void> _applyEnvironment() async {
    await _applyReadingEnvironment(store, _device);
    _restartAutoScroll();
    if (mounted) setState(() {});
  }

  void _restartAutoScroll() {
    _autoTimer?.cancel();
    if (!store.quranAutoScroll) return;
    if (store.quranVerticalScroll) {
      _autoTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
        if (_autoPaused || !_scrollController.hasClients) return;
        final pos = _scrollController.position;
        final next = pos.pixels + store.quranAutoScrollSpeed * 0.9;
        if (next >= pos.maxScrollExtent) {
          _autoTimer?.cancel();
          return;
        }
        _scrollController.jumpTo(next);
      });
    } else {
      final interval = Duration(
        milliseconds: (14000 / store.quranAutoScrollSpeed).round(),
      );
      _autoTimer = Timer.periodic(interval, (_) {
        if (_autoPaused || _page >= totalMushafPages) return;
        _pageController.nextPage(
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  void _pauseAutoScroll() {
    _autoPaused = true;
    _resumeTimer?.cancel();
  }

  void _scheduleAutoResume() {
    _resumeTimer?.cancel();
    _resumeTimer = Timer(const Duration(seconds: 4), () {
      _autoPaused = false;
    });
  }

  void _onPageChanged(int page) {
    if (page == _page) return;
    setState(() {
      _page = page;
      _pageZoomed = false; // naya page hamesha normal size par
    });
    if (store.quranVibration) HapticFeedback.lightImpact();
    store.rememberLastRead(page, surahForPage(page).number);
  }

  void _onVerticalScroll() {
    if (!_scrollController.hasClients) return;
    final extent = _scrollController.position.viewportDimension;
    if (extent <= 0) return;
    final page = clampMushafPage(
      (_scrollController.offset / extent).round() + 1,
    );
    _onPageChanged(page);
  }

  Future<MushafPage> _pageFuture(int page) =>
      _pageFutures.putIfAbsent(page, () => _api.mushafPage(page));

  Future<Map<String, String>> _translationFuture(int page) {
    final key = '$page:${store.translationEdition}';
    return _translationFutures.putIfAbsent(
      key,
      () => _api.pageTranslation(page, store.translationEdition),
    );
  }

  Future<void> _toggleBookmark(int surah, int ayah, int page) async {
    final added = await store.toggleBookmark(surah, ayah, page);
    await widget.onChanged();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${surahInfo(surah).englishName} ${t('ayah')} $ayah — '
          '${added ? t('bookmarkAdded') : t('bookmarkRemoved')}',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = store.quranDarkMode || HW.dark;
    return Scaffold(
      backgroundColor: dark ? Colors.black : HW.background,
      appBar: AppBar(
        backgroundColor: dark ? Colors.black : HW.background,
        foregroundColor: dark ? _darkText : HW.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('${t('page')} $_page • ${t('juzz')} ${juzzForPage(_page)}'),
        actions: [
          if (store.translationOn)
            IconButton(
              icon: Icon(
                Icons.translate,
                color: _showTranslation
                    ? (dark ? _darkAccent : HW.primary)
                    : (dark ? _darkMuted : HW.muted),
              ),
              tooltip: _showTranslation
                  ? t('hideTranslation')
                  : t('showTranslation'),
              onPressed: () =>
                  setState(() => _showTranslation = !_showTranslation),
            ),
          IconButton(
            icon: Icon(
              Icons.settings_outlined,
              color: dark ? _darkMuted : HW.muted,
            ),
            tooltip: t('readingOptions'),
            onPressed: () => showReadingOptions(
              context,
              store: store,
              t: t,
              onChanged: widget.onChanged,
              onApply: _applyEnvironment,
            ),
          ),
        ],
      ),
      body: _readerBody(),
    );
  }

  Widget _readerBody() {
    return Column(
      children: [
        Expanded(
          child: Listener(
            onPointerDown: (_) => _pauseAutoScroll(),
            onPointerUp: (_) => _scheduleAutoResume(),
            onPointerCancel: (_) => _scheduleAutoResume(),
            child: store.quranVerticalScroll
                ? _verticalReader()
                : _horizontalReader(),
          ),
        ),
        if (_showTranslation && store.translationOn) _translationPanel(),
      ],
    );
  }

  Widget _horizontalReader() {
    // reverse: true = mushaf direction — agla page bayein taraf,
    // swipe right karne se agla page aata hai.
    return PageView.builder(
      controller: _pageController,
      reverse: true,
      physics: _pageZoomed
          ? const NeverScrollableScrollPhysics()
          : const PageScrollPhysics(),
      itemCount: totalMushafPages,
      onPageChanged: (i) => _onPageChanged(i + 1),
      itemBuilder: (context, i) => _pageCard(i + 1),
    );
  }

  Widget _verticalReader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final extent = constraints.maxHeight;
        if (!_verticalJumped && extent > 0) {
          _verticalJumped = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_scrollController.hasClients) {
              _scrollController.jumpTo((_page - 1) * extent);
            }
          });
        }
        return ListView.builder(
          controller: _scrollController,
          physics: _pageZoomed
              ? const NeverScrollableScrollPhysics()
              : const AlwaysScrollableScrollPhysics(),
          itemExtent: extent,
          itemCount: totalMushafPages,
          itemBuilder: (context, i) => _pageCard(i + 1),
        );
      },
    );
  }

  Widget _pageCard(int page) {
    return FutureBuilder<MushafPage>(
      future: _pageFuture(page),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const LoadingState();
        }
        if (snap.hasError || snap.data == null) {
          return _errorRetry(t, () {
            setState(() => _pageFutures.remove(page));
          }, dark: store.quranDarkMode || HW.dark);
        }
        return _ZoomableMushafPage(
          key: ValueKey('zoom-$page'),
          isCurrent: page == _page,
          dark: store.quranDarkMode || HW.dark,
          onZoomChanged: (zoomed) {
            if (page == _page && zoomed != _pageZoomed && mounted) {
              setState(() => _pageZoomed = zoomed);
            }
          },
          child: _MushafPageView(
            data: snap.data!,
            marks: _marks,
            dark: store.quranDarkMode || HW.dark,
            t: t,
            isBookmarked: store.isBookmarked,
            onLongPressVerse: (surah, ayah) =>
                _toggleBookmark(surah, ayah, page),
          ),
        );
      },
    );
  }

  Widget _translationPanel() {
    final dark = store.quranDarkMode || HW.dark;
    final rtl = isRtlTranslationLanguage(
      store.translationEdition.split('.').first,
    );
    return Container(
      height: 230,
      decoration: BoxDecoration(
        color: dark ? _darkSurface : HW.surface,
        border: Border(top: BorderSide(color: dark ? _darkBorder : HW.border)),
      ),
      child: FutureBuilder<MushafPage>(
        future: _pageFuture(_page),
        builder: (context, pageSnap) {
          if (!pageSnap.hasData) {
            return const LoadingState();
          }
          final verses = pageSnap.data!.verses;
          return FutureBuilder<Map<String, String>>(
            future: _translationFuture(_page),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const LoadingState();
              }
              if (snap.hasError || snap.data == null) {
                return _errorRetry(t, () {
                  setState(
                    () => _translationFutures.remove(
                      '$_page:${store.translationEdition}',
                    ),
                  );
                }, dark: dark);
              }
              final translations = snap.data!;
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                itemCount: verses.length,
                itemBuilder: (context, i) {
                  final v = verses[i];
                  final text = translations[v.key] ?? '';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: rtl
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${surahInfo(v.surah).englishName} • '
                          '${t('ayah')} ${v.ayah}',
                          style: TextStyle(
                            color: dark ? _darkAccent : HW.accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          text,
                          textAlign: rtl ? TextAlign.right : TextAlign.left,
                          textDirection: rtl
                              ? ui.TextDirection.rtl
                              : ui.TextDirection.ltr,
                          style: TextStyle(
                            color: dark ? _darkText : HW.ink,
                            fontSize: rtl ? 18 : 15,
                            height: 1.65,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

/// Mushaf page par pinch-to-zoom + double-tap zoom + pan.
///
/// Do ungliyon se page bara/chhota hota hai, double-tap se zoom
/// in/out, zoom ki haalat mein ungli se page ghaseet sakte hain,
/// aur zoom mein reset button aa jata hai. Page badalte hi zoom
/// khud normal ho jata hai ([isCurrent] false honay par).
class _ZoomableMushafPage extends StatefulWidget {
  const _ZoomableMushafPage({
    super.key,
    required this.child,
    required this.isCurrent,
    required this.dark,
    required this.onZoomChanged,
  });
  final Widget child;
  final bool isCurrent;
  final bool dark;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<_ZoomableMushafPage> createState() => _ZoomableMushafPageState();
}

class _ZoomableMushafPageState extends State<_ZoomableMushafPage> {
  final _controller = TransformationController();
  Offset _doubleTapPos = Offset.zero;
  bool _zoomed = false;

  double get _scale => _controller.value.getMaxScaleOnAxis();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTransform);
  }

  @override
  void didUpdateWidget(_ZoomableMushafPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isCurrent && _zoomed) _reset();
  }

  @override
  void dispose() {
    _controller.removeListener(_onTransform);
    _controller.dispose();
    super.dispose();
  }

  void _onTransform() {
    final zoomed = _scale > 1.02;
    if (zoomed != _zoomed) {
      setState(() => _zoomed = zoomed);
      widget.onZoomChanged(zoomed);
    }
  }

  void _reset() {
    _controller.value = Matrix4.identity();
  }

  void _doubleTap() {
    if (_scale > 1.02) {
      _reset();
      return;
    }
    // Double-tap wali jagah ko center mein rakh kar 2.5x zoom.
    const target = 2.5;
    final x = -_doubleTapPos.dx * (target - 1);
    final y = -_doubleTapPos.dy * (target - 1);
    _controller.value = Matrix4.identity()
      ..translateByDouble(x, y, 0, 1)
      ..scaleByDouble(target, target, target, 1);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(
          onDoubleTapDown: (d) => _doubleTapPos = d.localPosition,
          onDoubleTap: _doubleTap,
          child: InteractiveViewer(
            transformationController: _controller,
            minScale: 1,
            maxScale: 4,
            // Normal size par pan band: page swipe chale. Zoom
            // hotay hi pan khul jata hai (parent swipe band kar
            // deta hai onZoomChanged se).
            panEnabled: _zoomed,
            child: widget.child,
          ),
        ),
        if (_zoomed)
          Positioned(
            right: 18,
            bottom: 18,
            child: Material(
              color: widget.dark ? _darkSurface : HW.surface,
              shape: const CircleBorder(),
              elevation: 3,
              child: IconButton(
                icon: Icon(
                  Icons.zoom_out_map,
                  color: widget.dark ? _darkAccent : HW.primary,
                ),
                tooltip: 'Zoom reset',
                onPressed: _reset,
              ),
            ),
          ),
      ],
    );
  }
}

/// One printed mushaf page: header, real line breaks, page number.
class _MushafPageView extends StatelessWidget {
  const _MushafPageView({
    required this.data,
    required this.marks,
    required this.dark,
    required this.t,
    required this.isBookmarked,
    required this.onLongPressVerse,
  });
  final MushafPage data;
  final QuranMarks marks;
  final bool dark;
  final Translate t;
  final bool Function(int surah, int ayah) isBookmarked;
  final void Function(int surah, int ayah) onLongPressVerse;

  @override
  Widget build(BuildContext context) {
    final ink = dark ? _darkText : HW.ink;
    final surahNames = <int>{for (final v in data.verses) v.surah}
        .map((n) => surahInfo(n).arabicName)
        .join(' • ');
    final starting = data.surahsStarting;
    final children = <Widget>[
      // Page header: juzz (left) + surah name(s) (right, RTL style).
      Row(
        children: [
          Text(
            '${t('juzz')} ${data.juzz}',
            style: TextStyle(
              color: dark ? _darkMuted : HW.muted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            surahNames,
            style: TextStyle(
              color: dark ? _darkText : HW.primary,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      Divider(color: dark ? _darkBorder : HW.border, height: 18),
    ];
    for (final line in data.lines) {
      for (final surah in starting) {
        if (data.lineWhereSurahStarts(surah) == line.lineNumber) {
          children.add(_surahBanner(surah, ink));
          if (surahHasBismillahHeader(surah)) {
            children.add(
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  bismillahText,
                  textAlign: TextAlign.center,
                  textDirection: ui.TextDirection.rtl,
                  style: TextStyle(
                    color: ink,
                    fontSize: 25,
                    fontWeight: FontWeight.w600,
                    height: 1.8,
                  ),
                ),
              ),
            );
          }
        }
      }
      children.add(_line(line, ink));
    }
    children.addAll([
      const SizedBox(height: 10),
      Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
          decoration: BoxDecoration(
            border: Border.all(color: dark ? _darkBorder : HW.border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            '${data.page}',
            style: TextStyle(
              color: dark ? _darkMuted : HW.muted,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    ]);

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: dark ? Colors.black : HW.parchment,
        border: Border.all(color: dark ? _darkBorder : HW.border),
      ),
      // The whole printed page scales to fit the screen, like holding
      // one mushaf page — all 15 lines always visible, never clipped.
      // Andar wali halki kinari asal Mushaf ke frame jaisi hai.
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: dark ? _darkBorder : HW.accent.withValues(alpha: 0.45),
            width: 0.8,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.contain,
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 420,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }

  Widget _surahBanner(int surah, Color ink) {
    final info = surahInfo(surah);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: dark ? const Color(0xFF1A2420) : HW.surfaceSoft,
        border: Border.all(
          color: (dark ? _darkAccent : HW.accent).withValues(alpha: 0.6),
        ),
      ),
      child: Text(
        '${info.arabicName} • ${info.englishName}'
        '${marks.manzilStartingAt(surah, 1) != null ? ' • منزل ${marks.manzilStartingAt(surah, 1)}' : ''}',
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.bold),
      ),
    );
  }

  /// Hizb-quarter ۞ token belongs at the boundary before its first
  /// ayah, so it is drawn after the previous ayah's end marker
  /// (printed mushaf puts it in the margin at that point). Returns
  /// the quarter number when [surah]:[ayah] is the ayah right before
  /// a quarter start.
  int? _quarterStartingAfter(int surah, int ayah) {
    final nextSurah = ayah < surahInfo(surah).ayahCount ? surah : surah + 1;
    final nextAyah = ayah < surahInfo(surah).ayahCount ? ayah + 1 : 1;
    if (nextSurah > 114) return null;
    return marks.hizbQuarterStartingAt(nextSurah, nextAyah);
  }

  Widget _markToken(String text, {double size = 21}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Text(
        text,
        style: TextStyle(
          color: dark ? _darkAccent : HW.accent,
          fontSize: size,
          fontWeight: FontWeight.bold,
          height: 1.95,
        ),
      ),
    );
  }

  Widget _line(MushafLine line, Color ink) {
    final children = <Widget>[];
    for (final word in line.words) {
      children.add(
        GestureDetector(
          onLongPress: () => onLongPressVerse(word.surah, word.ayah),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.5),
            child: Text(
              word.isEndMarker ? '﴿${word.text}﴾' : word.text,
              style: TextStyle(
                color: word.isEndMarker
                    ? (isBookmarked(word.surah, word.ayah)
                          ? (dark ? const Color(0xFF9FD8BC) : HW.primary)
                          : (dark ? _darkAccent : HW.accent))
                    : ink,
                fontSize: 27,
                fontWeight: FontWeight.w600,
                height: 1.95,
              ),
            ),
          ),
        ),
      );
      if (word.isEndMarker) {
        // Tilawat nishanaat, chhape hue Mushaf ki tarah ayah ke akhir
        // mein: sajdah ۩, ruku ع number ke sath, aur agle hizb-quarter
        // ka ۞ us ke arabi naam ke sath.
        if (marks.sajdahAt(word.surah, word.ayah) != null) {
          children.add(_markToken('۩ سجدة', size: 19));
        }
        final ruku = marks.rukuEndingAt(word.surah, word.ayah);
        if (ruku != null) {
          children.add(_markToken('ع $ruku'));
        }
        final quarter = _quarterStartingAfter(word.surah, word.ayah);
        if (quarter != null) {
          children.add(
            _markToken('۞ ${hizbQuarterArabicLabel(quarter)}', size: 19),
          );
        }
      }
    }
    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}

// -------------------------------------------------------- Surah reader

class SurahReaderPage extends StatefulWidget {
  const SurahReaderPage({
    super.key,
    required this.store,
    required this.t,
    required this.meta,
    required this.onChanged,
  });
  final AppStore store;
  final Translate t;
  final SurahMeta meta;
  final Future<void> Function() onChanged;

  @override
  State<SurahReaderPage> createState() => _SurahReaderPageState();
}

class _SurahReaderPageState extends State<SurahReaderPage> {
  final _device = DeviceService();
  late Future<List<Ayah>> _future;
  String? _loadedEdition;
  QuranMarks _marks = QuranMarks.empty;

  AppStore get store => widget.store;
  Translate get t => widget.t;

  @override
  void initState() {
    super.initState();
    _load();
    BundledQuran.marks()
        .then((m) {
          if (mounted) setState(() => _marks = m);
        })
        .catchError((_) {});
    _applyReadingEnvironment(store, _device);
  }

  @override
  void dispose() {
    _restoreReadingEnvironment(_device);
    super.dispose();
  }

  void _load() {
    _loadedEdition = store.translationOn ? store.translationEdition : null;
    _future = QuranApi(store)
        .surah(widget.meta.number, translationEdition: _loadedEdition);
  }

  Future<void> _toggleBookmark(Ayah ayah) async {
    final added = await store.toggleBookmark(
      widget.meta.number,
      ayah.numberInSurah,
      ayah.page,
    );
    await widget.onChanged();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${widget.meta.englishName} ${t('ayah')} ${ayah.numberInSurah} — '
          '${added ? t('bookmarkAdded') : t('bookmarkRemoved')}',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = store.quranDarkMode || HW.dark;
    final rtl = isRtlTranslationLanguage(
      store.translationEdition.split('.').first,
    );
    return Scaffold(
      backgroundColor: dark ? Colors.black : HW.background,
      appBar: AppBar(
        backgroundColor: dark ? Colors.black : HW.background,
        foregroundColor: dark ? _darkText : HW.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('${widget.meta.number}. ${widget.meta.englishName}'),
        actions: [
          IconButton(
            icon: Icon(
              Icons.translate,
              color: store.translationOn
                  ? (dark ? _darkAccent : HW.primary)
                  : (dark ? _darkMuted : HW.muted),
            ),
            tooltip: t('translation'),
            onPressed: () async {
              store.translationOn = !store.translationOn;
              await widget.onChanged();
              if (!mounted) return;
              setState(_load);
            },
          ),
          IconButton(
            icon: Icon(
              Icons.settings_outlined,
              color: dark ? _darkMuted : HW.muted,
            ),
            tooltip: t('readingOptions'),
            onPressed: () => showReadingOptions(
              context,
              store: store,
              t: t,
              onChanged: widget.onChanged,
              onApply: () async {
                await _applyReadingEnvironment(store, _device);
                if (mounted) setState(() {});
              },
            ),
          ),
        ],
      ),
      body: _body(dark, rtl),
    );
  }

  Widget _body(bool dark, bool rtl) {
    return Column(
      children: [
        // Surah header aur translation/mushaf row ek hi card mein —
        // alag alag bikhri cheezein nahi.
        Container(
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          decoration: BoxDecoration(
            color: dark ? _darkSurface : HW.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: dark ? _darkBorder : HW.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.meta.arabicName,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: dark ? _darkText : HW.primary,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${widget.meta.number}. ${widget.meta.englishName}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: dark ? _darkText : HW.ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${widget.meta.ayahCount} ${t('ayahs')} • '
                '${widget.meta.revelation} • ${t('page')} '
                '${widget.meta.startPage}',
                textAlign: TextAlign.center,
                style: TextStyle(color: dark ? _darkMuted : HW.muted),
              ),
              const SizedBox(height: 12),
              Divider(color: dark ? _darkBorder : HW.border, height: 1),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      store.translationOn
                          ? store.translationEditionName
                          : t('translationOff'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: dark ? _darkMuted : HW.muted),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: dark ? _darkText : HW.primary,
                      side: BorderSide(color: dark ? _darkBorder : HW.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.menu_book_outlined, size: 18),
                    label: Text(t('openMushaf')),
                    onPressed: () => _openMushaf(
                      context,
                      store,
                      t,
                      widget.onChanged,
                      widget.meta.startPage,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Ayah>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const LoadingState();
              }
              if (snap.hasError || snap.data == null) {
                return _errorRetry(t, () => setState(_load), dark: dark);
              }
              final ayahs = snap.data!;
              return Container(
                margin: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: dark ? Colors.black : HW.parchment,
                  border: Border.all(color: dark ? _darkBorder : HW.border),
                ),
                child: ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: ayahs.length,
                  itemBuilder: (context, i) {
                    final a = ayahs[i];
                    final bookmarked = store.isBookmarked(
                      widget.meta.number,
                      a.numberInSurah,
                    );
                    return GestureDetector(
                      onLongPress: () => _toggleBookmark(a),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: dark ? _darkSurface : HW.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: bookmarked
                                ? (dark ? const Color(0xFF9FD8BC) : HW.primary)
                                : (dark ? _darkBorder : HW.border),
                            width: bookmarked ? 1.2 : 0.8,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  _numberBadge(
                                    '${a.numberInSurah}',
                                    size: 34,
                                    dark: dark,
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    icon: Icon(
                                      bookmarked
                                          ? Icons.bookmark
                                          : Icons.bookmark_border,
                                      color: bookmarked
                                          ? (dark
                                                ? const Color(0xFF9FD8BC)
                                                : HW.primary)
                                          : (dark ? _darkMuted : HW.muted),
                                    ),
                                    tooltip: t('bookmarks'),
                                    onPressed: () => _toggleBookmark(a),
                                  ),
                                ],
                              ),
                              ..._ayahMarkChips(
                                widget.meta.number,
                                a.numberInSurah,
                                dark,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                a.arabic,
                                textAlign: TextAlign.right,
                                textDirection: ui.TextDirection.rtl,
                                style: TextStyle(
                                  color: dark ? _darkText : HW.ink,
                                  fontSize: 29 * store.quranFontScale,
                                  fontWeight: FontWeight.w600,
                                  height: 2.0,
                                ),
                              ),
                              if (store.translationOn &&
                                  a.translation.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Text(
                                  a.translation,
                                  textAlign: rtl
                                      ? TextAlign.right
                                      : TextAlign.left,
                                  textDirection: rtl
                                      ? ui.TextDirection.rtl
                                      : ui.TextDirection.ltr,
                                  style: TextStyle(
                                    color: dark ? _darkMuted : HW.ink,
                                    fontSize:
                                        (rtl ? 19 : 16) * store.quranFontScale,
                                    height: rtl ? 1.8 : 1.55,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// Tilawat nishanaat ke chhote chips is ayah par: hizb-quarter /
  /// manzil ka aaghaz, sajdah, aur ruku ka ikhtitam.
  List<Widget> _ayahMarkChips(int surah, int ayah, bool dark) {
    final chips = <String>[];
    final quarter = _marks.hizbQuarterStartingAt(surah, ayah);
    if (quarter != null && !(surah == 1 && ayah == 1)) {
      chips.add(
        '۞ ${hizbQuarterArabicLabel(quarter)} — '
        '${hizbQuarterRomanLabel(quarter)}',
      );
    }
    final manzil = _marks.manzilStartingAt(surah, ayah);
    if (manzil != null && manzil > 1) {
      chips.add('۞ منزل — ${t('manzilMark')} $manzil');
    }
    if (_marks.sajdahAt(surah, ayah) != null) {
      chips.add('۩ سجدة — ${t('sajdahMark')}');
    }
    final ruku = _marks.rukuEndingAt(surah, ayah);
    if (ruku != null) {
      chips.add('ع — ${t('rukuMark')} $ruku');
    }
    if (chips.isEmpty) return const [];
    return [
      const SizedBox(height: 6),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final chip in chips)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: dark ? _darkSurface : HW.surfaceSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: (dark ? _darkAccent : HW.accent).withValues(
                    alpha: 0.65,
                  ),
                ),
              ),
              child: Text(
                chip,
                style: TextStyle(
                  color: dark ? _darkAccent : HW.primary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    ];
  }
}
