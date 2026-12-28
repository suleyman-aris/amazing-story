# Amazing Story

Gemini ile üretilen, seviyeye uygun İngilizce hikayelerle kelime öğreten Flutter uygulaması.

## Kurallar

- Kullanıcıyla Türkçe konuş. Kod, kod yorumları ve commit mesajları İngilizce.
- Her tamamlanan adımda analiz ve testleri çalıştır, commit'le, branch'i GitHub'a gönder.
- İş akışı: issue → branch → küçük, anlamlı commit'ler → pull request → CI geçer → `main`'e birleşir. `main`'e doğrudan gönderme.
- Geçmişe tarihli veya yapay commit atma.
- Kullanıcı istemedikçe yeni özellik ekleme. Onaylanmış bir kararı değiştirmeden önce kullanıcıya söyle.
- Mevcut testler geçmeye devam etmeli.

## Belgeler

`docs/private/` git'e girmez, yalnızca geliştiricinin bilgisayarında bulunur:

- `PRD_hikaye_ingilizce_guncel.md`: uygulamanın bugünkü davranışı.
- `PRD_play_store_gecisi.md`: Google Play'e geçişin aşamaları ve kararları. Çelişki olursa bu geçerlidir. Aşamalar sırayla yapılır.

Uygulamanın davranışını değiştirmeden önce ilgili bölümü oku.

## Gizlilik

- Depo herkese açık. İmza dosyası, `key.properties`, API anahtarı, yedek JSON'u, APK ve AAB asla commit'lenmez. Her gönderimden önce diff'e bak.
- Kullanıcının parolasını, API anahtarını veya imza parolasını isteme, sohbete yazdırma.
- Gemini anahtarı yalnızca güvenli depoda durur ve yalnızca `x-goog-api-key` başlığında gönderilir. URL'ye, log'a, yedeğe yazılmaz.
- Commit e-postası GitHub'ın noreply adresidir (depo ayarında kayıtlı).

## Komutlar

```sh
flutter pub get
dart run build_runner build   # lib/data/database.dart değişince
dart analyze
flutter test
flutter run -d chrome --web-port 5050
```

`lib/data/database.g.dart` commit'lenir; CI güncel olduğunu kontrol eder.

### Bu Windows bilgisayarında

Windows Uygulama Denetimi bazı Flutter araçlarını engelliyor. İlkeyi aşmaya çalışma, aracı çağırmayan ayarı kullan:

- `impellerc.exe` engellenirse: `flutter test --no-pub --no-test-assets`. Bu ayarda `ink_sparkle.frag` bulunamadığı için dokunma efekti kullanan 2 test düşer (`bottom_bars_test`: "floating bar reports the tapped tab", `sentence_translation_test`: "long press opens the sentence"). Başka bir test düşerse gerçek hatadır. Tam sonuç CI'dadır.
- Aynı engel yüzünden burada APK veya AAB derlenemez. Derleme GitHub Actions'ta yapılır.

## Android sürümü

- Uygulama kimliği `com.suleymanaris.amazingstory`. Dart paket adı ve yedek dosyasındaki `app` değeri `hikaye_ingilizce` olarak kalır; değişirse eski yedekler açılmaz.
- Yükleme anahtarını kullanıcı kendi terminalinde `tool/create_upload_key.ps1` ile oluşturur. Anahtar depo dışında, `android/key.properties` git dışında durur.
- Sürüm: `pubspec.yaml` içindeki `version` artırılır (`+` sonrası her Play yüklemesinde büyümeli), `main`'e birleşir, `v1.0.0` biçiminde etiket gönderilir. `release.yml` imzalı AAB ve APK'yı çalışmanın artifact'i olarak üretir.
- CI her PR'da geçici bir anahtarla AAB derler.

## Kod düzeni

- `lib/words/`, `lib/level/`, `lib/progress/`: saf mantık, veritabanı olmadan test edilir.
- `lib/story/`: hikaye modeli, kayıt ve hazır hikaye havuzu.
- `lib/gemini/`: istek, doğrulama, yeniden deneme.
- `lib/audio/`: önbellek → Wikimedia Commons → Gemini TTS → cihaz sesi.
- `lib/data/`: Drift veritabanı, sorgular, yedek.
- `lib/screens/`, `lib/widgets/`, `lib/features/splash/`, `lib/theme/`: arayüz.
- `lib/services.dart`: uygulama geneli nesneler, `main()` içinde bir kez kurulur.
- `tool/`: ikon ve ekran görüntüsü üreticileri (`flutter test tool/...`).
