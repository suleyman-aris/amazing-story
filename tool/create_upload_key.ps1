<#
.SYNOPSIS
  Creates the Google Play upload key and android/key.properties.

.DESCRIPTION
  Asks for a password in this terminal only. It is never printed or passed on a
  command line. An existing key is never overwritten.
  With -UploadSecrets the key is also stored in GitHub Secrets for the release
  workflow (needs a signed-in GitHub CLI).
#>
param(
  [string]$KeyDir = (Join-Path $HOME 'amazing-story-signing'),
  [string]$PropertiesFile = (Join-Path $PSScriptRoot '..\android\key.properties'),
  [string]$Repo = 'suleyman-aris/amazing-story',
  [switch]$UploadSecrets
)
$ErrorActionPreference = 'Stop'

function ConvertTo-PlainText([securestring]$Value) {
  (New-Object System.Net.NetworkCredential('', $Value)).Password
}

function Find-Program([string]$Name, [string]$Fallback) {
  $found = Get-Command $Name -ErrorAction SilentlyContinue
  if ($found) { return $found.Source }
  if (Test-Path $Fallback) { return $Fallback }
  throw "$Name bulunamadı."
}

$utf8 = New-Object System.Text.UTF8Encoding($false)
$keystore = Join-Path $KeyDir 'upload-keystore.jks'
$PropertiesFile = [System.IO.Path]::GetFullPath($PropertiesFile)

if (Test-Path $keystore) {
  Write-Host "Anahtar zaten var, değiştirilmedi: $keystore"
  if (-not (Test-Path $PropertiesFile)) {
    throw "Anahtar var ama $PropertiesFile yok. Dosyayı yedeğinden geri koy."
  }
} else {
  if (Test-Path $PropertiesFile) { throw "$PropertiesFile zaten var, üzerine yazılmadı." }
  $keytool = Find-Program 'keytool' "$env:ProgramFiles\Android\Android Studio\jbr\bin\keytool.exe"

  Write-Host 'Yükleme anahtarı için bir parola belirle ve parola yöneticine kaydet.'
  Write-Host 'En az 12 karakter; boşluk ve Türkçe harf kullanma. Yazarken görünmez.'
  while ($true) {
    $password = ConvertTo-PlainText (Read-Host 'Parola' -AsSecureString)
    if ($password -cnotmatch '^[!-~]{12,}$') { Write-Host 'Uygun değil, tekrar dene.'; continue }
    if ($password -cne (ConvertTo-PlainText (Read-Host 'Parola (tekrar)' -AsSecureString))) {
      Write-Host 'İki parola aynı değil, tekrar dene.'; continue
    }
    break
  }

  New-Item -ItemType Directory -Force $KeyDir | Out-Null
  $env:UPLOAD_KEY_PASSWORD = $password
  try {
    & $keytool -genkeypair -keystore $keystore -storetype PKCS12 -alias upload `
      -keyalg RSA -keysize 4096 -validity 10000 -dname 'CN=Amazing Story' `
      -storepass:env UPLOAD_KEY_PASSWORD -keypass:env UPLOAD_KEY_PASSWORD
    if ($LASTEXITCODE -ne 0) { throw 'keytool anahtarı oluşturamadı.' }
  } finally {
    Remove-Item Env:\UPLOAD_KEY_PASSWORD
  }

  # Backslash is the escape character in .properties files.
  $escaped = $password.Replace('\', '\\')
  $lines = @(
    "storeFile=$($keystore.Replace('\', '/'))"
    "storePassword=$escaped"
    'keyAlias=upload'
    "keyPassword=$escaped"
  )
  [System.IO.File]::WriteAllText($PropertiesFile, ($lines -join "`n") + "`n", $utf8)
  Write-Host "Anahtar oluşturuldu: $keystore"
}

if ($UploadSecrets) {
  $gh = Find-Program 'gh' "$env:ProgramFiles\GitHub CLI\gh.exe"
  [Convert]::ToBase64String([System.IO.File]::ReadAllBytes($keystore)) |
    & $gh secret set ANDROID_KEYSTORE_BASE64 --repo $Repo
  if ($LASTEXITCODE -ne 0) { throw 'Anahtar GitHub Secrets''a eklenemedi.' }
  [System.IO.File]::ReadAllText($PropertiesFile) |
    & $gh secret set ANDROID_KEY_PROPERTIES --repo $Repo
  if ($LASTEXITCODE -ne 0) { throw 'Ayarlar GitHub Secrets''a eklenemedi.' }
  Write-Host 'GitHub Secrets güncellendi.'
}

Write-Host "Şimdi $KeyDir klasörünü bilgisayar dışında güvenli bir yere de yedekle."
