import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

import 'backup.dart';
import 'design.dart';
import 'device.dart';
import 'store.dart';

/// Backup export/import UI for Settings (Marhala 1).
///
/// No new packages: the main route is a real backup FILE — save it
/// with the Android file picker, import by picking the file again
/// (platform channel, no storage permission). Copy/share/paste text
/// stays as a fallback. Import always shows a preview summary and a
/// merge/replace choice before anything is applied. After a
/// successful import [onChanged] refreshes alarms and the widget.
class BackupSection extends StatefulWidget {
  const BackupSection({
    super.key,
    required this.store,
    required this.onChanged,
  });

  final AppStore store;

  /// Save + reschedule alarms + refresh widget (app shell callback).
  final Future<void> Function() onChanged;

  @override
  State<BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends State<BackupSection> {
  AppStore get store => widget.store;
  String _l(String en, String ur) => store.language == 'ur' ? ur : en;

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Ek tap: backup asal file mein save karo (jagah user chunta hai).
  Future<void> _exportFile() async {
    final text = exportBackupJson(store);
    final fileName = backupFileName(DateTime.now());
    final status = await DeviceService().saveBackupFile(text, fileName);
    if (!mounted || status == 'cancelled') return;
    _snack(
      status == 'saved'
          ? _l(
              'Backup file saved: $fileName',
              'Backup file save ho gayi: $fileName',
            )
          : _l(
              'The file could not be saved. Try the text option below.',
              'File save nahi ho saki. Neeche wala text option try karein.',
            ),
    );
  }

  /// Ek tap: backup file chuno, phir wahi check + merge/replace.
  Future<void> _importFile() async {
    final picked = await DeviceService().openBackupFile();
    if (!mounted || picked.status == 'cancelled') return;
    final text = picked.text?.trim() ?? '';
    if (picked.status != 'ok' || text.isEmpty) {
      _snack(
        _l(
          'That file could not be read. Pick your HilalWake backup '
              'file (hilalwake-backup-….json).',
          'Woh file parhi nahi ja saki. Apni HilalWake backup file '
              'chunein (hilalwake-backup-….json).',
        ),
      );
      return;
    }
    await _confirmImport(text);
  }

  Future<void> _export() async {
    final text = exportBackupJson(store);
    final fileName = backupFileName(DateTime.now());
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_l('Backup ready', 'Backup tayyar hai')),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _l(
                  'Your settings, bookmarks, roza tracker and nafl '
                      'tracker are in this backup. Send it to '
                      'yourself (WhatsApp, Drive, notes) or copy '
                      'it somewhere safe. Suggested file name: '
                      '$fileName',
                  'Aap ki settings, bookmarks, roza tracker aur '
                      'nafli tracker is backup mein hain. Isay '
                      'apne paas bhej lein (WhatsApp, Drive, notes) '
                      'ya copy kar ke mehfooz jagah rakh lein. '
                      'File ka tajweez karda naam: $fileName',
                ),
                style: HW.bodyMuted,
              ),
              const SizedBox(height: 12),
              Container(
                constraints: const BoxConstraints(maxHeight: 140),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: HW.surfaceSoft,
                  borderRadius: BorderRadius.circular(HW.radiusSmall),
                  border: Border.all(color: HW.border),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    text,
                    style: TextStyle(
                      color: HW.muted,
                      fontSize: 11,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(_l('Close', 'Band karein')),
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.copy_outlined, size: 18),
            label: Text(_l('Copy', 'Copy karein')),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: text));
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              _snack(
                _l(
                  'Backup copied. Paste it somewhere safe.',
                  'Backup copy ho gaya. Kahin mehfooz jagah paste kar lein.',
                ),
              );
            },
          ),
          FilledButton.icon(
            icon: const Icon(Icons.share_outlined, size: 18),
            label: Text(_l('Share', 'Share karein')),
            onPressed: () async {
              final shared = await DeviceService().shareText(
                text,
                subject: fileName,
              );
              if (!shared) {
                await Clipboard.setData(ClipboardData(text: text));
                if (dialogContext.mounted) Navigator.of(dialogContext).pop();
                _snack(
                  _l(
                    'Share did not open, so the backup was copied instead.',
                    'Share nahi khula, is liye backup copy kar diya hai.',
                  ),
                );
                return;
              }
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
            },
          ),
        ],
      ),
    );
  }

  Future<void> _import() async {
    final controller = TextEditingController();
    final pasted = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_l('Import backup', 'Backup import karein')),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _l(
                  'Paste your HilalWake backup text below. Nothing '
                      'changes until you confirm on the next step.',
                  'Apna HilalWake backup text neeche paste karein. '
                      'Agli screen par tasdeeq se pehle kuch nahi '
                      'badlega.',
                ),
                style: HW.bodyMuted,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                minLines: 5,
                maxLines: 9,
                style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                decoration: InputDecoration(
                  hintText: '{"app":"hilalwake", …}',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(HW.radiusSmall),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                icon: const Icon(Icons.content_paste_outlined, size: 18),
                label: Text(
                  _l('Paste from clipboard', 'Clipboard se paste karein'),
                ),
                onPressed: () async {
                  final data = await Clipboard.getData(Clipboard.kTextPlain);
                  if (data?.text != null) controller.text = data!.text!;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(_l('Cancel', 'Cancel karein')),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(_l('Check backup', 'Backup check karein')),
          ),
        ],
      ),
    );
    if (pasted == null || pasted.isEmpty || !mounted) return;
    await _confirmImport(pasted);
  }

  /// Validate [pasted], show the summary, ask merge/replace, apply.
  /// Shared by file import and paste import — galat file/text par
  /// saaf mana, maujooda data ko haath nahi lagta.
  Future<void> _confirmImport(String pasted) async {
    final BackupSummary summary;
    try {
      summary = inspectBackupJson(pasted);
    } on BackupFormatException catch (e) {
      _snack(_backupError(e.code));
      return;
    } catch (_) {
      _snack(_backupError('notJson'));
      return;
    }

    if (!mounted) return;
    final merge = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_l('Backup found', 'Backup mil gaya')),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_summaryText(summary), style: HW.body),
              const SizedBox(height: 14),
              Text(
                _l(
                  'Merge keeps what is already on this phone and '
                      'adds the backup. Replace removes the current '
                      'bookmarks/trackers and uses only the backup.',
                  'Merge se is phone par maujood cheezein bhi '
                      'raheingi aur backup bhi shamil ho jayega. '
                      'Replace se maujooda bookmarks/trackers hat '
                      'jayenge aur sirf backup rahega.',
                ),
                style: HW.bodyMuted,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(_l('Cancel', 'Cancel karein')),
          ),
          OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(_l('Replace', 'Replace karein')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(_l('Merge', 'Merge karein')),
          ),
        ],
      ),
    );
    if (merge == null || !mounted) return;

    try {
      final result = await importBackupJson(store, pasted, merge: merge);
      await widget.onChanged();
      if (!mounted) return;
      setState(() {});
      _snack(
        _l(
          'Backup imported: ${result.bookmarksImported} bookmarks, '
              '${result.rozaDaysImported} roza days, '
              '${result.naflDaysImported} nafl days.',
          'Backup import ho gaya: ${result.bookmarksImported} '
              'bookmarks, ${result.rozaDaysImported} roza din, '
              '${result.naflDaysImported} nafli din.',
        ),
      );
    } on BackupFormatException catch (e) {
      _snack(_backupError(e.code));
    } catch (_) {
      _snack(
        _l(
          'Import failed. Your current data is unchanged.',
          'Import nahi ho saka. Aap ka maujooda data waisa hi hai.',
        ),
      );
    }
  }

  String _summaryText(BackupSummary s) {
    final when = s.exportedAt;
    final whenText = when == null
        ? ''
        : '${_l('Made on', 'Banaya gaya')}: '
              '${when.year}-${when.month.toString().padLeft(2, '0')}-'
              '${when.day.toString().padLeft(2, '0')}\n';
    return '$whenText'
        '${_l('Bookmarks', 'Bookmarks')}: ${s.bookmarkCount}\n'
        '${_l('Roza tracker days', 'Roza tracker din')}: ${s.rozaDayCount}\n'
        '${_l('Nafl tracker days', 'Nafli tracker din')}: ${s.naflDayCount}\n'
        '${_l('Prayer tracker days', 'Namaz tracker din')}: ${s.namazDayCount}\n'
        '${_l('Settings included', 'Settings shamil')}: '
        '${s.hasSettings ? _l('yes', 'haan') : _l('no', 'nahi')}';
  }

  String _backupError(String code) => switch (code) {
    'wrongApp' => _l(
      'This is not a HilalWake backup.',
      'Ye HilalWake ka backup nahi hai.',
    ),
    'unsupportedVersion' => _l(
      'This backup is from a newer version of HilalWake. '
          'Update the app first.',
      'Ye backup HilalWake ke naye version ka hai. '
          'Pehle app update karein.',
    ),
    _ => _l(
      'This backup text could not be read. Copy the whole '
          'backup and try again.',
      'Ye backup text parha nahi ja saka. Poora backup copy '
          'kar ke dobara koshish karein.',
    ),
  };

  @override
  Widget build(BuildContext context) {
    Widget tile({
      required IconData icon,
      required String title,
      required String subtitle,
      required VoidCallback onTap,
    }) {
      return ListTile(
        leading: Icon(icon, color: HW.primary),
        title: Text(title, style: TextStyle(color: HW.ink)),
        subtitle: Text(subtitle, style: TextStyle(color: HW.muted)),
        trailing: Icon(Icons.chevron_right, color: HW.primary),
        onTap: onTap,
      );
    }

    final divider = Divider(
      color: HW.border,
      height: 1,
      indent: 20,
      endIndent: 20,
    );

    return GlassCard(
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          tile(
            icon: Icons.save_outlined,
            title: _l('Save backup file', 'Backup file save karein'),
            subtitle: _l(
              'One tap: settings, bookmarks and trackers in one file',
              'Ek tap: settings, bookmarks aur trackers ek file mein',
            ),
            onTap: _exportFile,
          ),
          divider,
          tile(
            icon: Icons.folder_open_outlined,
            title: _l(
              'Import from backup file',
              'Backup file se import karein',
            ),
            subtitle: _l(
              'Pick the file, check it, then merge or replace',
              'File chunein, check karein, phir merge ya replace',
            ),
            onTap: _importFile,
          ),
          divider,
          tile(
            icon: Icons.backup_outlined,
            title: _l(
              'Export backup as text',
              'Backup text mein export karein',
            ),
            subtitle: _l(
              'Copy or share the backup as text instead',
              'Backup ko text ki shakl mein copy ya share karein',
            ),
            onTap: _export,
          ),
          divider,
          tile(
            icon: Icons.restore_outlined,
            title: _l('Import backup text', 'Backup text import karein'),
            subtitle: _l(
              'Paste a backup, check it, then merge or replace',
              'Backup paste karein, check karein, phir merge ya replace',
            ),
            onTap: _import,
          ),
        ],
      ),
    );
  }
}
