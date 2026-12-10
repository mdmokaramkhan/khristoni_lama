import 'package:material_ui/material_ui.dart';

import '../bible.dart';
import '../prefs.dart';
import '../song.dart';
import 'about_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListenableBuilder(
        listenable: prefs,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            ListTile(title: Text('Song text size', style: text.titleMedium)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Slider(
                value: prefs.fontSize,
                min: Prefs.minFontSize,
                max: Prefs.maxFontSize,
                divisions: 10,
                label: prefs.fontSize.round().toString(),
                onChanged: prefs.setFontSize,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Text('Nni wâsouhmo nuhye', style: TextStyle(fontSize: prefs.fontSize, height: 1.5)),
            ),
            const Divider(),
            ListTile(title: Text('Appearance', style: text.titleMedium)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.system, label: Text('System'), icon: Icon(Icons.brightness_auto)),
                  ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode)),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode)),
                ],
                selected: {prefs.themeMode},
                onSelectionChanged: (s) => prefs.setThemeMode(s.first),
              ),
            ),
            const Divider(),
            if (firebaseReady) ...[const _DownloadBibleTile(), const Divider()],
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About'),
              subtitle: const Text('Songbook editions and copyright'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AboutScreen())),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fetches every New Testament chapter so it can be read without internet.
class _DownloadBibleTile extends StatefulWidget {
  const _DownloadBibleTile();

  @override
  State<_DownloadBibleTile> createState() => _DownloadBibleTileState();
}

class _DownloadBibleTileState extends State<_DownloadBibleTile> {
  bool _busy = false;

  Future<void> _download() async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final n = await downloadBible();
      messenger.showSnackBar(SnackBar(content: Text('Saved $n chapters for offline reading')));
    } catch (e) {
      messenger.showSnackBar(const SnackBar(content: Text('Download failed. Check your internet and try again.')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.download_for_offline_outlined),
      title: const Text('Download New Testament'),
      subtitle: const Text('Read every chapter without internet'),
      trailing: _busy ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)) : null,
      onTap: _busy ? null : _download,
    );
  }
}
