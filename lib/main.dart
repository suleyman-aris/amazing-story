import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_settings.dart';
import 'audio/tts_service.dart';
import 'data/app_queries.dart';
import 'data/database.dart';
import 'features/splash/splash_screen.dart';
import 'gemini/api_key_store.dart';
import 'gemini/gemini_client.dart';
import 'gemini/story_generator.dart';
import 'story/story_pool.dart';
import 'level/cefr_level.dart';
import 'level/level_repository.dart';
import 'screens/home_shell.dart';
import 'screens/level/level_test_screen.dart';
import 'services.dart';
import 'story/story_repository.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final family in ['Inter', 'Lora']) {
      yield LicenseEntryWithLineBreaks(
          [family], await rootBundle.loadString('assets/fonts/OFL-$family.txt'));
    }
  });
  db = AppDatabase();
  levelRepo = LevelRepository(db);
  storyRepo = StoryRepository(db, levelRepo);
  queries = AppQueries(db);
  gemini = GeminiClient();
  apiKeys = ApiKeyStore(db);
  storyPool = StoryPool(
    repo: storyRepo,
    levels: levelRepo,
    source: StoryGenerator(gemini, apiKeys),
  );
  tts = TtsService(cache: db, readApiKey: apiKeys.readKey);
  runApp(const HikayeApp());
}

/// Work done while the splash plays: open the database, read settings,
/// and decide the first screen (no level yet → level test, PRD §4).
Future<Widget> prepareApp() async {
  final removed = await storyRepo.removeBrokenReady();
  if (removed > 0) debugPrint('Removed $removed ready stories without meanings');
  await loadAppSettings();
  final level = await levelRepo.current();
  return level == null
      ? const LevelTestScreen(firstRun: true)
      : const HomeShell();
}

class HikayeApp extends StatefulWidget {
  const HikayeApp({super.key});

  @override
  State<HikayeApp> createState() => _HikayeAppState();
}

class _HikayeAppState extends State<HikayeApp> {
  @override
  void initState() {
    super.initState();
    lightTheme.addListener(_onTheme);
  }

  @override
  void dispose() {
    lightTheme.removeListener(_onTheme);
    super.dispose();
  }

  /// AppColors are plain getters, so widgets that read them do not
  /// depend on Theme: rebuild every element once after a switch.
  void _onTheme() {
    setState(() {});
    void rebuild(Element e) {
      e.markNeedsBuild();
      e.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.build();
    return MaterialApp(
      title: 'Amazing Story',
      debugShowCheckedModeBanner: false,
      theme: theme,
      darkTheme: theme,
      themeMode: lightTheme.value ? ThemeMode.light : ThemeMode.dark,
      home: const SplashScreen(prepare: prepareApp),
    );
  }
}

/// First launch (no level saved yet) → required level test (PRD §4).
/// Also the place the app goes back to after a backup is imported.
class StartGate extends StatelessWidget {
  const StartGate({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<CefrLevel?>(
      future: levelRepo.current(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.amber),
            ),
          );
        }
        return snapshot.data == null
            ? const LevelTestScreen(firstRun: true)
            : const HomeShell();
      },
    );
  }
}
