# CryptoHighway - Satoshi's Keyboard · **IOS** (2.0 hattı)

Bu repo `PCS-CryptoHighway/CryptoHighwayIOS`un tam kopyasıdır (geçmişiyle).
1.3'ü çıkaran eski repo `eski` remote'unda durur ve **yazılmaz**.

| | |
|---|---|
| Çalışma dalı | `sk` (tabanı `inis/gorsel-1`) |
| Sürüm | MARKETING_VERSION **2.0** · CURRENT_PROJECT_VERSION **2001** |
| Bundle ID | `com.pcs.cryptohighway` (değişmez) |
| API tabanı | `SK_API_BASE` derleme ayarı → Info.plist `SKAPIBase` → `APIConfig.adres` (`URL?`). Kodda üretim adresi **yok** (hiçbir yapılandırmada); boş = OFFLINE. TestFlight kapısı izin listesi: yalnız özel ağ IP'si (`scripts/api-kapisi.sh`). |
| Xcode | Her `xcodebuild`/`xcrun` **`DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`** ile koşar; `xcode-select` sistem genelinde değiştirilmez. |
| Paket pinleri | `CryptoHighway.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved` **git'te izlenir** (X179): gemideki pinler budur. Build sonrası `git diff --quiet -- <dosya>` temiz kalmalı; Xcode yeniden çözdüyse `git checkout -- <dosya>` (üreteç koşulmaz). Arşiv `-disableAutomaticPackageResolution` ile (`scripts/testflight.sh` kapı P). Sürüm yükseltme ayrı, bilinçli dilim: dosya + `python3 tools/lisans/uret.py` + TF notu. |
| Kancalar | `bash tools/hooks/install.sh` — `pre-push` nöbetleri koşar. |
| Nöbetler | `bash tools/nobetler.sh` (362 nöbet). Sunucu deposunu bulmak için önce `bash tools/ortak/sunucu_koprusu.sh`. Sunucu dalıyla paralel yürüyen dalda (ör. `sk-kaynak` ↔ `../Server-kaynak`) nöbet ve push `SK_SUNUCU_WORKTREE=<kardeş klasör>` ile koşar; köprünün `--yol` kipi çözer, symlink'lere dokunmaz. |

**Eski 1.3 defterleri** `Arsiv/` altındadır (`CLAUDE-1.3.md`, `DURUM-1.3.md`);
hiçbiri silinmedi.

## Protokol — her oturum buradan başlar

1. **İlk iş:** bu dosyayı ve yanındaki `DURUM.md`yi oku. Ana koşu defteri
   `~/.claude/plans/humming-yawning-moon.md` §0'dadır (0.5 yürütme listesi,
   0.6 DURUM imleci); ilk `[ ]` madde alınır, öncesi yeniden yapılmaz.
2. **Arşiv bütünüyle açılmaz.** `humming-yawning-moon-arsiv.md` yalnız o
   maddenin gerektirdiği başlık kadar okunur (grep).
3. **Kesinti kuralı:** her alt adım commit + DURUM satırıyla kapanır. İmleç
   güncel değilse adım bitmiş sayılmaz. Yeni oturum `git status` + DURUM ile
   kaldığı yerden devam eder.
4. **(Reader) maddeleri** kullanıcınındır: iste, beklerken bağımsız maddeye geç.
5. **Kilitli klasörlere yazılmaz:** `~/Desktop/sk-prototype`, `~/Desktop/ch-repos/*`.
   Salt okunur referanstır.
6. **Kimlik girilmez.** PAT, şifre, anahtar değeri istenmez ve yazılmaz.
   Commit kimliği nötr: `sk-proto <sk-proto@users.noreply.github.com>`,
   mesajlar İngilizce, sonunda `Co-Authored-By: Claude …`. Commit öncesi
   **kişisel ad taraması** yapılır (kullanıcının ad ve soyad sözcükleri,
   büyük/küçük harf duyarsız); isabet varsa commit atılmaz. Adlar buraya
   yazılmaz — kuralın kendisi taramayı kırmızıya düşürmesin.
7. **Öneri ≠ KARAR.** Reader "ilerle" demeden o parçanın ürün kodu yazılmaz.

## Değişmez kurallar

- **Eksiltme yasak.** Resmi CH'de ve local SK'da olan her şey 2.0'da vardır;
  rayda olmayan çekmecededir. Hiçbir ekran, kart, tören silinmez.
- **Her şey gerçek.** Sahte oyuncu, uydurma sayı, kayıt oynatma yok. Fiyat
  yalnız canlı; bağlantı yoksa **OFFLINE** dürüstçe gösterilir.
- **Koruma kuralı.** App Store'daki 1.3'ün çıktığı **eski repolar ve üretim
  sunucusu/veritabanı inşaat boyunca yazılmaz.** Bu repo onların kopyasıdır;
  `eski` remote'unun push URL'si `no_push`tur ve öyle kalır. Telefonda test =
  TestFlight, aynı kanal, 2.0 treni, build numaraları **2001'den** başlar.
  Üretime yalnız M9'da, kapalı doğan `SK_*` bayraklarıyla.
- **Eski ajanın anatomi ve yerleşim belgeleri tasarım girdisi değildir.**
  2.0'ın anatomisinin tek kaynağı `~/.claude/plans/humming-yawning-moon.md`
  §0.3 ve M0 taslaklarıdır. 1.3'ün planlama belgeleri (`YERLESIM-TABLOSU.md`,
  `anatomi-tuvali/SPEC.md` gibi) aranmaz, kopyalanmaz, girdi sayılmaz; eski
  düzen yalnız **Classic kabuğunda, koddaki hâliyle** yaşar.
- **Ölçülemeyen şey "ölçülemedi" yazılır.** "İhlal yok" ile "bakamadım" aynı
  şekle sahip olamaz. Yeşil geçmeyen nöbet, veri eksikse de yeşil sayılmaz.
- **"Ucuz durmayacak."** 120 Hz kapısı (min fps ≥ 110, hitch ≤ 5 ms/s).

## Dil ve rapor

Türkçe, teknik terimler İngilizce. Rapor kısa: ne yapıldı, kanıt, sıradaki
madde. Geçiştirme yok.
