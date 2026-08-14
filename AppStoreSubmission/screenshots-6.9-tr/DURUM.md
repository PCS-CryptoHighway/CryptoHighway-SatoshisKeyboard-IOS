# TR Ekran Görüntüsü Seti — 6/6 HAZIR (2026-08-15)

Cihaz: iPhone 17 Pro Max sim (1320×2868) · Debug · **TR UI**
(app_language=tr) · durum çubuğu 09:41 · EN setiyle aynı 6 kadraj.
Hesaplar: 01/02/04/05 `decision` · 03 primer (hesap-bağımsız) ·
06 `Systemize` (taze — combo kirliliği yok; foundernow rotası, 0,4 sn
aralıklı 22-kare tarama, parlak kare seçildi — trf09).

[K] istisnası: 06'daki tören metni (THE FIRST TEN THOUSAND / FOUNDER /
3,000 GOLD · KEYBOARD · TWO MASTERS) tasarım gereği EN — oyunun gerçek
TR deneyimi budur, dil karışımı sayılmaz (F3.1).

## YÜKLEME BEKLEMEDE — inceleme kilidi
2026-08-15: ASC 409 "Can't Create Screenshot Set while In Review" —
sürüm 1.2 WAITING_FOR_REVIEW'dayken görseller kilitli. İnceleme
sonuçlanınca (onay VEYA ret) tek komut:

    cd ~/Documents/CryptoHighwayIOS && set -a && . scripts/.asc-auth.env && set +a
    ASC_LOC_ID=9f9ed298-fe2a-4257-b6fe-f51373ddb5d8 \
    ASC_SHOT_DIR=$PWD/AppStoreSubmission/screenshots-6.9-tr \
    python3 scripts/asc-upload-appstore-screens.py

(ONAY sonrası yükleme yeni sürüm taslağı gerektirir — o zaman yeni
appStoreVersion yaratılıp aynı komut yeni tr-localization id ile koşulur.)
