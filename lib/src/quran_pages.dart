import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'design.dart';
import 'device.dart';
import 'quran_api.dart';
import 'quran_data.dart';
import 'store.dart';

/// Quran section: home/index, mushaf page reader, surah reader,
/// bookmarks, translation picker and reading options.
/// Design stays HilalWake's own (deep teal/indigo/gold/coral, glass
/// cards, parchment mushaf) — layout is inspired by familiar Quran-app
/// patterns (continue reading, juzz/surah index, goto page, bookmarks).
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

Widget _errorRetry(Translate t, VoidCallback onRetry) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off, color: HW.coral, size: 44),
          const SizedBox(height: 12),
          Text(
            t('loadError'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: HW.cream, height: 1.45),
          ),
          const SizedBox(height: 14),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: HW.coral,
              foregroundColor: Colors.white,
            ),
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
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 122),
        children: [
          FadeSlideIn(
            child: ScreenTitle(
              title: t('quran'),
              icon: Icons.menu_book,
              subtitle: '604 ${t('page')} • 30 ${t('juzz')} • 114',
            ),
          ),
          const SizedBox(height: 16),
          // Continue reading card.
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(HW.radius),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [HW.sehriDeep, HW.teal],
              ),
              border: Border.all(
                color: HW.gold.withValues(alpha: 0.65),
                width: 0.9,
              ),
              boxShadow: [
                BoxShadow(
                  color: HW.moonBlue.withValues(alpha: 0.22),
                  blurRadius: 22,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const IconBadge(
                      Icons.menu_book,
                      size: 58,
                      colors: [HW.tealBright, HW.sehriDeep],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            store.hasLastRead
                                ? t('continueReading')
                                : t('startReading'),
                            style: const TextStyle(
                              color: HW.gold,
                              fontSize: 12,
                              letterSpacing: 1.6,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${lastSurah.arabicName} • ${lastSurah.englishName}',
                            style: const TextStyle(
                              color: HW.cream,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${t('page')} ${store.lastReadPage} • '
                            '${t('juzz')} ${juzzForPage(store.lastReadPage)}',
                            style: const TextStyle(color: HW.paleGold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                GoldProgressBar(value: store.lastReadPage / 604),
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: HW.coral,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    elevation: 6,
                    shadowColor: HW.coral.withValues(alpha: 0.55),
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
          const SizedBox(height: 18),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.15,
            children: [
              _indexTile(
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
              _indexTile(
                icon: Icons.list_alt,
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
              _indexTile(
                icon: Icons.find_in_page_outlined,
                label: t('gotoPage'),
                onTap: () => _gotoPageDialog(context),
              ),
              _indexTile(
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
          const SizedBox(height: 18),
          // Translation section.
          GlassCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.translate, color: HW.gold),
                  title: Text(
                    t('translation'),
                    style: const TextStyle(color: HW.cream),
                  ),
                  subtitle: Text(
                    store.translationOn
                        ? store.translationEditionName
                        : t('translationOff'),
                    style: const TextStyle(color: HW.gold),
                  ),
                  value: store.translationOn,
                  activeThumbColor: HW.gold,
                  onChanged: (v) async {
                    store.translationOn = v;
                    await _refresh();
                  },
                ),
                const Divider(
                  color: HW.gold,
                  height: 1,
                  indent: 20,
                  endIndent: 20,
                ),
                ListTile(
                  leading: const Icon(Icons.language, color: HW.gold),
                  title: Text(
                    t('chooseTranslation'),
                    style: const TextStyle(color: HW.cream),
                  ),
                  subtitle: Text(
                    store.translationEditionName,
                    style: const TextStyle(color: HW.gold),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: HW.gold),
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

  Widget _indexTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    String? badge,
  }) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconBadge(icon, size: 56),
                const SizedBox(height: 11),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: HW.cream,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (badge != null)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: HW.coral,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _gotoPageDialog(BuildContext context) async {
    final controller = TextEditingController();
    final page = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: HW.deepTeal,
        title: Text(t('gotoPage'), style: const TextStyle(color: HW.cream)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          style: const TextStyle(color: HW.cream, fontSize: 20),
          decoration: InputDecoration(
            hintText: t('gotoPageHint'),
            hintStyle: const TextStyle(color: HW.gold),
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: HW.gold),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: HW.coral),
            ),
          ),
          onSubmitted: (v) =>
              Navigator.of(dialogContext).pop(int.tryParse(v.trim())),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(t('close')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: HW.coral,
              foregroundColor: Colors.white,
            ),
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
      appBar: AppBar(title: Text(t('juzzIndex'))),
      body: SkyBackground(
        child: ListView.builder(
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
                leading: StarBadge(label: '${j.number}'),
                title: Text(
                  '${t('juzz')} ${j.number}',
                  style: const TextStyle(
                    color: HW.cream,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  '${s.englishName} • ${t('ayah')} ${j.startAyah}',
                  style: const TextStyle(color: HW.gold),
                ),
                trailing: Text(
                  '${t('page')} ${j.startPage}',
                  style: const TextStyle(color: HW.paleGold),
                ),
                onTap: () =>
                    _openMushaf(context, store, t, onChanged, j.startPage),
              ),
            );
          },
        ),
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
    final list = QuranApi(widget.store)
        .surahList()
        .where(
          (s) =>
              _query.isEmpty ||
              s.englishName.toLowerCase().contains(_query) ||
              s.number.toString() == _query,
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(t('surahIndex'))),
      body: SkyBackground(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: TextField(
                style: const TextStyle(color: HW.cream),
                decoration: InputDecoration(
                  hintText: t('searchSurah'),
                  hintStyle: const TextStyle(color: HW.gold),
                  prefixIcon: const Icon(Icons.search, color: HW.gold),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.08),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(HW.radiusSmall),
                    borderSide: BorderSide(
                      color: HW.gold.withValues(alpha: 0.5),
                      width: 0.8,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(HW.radiusSmall),
                    borderSide: const BorderSide(color: HW.coral),
                  ),
                ),
                onChanged: (v) => setState(() => _query = v.toLowerCase()),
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
                      leading: StarBadge(label: '${s.number}'),
                      title: Text(
                        s.englishName,
                        style: const TextStyle(color: HW.cream),
                      ),
                      subtitle: Text(
                        '${s.ayahCount} ${t('ayahs')} • ${s.revelation} • '
                        '${t('page')} ${s.startPage}',
                        style: const TextStyle(color: HW.gold),
                      ),
                      trailing: Text(
                        s.arabicName,
                        style: const TextStyle(
                          color: HW.paleGold,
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
      appBar: AppBar(title: Text(t('bookmarks'))),
      body: SkyBackground(
        child: store.bookmarks.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.bookmark_border,
                        color: HW.gold,
                        size: 52,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        t('noBookmarks'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: HW.cream, height: 1.5),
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
                      leading: const Icon(Icons.bookmark, color: HW.coral),
                      title: Text(
                        '${s.englishName} • ${t('ayah')} ${b.ayah}',
                        style: const TextStyle(color: HW.cream),
                      ),
                      subtitle: Text(
                        '${s.arabicName} • ${t('page')} ${b.page} • '
                        '${t('juzz')} ${juzzForPage(b.page)}',
                        style: const TextStyle(color: HW.gold),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: HW.coral),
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
      appBar: AppBar(title: Text(t('chooseTranslation'))),
      body: SkyBackground(
        child: Column(
          children: [
            GlassCard(
              margin: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              padding: EdgeInsets.zero,
              child: SwitchListTile(
                secondary: const Icon(Icons.translate, color: HW.gold),
                title: Text(
                  t('translation'),
                  style: const TextStyle(color: HW.cream),
                ),
                subtitle: Text(
                  store.translationOn
                      ? store.translationEditionName
                      : t('translationOff'),
                  style: const TextStyle(color: HW.gold),
                ),
                value: store.translationOn,
                activeThumbColor: HW.gold,
                onChanged: (v) async {
                  store.translationOn = v;
                  await widget.onChanged();
                  if (mounted) setState(() {});
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
              child: TextField(
                style: const TextStyle(color: HW.cream),
                decoration: InputDecoration(
                  hintText: t('searchTranslation'),
                  hintStyle: const TextStyle(color: HW.gold),
                  prefixIcon: const Icon(Icons.search, color: HW.gold),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.08),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(HW.radiusSmall),
                    borderSide: BorderSide(
                      color: HW.gold.withValues(alpha: 0.5),
                      width: 0.8,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(HW.radiusSmall),
                    borderSide: const BorderSide(color: HW.coral),
                  ),
                ),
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
                              padding: const EdgeInsets.fromLTRB(22, 16, 22, 6),
                              child: Text(
                                e.languageName.toUpperCase(),
                                style: const TextStyle(
                                  color: HW.gold,
                                  fontSize: 12,
                                  letterSpacing: 1.8,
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
                            borderAlpha: selected ? 0.95 : 0.4,
                            child: ListTile(
                              leading: Icon(
                                selected
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_unchecked,
                                color: selected ? HW.coral : HW.gold,
                              ),
                              title: Text(
                                e.englishName,
                                style: const TextStyle(color: HW.cream),
                              ),
                              subtitle: Text(
                                e.name,
                                style: const TextStyle(color: HW.gold),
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
    backgroundColor: HW.deepTeal,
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
      secondary: Icon(icon, color: HW.gold),
      title: Text(title, style: const TextStyle(color: HW.cream)),
      subtitle: Text(subtitle, style: const TextStyle(color: HW.gold)),
      value: value,
      activeThumbColor: HW.gold,
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 18, 12, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                t('readingOptions'),
                style: const TextStyle(
                  color: HW.cream,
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
                    const Icon(Icons.brightness_low, color: HW.gold, size: 20),
                    Expanded(
                      child: Slider(
                        value: store.quranBrightness,
                        min: 0.05,
                        max: 1,
                        activeColor: HW.gold,
                        onChanged: (v) {
                          store.quranBrightness = v;
                          widget.onApply();
                          setState(() {});
                        },
                        onChangeEnd: (_) => _save(),
                      ),
                    ),
                    const Icon(Icons.brightness_high, color: HW.gold, size: 20),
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
                      style: const TextStyle(color: HW.gold),
                    ),
                    Expanded(
                      child: Slider(
                        value: store.quranAutoScrollSpeed,
                        min: 1,
                        max: 5,
                        divisions: 4,
                        activeColor: HW.gold,
                        onChanged: (v) {
                          store.quranAutoScrollSpeed = v;
                          setState(() {});
                        },
                        onChangeEnd: (_) => _save(),
                      ),
                    ),
                    Text(
                      '${store.quranAutoScrollSpeed.round()}',
                      style: const TextStyle(color: HW.cream),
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
  Timer? _autoTimer;
  Timer? _resumeTimer;
  bool _autoPaused = false;
  bool _verticalJumped = false;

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
    setState(() => _page = page);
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
    final dark = store.quranDarkMode;
    return Scaffold(
      backgroundColor: dark ? Colors.black : HW.indigo,
      appBar: AppBar(
        backgroundColor: dark ? Colors.black : Colors.transparent,
        title: Text('${t('page')} $_page • ${t('juzz')} ${juzzForPage(_page)}'),
        actions: [
          if (store.translationOn)
            IconButton(
              icon: Icon(
                Icons.translate,
                color: _showTranslation ? HW.coral : HW.paleGold,
              ),
              tooltip: _showTranslation
                  ? t('hideTranslation')
                  : t('showTranslation'),
              onPressed: () =>
                  setState(() => _showTranslation = !_showTranslation),
            ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: HW.paleGold),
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
      body: Container(
        decoration: dark ? const BoxDecoration(color: Colors.black) : null,
        child: dark ? _readerBody() : SkyBackground(child: _readerBody()),
      ),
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
          });
        }
        return _MushafPageView(
          data: snap.data!,
          dark: store.quranDarkMode,
          t: t,
          isBookmarked: store.isBookmarked,
          onLongPressVerse: (surah, ayah) => _toggleBookmark(surah, ayah, page),
        );
      },
    );
  }

  Widget _translationPanel() {
    final dark = store.quranDarkMode;
    final rtl = isRtlTranslationLanguage(
      store.translationEdition.split('.').first,
    );
    return Container(
      height: 230,
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF141414) : HW.deepTeal,
        border: const Border(top: BorderSide(color: HW.gold, width: 0.8)),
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
                });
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
                          style: const TextStyle(
                            color: HW.gold,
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
                            color: HW.cream,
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

/// One printed mushaf page: header, real line breaks, page number.
class _MushafPageView extends StatelessWidget {
  const _MushafPageView({
    required this.data,
    required this.dark,
    required this.t,
    required this.isBookmarked,
    required this.onLongPressVerse,
  });
  final MushafPage data;
  final bool dark;
  final Translate t;
  final bool Function(int surah, int ayah) isBookmarked;
  final void Function(int surah, int ayah) onLongPressVerse;

  @override
  Widget build(BuildContext context) {
    final ink = dark ? HW.cream : HW.ink;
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
              color: dark ? HW.paleGold : HW.englishInk,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            surahNames,
            style: TextStyle(
              color: dark ? HW.paleGold : HW.urduInk,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      const Divider(color: HW.gold, height: 18),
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
            border: Border.all(color: HW.gold.withValues(alpha: 0.8)),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            '${data.page}',
            style: TextStyle(
              color: dark ? HW.paleGold : HW.englishInk,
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
        borderRadius: BorderRadius.circular(HW.radius),
        color: dark ? Colors.black : null,
        gradient: dark
            ? null
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [HW.parchment, HW.parchmentDeep],
              ),
        border: Border.all(
          color: HW.gold.withValues(alpha: dark ? 0.55 : 0.75),
          width: 0.9,
        ),
      ),
      // The whole printed page scales to fit the screen, like holding
      // one mushaf page — all 15 lines always visible, never clipped.
      // Andar wali doosri sunehri kinari asal Mushaf ke frame jaisi hai.
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(HW.radius - 6),
          border: Border.all(
            color: HW.gold.withValues(alpha: dark ? 0.4 : 0.65),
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
        borderRadius: BorderRadius.circular(HW.radiusSmall),
        gradient: LinearGradient(
          colors: dark
              ? [HW.violet, HW.teal]
              : [
                  HW.gold.withValues(alpha: 0.55),
                  HW.sunset.withValues(alpha: 0.45),
                  HW.gold.withValues(alpha: 0.55),
                ],
        ),
        border: Border.all(color: HW.gold, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: HW.gold.withValues(alpha: 0.30),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.star, color: HW.gold, size: 16),
          const SizedBox(width: 10),
          Text(
            '${info.arabicName} • ${info.englishName}',
            style: TextStyle(
              color: ink,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 10),
          const Icon(Icons.star, color: HW.gold, size: 16),
        ],
      ),
    );
  }

  Widget _line(MushafLine line, Color ink) {
    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final word in line.words)
              GestureDetector(
                onLongPress: () => onLongPressVerse(word.surah, word.ayah),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.5),
                  child: Text(
                    word.isEndMarker ? '﴿${word.text}﴾' : word.text,
                    style: TextStyle(
                      color: word.isEndMarker
                          ? (isBookmarked(word.surah, word.ayah)
                                ? HW.coral
                                : HW.gold)
                          : ink,
                      fontSize: 27,
                      fontWeight: FontWeight.w600,
                      height: 1.95,
                    ),
                  ),
                ),
              ),
          ],
        ),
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

  AppStore get store => widget.store;
  Translate get t => widget.t;

  @override
  void initState() {
    super.initState();
    _load();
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
    final dark = store.quranDarkMode;
    final rtl = isRtlTranslationLanguage(
      store.translationEdition.split('.').first,
    );
    return Scaffold(
      backgroundColor: dark ? Colors.black : HW.indigo,
      appBar: AppBar(
        backgroundColor: dark ? Colors.black : Colors.transparent,
        title: Text('${widget.meta.number}. ${widget.meta.englishName}'),
        actions: [
          IconButton(
            icon: Icon(
              Icons.translate,
              color: store.translationOn ? HW.coral : HW.paleGold,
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
            icon: const Icon(Icons.settings_outlined, color: HW.paleGold),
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
      body: Container(
        decoration: dark ? const BoxDecoration(color: Colors.black) : null,
        child: dark ? _body(dark, rtl) : SkyBackground(child: _body(dark, rtl)),
      ),
    );
  }

  Widget _body(bool dark, bool rtl) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: MihrabHeader(
            arabicName: widget.meta.arabicName,
            englishName: '${widget.meta.number}. ${widget.meta.englishName}',
            subtitle:
                '${widget.meta.ayahCount} ${t('ayahs')} • '
                '${widget.meta.revelation} • ${t('page')} ${widget.meta.startPage}',
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  store.translationOn
                      ? store.translationEditionName
                      : t('translationOff'),
                  style: const TextStyle(color: HW.gold),
                ),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: HW.paleGold,
                  side: const BorderSide(color: HW.gold),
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
        ),
        Expanded(
          child: FutureBuilder<List<Ayah>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const LoadingState();
              }
              if (snap.hasError || snap.data == null) {
                return _errorRetry(t, () => setState(_load));
              }
              final ayahs = snap.data!;
              return Container(
                margin: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(HW.radius),
                  color: dark ? Colors.black : null,
                  gradient: dark
                      ? null
                      : const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [HW.parchment, HW.parchmentDeep],
                        ),
                  border: Border.all(
                    color: HW.gold.withValues(alpha: 0.7),
                    width: 0.9,
                  ),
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
                          color: dark
                              ? Colors.white.withValues(alpha: 0.06)
                              : HW.cream.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(HW.radiusSmall),
                          border: Border.all(
                            color: bookmarked
                                ? HW.coral
                                : HW.gold.withValues(alpha: 0.55),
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
                                  StarBadge(
                                    label: '${a.numberInSurah}',
                                    size: 34,
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    icon: Icon(
                                      bookmarked
                                          ? Icons.bookmark
                                          : Icons.bookmark_border,
                                      color: bookmarked
                                          ? HW.coral
                                          : (dark
                                                ? HW.paleGold
                                                : HW.englishInk),
                                    ),
                                    tooltip: t('bookmarks'),
                                    onPressed: () => _toggleBookmark(a),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                a.arabic,
                                textAlign: TextAlign.right,
                                textDirection: ui.TextDirection.rtl,
                                style: TextStyle(
                                  color: dark ? HW.cream : HW.ink,
                                  fontSize: 29,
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
                                    color: dark
                                        ? HW.paleGold
                                        : (rtl ? HW.urduInk : HW.englishInk),
                                    fontSize: rtl ? 19 : 16,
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
}
