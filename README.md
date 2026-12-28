# Amazing Story

[![CI](https://github.com/suleyman-aris/amazing-story/actions/workflows/ci.yml/badge.svg)](https://github.com/suleyman-aris/amazing-story/actions/workflows/ci.yml)

Türkçe konuşanlar için hikaye okuyarak İngilizce kelime öğreten Flutter uygulaması. Hikayeler okuyucunun seviyesine göre Gemini ile üretilir. Bakılan kelimeler takip edilir ve öğrenilene kadar sonraki hikayelere yerleştirilir.

| Ana Sayfa | Kelimeye dokun | Cümleye uzun bas |
|---|---|---|
| ![Ana Sayfa](docs/screenshots/home.png) | ![Kelime penceresi](docs/screenshots/word.png) | ![Cümle çevirisi](docs/screenshots/sentence.png) |

*Görüntüler örnek veriyle, uygulamanın kendi ekranlarından üretilmiştir.*

## Neler yapıyor

- **Seviye testi:** 72 soruluk gömülü bankadan, verilen cevaba göre zorlaşan veya kolaylaşan test (A1–C1).
- **Kelime penceresi:** hikayedeki Türkçe anlam, telaffuz, ses ve çekimli kelimelerde kök hali.
- **Cümle çevirisi:** cümlenin tamamı ve parça parça karşılığı.
- **Kelime takibi:** Learning → Reinforcing → Learned → Review döngüsü.
- **İlerleme:** günlük seri, takvim, haftalık öğrenilen kelimeler, seviye geçmişi.
- **Çevrimdışı okuma:** en fazla iki okunmamış hikaye önceden hazırlanır. Anlamlar ve çeviriler hikayeyle birlikte saklanır.
- **Yedek:** JSON olarak dışa ve içe aktarma.

## Mimari

```mermaid
flowchart TD
    UI["Ekranlar<br/>lib/screens"] --> Repo["StoryRepository · LevelRepository · AppQueries"]
    UI --> Pool["StoryPool<br/>hazır hikaye havuzu"]
    UI --> TTS["TtsService"]
    Repo --> Logic["Saf mantık<br/>kelime döngüsü · seviye"]
    Repo --> DB[("Drift / SQLite")]
    Pool --> Repo
    Pool --> Gen["StoryGenerator<br/>istek · doğrulama · yeniden deneme"]
    Gen --> Gemini["Gemini API"]
    Gen --> Key["Güvenli depo<br/>API anahtarı"]
    TTS --> DB
    TTS --> Commons["Wikimedia Commons"]
    TTS --> Gemini
    TTS --> Device["Cihazın sesi"]
```

## Teknik kararlar

- **Ekranlar yerel veritabanından okur.** Hikaye bir kez üretilir. Sonrasında kelime anlamı veya çeviri için istek gerekmez.
- **Modelin cevabına güvenilmez.** Cevap JSON şemasıyla istenir, sonra ayrıca doğrulanır: uzunluk, zorunlu kelimeler, anlamların oranı, tekrar eden başlık. Geçmeyen cevap nedeni yazılarak en fazla üç kez istenir.
- **Yoğunlukta model değişir.** 503 cevabında önce başka bir modele geçilir, sonra artan aralıklarla beklenir.
- **Çekirdek mantık saf fonksiyonlardır.** Kelime döngüsü ve seviye kuralları veritabanı olmadan test edilir.
- **API anahtarı kullanıcınındır.** Uygulamaya gömülmez, cihazın güvenli deposunda durur, URL'ye ve yedeğe yazılmaz.

## Kurulum

Gerekenler: Flutter 3.44.7. Android derlemesi için Android SDK.

```sh
git clone https://github.com/suleyman-aris/amazing-story.git
cd amazing-story
flutter pub get
flutter run -d chrome
```

Yeni hikaye üretmek için uygulamadaki Ayarlar bölümüne [Google AI Studio](https://aistudio.google.com)'dan alınan bir Gemini API anahtarı girilir. Anahtar olmadan örnek hikaye okunabilir.

Kontroller:

```sh
dart run build_runner build   # veritabanı şeması değişince
dart analyze
flutter test
```

Sürüm etiketi (`v1.0.0` gibi) gönderilince [release.yml](.github/workflows/release.yml) imzalı Android App Bundle üretir. İmza anahtarı depoda değil, GitHub Secrets'tadır.

## Durum

Uygulama Android'de ve test amacıyla web'de çalışır. Google Play sürümü hazırlanıyor, henüz yayında değil.

## Üçüncü taraf içerik

- Yazı tipleri: Inter ve Lora, SIL Open Font License ([Inter](assets/fonts/OFL-Inter.txt), [Lora](assets/fonts/OFL-Lora.txt)).
- Kelime kayıtları çalışma sırasında Wikimedia Commons'tan indirilir, depoda bulunmaz.
