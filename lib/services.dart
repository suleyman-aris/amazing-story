import 'audio/tts_service.dart';
import 'data/app_queries.dart';
import 'data/database.dart';
import 'gemini/api_key_store.dart';
import 'gemini/gemini_client.dart';
import 'level/level_repository.dart';
import 'story/story_pool.dart';
import 'story/story_repository.dart';

/// App-wide singletons, set once in main().
late final AppDatabase db;
late final LevelRepository levelRepo;
late final StoryRepository storyRepo;
late final TtsService tts;
late final GeminiClient gemini;
late final ApiKeyStore apiKeys;
late final StoryPool storyPool;
late final AppQueries queries;
