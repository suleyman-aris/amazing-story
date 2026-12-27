import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../app_settings.dart';
import '../data/backup.dart';
import '../level/cefr_level.dart';
import '../main.dart' show StartGate;
import '../services.dart';
import '../theme/app_colors.dart';
import '../widgets/speak_button.dart';
import 'home_shell.dart' show shellTab;
import 'api_key_section.dart';
import 'level/level_flow.dart';
import 'level/level_test_screen.dart';

/// Keep in step with `version:` in pubspec.yaml.
const appVersion = '1.0.0';

/// Settings (PRD §7.8): reading & voice, level, story generation,
/// data (backup) and version.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  CefrLevel? _level;
  late double _speed = tts.speed;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final level = await levelRepo.current();
    if (mounted) setState(() => _level = level);
  }

  Future<void> _pickLevel() async {
    final picked = await showLevelPicker(context, current: _level);
    if (picked == null) return;
    await levelRepo.set(picked, LevelSource.manual);
    await _load();
  }

  Future<void> _retakeTest() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const LevelTestScreen(firstRun: false)),
    );
    await _load();
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: AppColors.cardHighlight,
      content: Text(message, style: TextStyle(color: AppColors.textPrimary)),
    ));
  }

  Future<void> _export() async {
    setState(() => _busy = true);
    try {
      final now = DateTime.now();
      final json = await BackupService(db).export(now: now);
      final saved = await FilePicker.saveFile(
        fileName: BackupService.fileName(now),
        bytes: utf8.encode(json),
        mimeType: 'application/json',
        dialogTitle: 'Yedeği kaydet',
      );
      if (saved != null) _snack('Yedek kaydedildi.');
    } catch (e) {
      _snack('Yedek kaydedilemedi: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final files = await FilePicker.pickFiles(
      dialogTitle: 'Yedek dosyasını seç',
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (files.isEmpty || !mounted) return;
    final backup = BackupService(db);
    final String raw;
    final BackupSummary summary;
    try {
      raw = utf8.decode(await files.first.readAsBytes());
      summary = backup.inspect(raw);
    } on BackupException catch (e) {
      _snack(e.message);
      return;
    } catch (_) {
      _snack('Dosya okunamadı.');
      return;
    }
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Yedek içe aktarılsın mı?'),
        content: Text(
          'Yedekte ${summary.stories} hikaye, ${summary.words} kelime ve '
          '${summary.days} çalışılmış gün var.\n\n'
          'Bu cihazdaki tüm veriler silinip yedektekilerle değiştirilecek. '
          'Bu geri alınamaz. API anahtarın yedekte yoktur, olduğu gibi kalır.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('İçe aktar'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await backup.import(raw);
    } catch (e) {
      if (mounted) setState(() => _busy = false);
      _snack(e is BackupException ? e.message : 'İçe aktarılamadı: $e');
      return;
    }
    await loadAppSettings();
    storyRepo.revision.value++;
    shellTab.value = 0;
    if (!mounted) return;
    // Start again from the gate: level, home and tabs reload.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const StartGate()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _SectionTitle('Okuma ve ses'),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 4, 0),
                  child: Row(
                    children: [
                      const Expanded(child: Text('Ses hızı')),
                      Text('${_speed.toStringAsFixed(1)}x',
                          style: text.titleMedium
                              ?.copyWith(color: AppColors.amber)),
                      SpeakButton(
                        text: 'This is how the stories will sound.',
                        id: 'speed-sample',
                        tooltip: 'Örnek dinle',
                      ),
                    ],
                  ),
                ),
                Slider(
                  value: _speed,
                  min: ttsSpeedMin,
                  max: ttsSpeedMax,
                  divisions: ((ttsSpeedMax - ttsSpeedMin) * 10).round(),
                  label: '${_speed.toStringAsFixed(1)}x',
                  onChanged: (v) => setState(() => _speed = v),
                  onChangeEnd: setTtsSpeed,
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Expanded(child: Text('Tema')),
                      ValueListenableBuilder<bool>(
                        valueListenable: lightTheme,
                        builder: (context, light, _) =>
                            SegmentedButton<bool>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: false,
                              label: Text('Koyu'),
                              icon: Icon(Icons.dark_mode_rounded),
                            ),
                            ButtonSegment(
                              value: true,
                              label: Text('Açık'),
                              icon: Icon(Icons.light_mode_rounded),
                            ),
                          ],
                          selected: {light},
                          onSelectionChanged: (v) => setLightTheme(v.first),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SectionTitle('Seviye'),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Mevcut seviye'),
                  subtitle: Text(_level?.description ?? '',
                      style: text.bodySmall
                          ?.copyWith(color: AppColors.textSecondary)),
                  trailing: Text(
                    _level?.code ?? '-',
                    style: text.titleMedium?.copyWith(
                      color: AppColors.amber,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: _pickLevel,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.refresh_rounded),
                  title: const Text('Seviye testini tekrarla'),
                  onTap: _retakeTest,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SectionTitle('Hikaye üretimi'),
          const ApiKeySection(),
          const SizedBox(height: 24),
          _SectionTitle('Veriler'),
          Card(
            child: Column(
              children: [
                ListTile(
                  enabled: !_busy,
                  leading: const Icon(Icons.upload_file_rounded),
                  title: const Text('Yedeği dışa aktar'),
                  subtitle: Text(
                      'Hikayeler, kelimeler, takvim ve ayarlar (JSON)',
                      style: text.bodySmall
                          ?.copyWith(color: AppColors.textSecondary)),
                  onTap: _export,
                ),
                const Divider(height: 1),
                ListTile(
                  enabled: !_busy,
                  leading: const Icon(Icons.download_rounded),
                  title: const Text('Yedeği içe aktar'),
                  subtitle: Text('Bu cihazdaki verilerin yerine geçer',
                      style: text.bodySmall
                          ?.copyWith(color: AppColors.textSecondary)),
                  onTap: _import,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text('Hikaye İngilizce · Sürüm $appVersion',
                style: text.bodySmall?.copyWith(color: AppColors.textMuted)),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(
          title,
          style: Theme.of(context)
              .textTheme
              .labelLarge
              ?.copyWith(color: AppColors.textSecondary),
        ),
      );
}
