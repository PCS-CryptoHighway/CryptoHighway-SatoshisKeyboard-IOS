#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""EŞİK ATMOSFERİ DARALMAZ — giriş zinciri tek dokuda kalır (PK-gorsel-18).

Kalem: *"Giriş zincirinin ATMOSFERİ ekran değiştirince kopuyor: kuşanmış
oyuncu ThresholdBackdrop ekranlarında DoctrineAtmosphere görüyor, StartView /
CreateAccount'ta görmüyor."*

═══ ÖLÇÜM (2026-09-09) — KALEMİN YARISI BAYAT, YARISI GERÇEK ══════════════
`View/Auth/` altında 19 dosya var; yorumlar soyularak sayıldı:

  · `ThresholdBackdrop` kullanan  : 13  (StartView · CreateAccount ×5 ·
                                        ForgotPassword ×4 · SignIn ·
                                        VerifyEmail · AvatarSelection)
  · `DoctrineAtmosphere` geçen    :  1  — ve o TEK yer `ThresholdBackdrop`in
                                        KENDİSİ. Yani atmosfer backdrop'un
                                        İÇİNDE; backdrop'u kullanan her ekran
                                        onu ZATEN alıyor.

⇒ Kalemin adıyla andığı iki ekran (StartView · CreateAccount) BUGÜN backdrop
  kullanıyor — o yarı BAYAT.

🔴 AMA BOŞLUK GERÇEK VE BAŞKA YERDE: ikisi de TAM EKRAN olan iki dosya
zincirin dışında kalıyor ve kendi DÜZ zeminini çiziyor (`Color.colorTabBar`):
      · `AuthOptions.swift`     (AN-0 — oyuncunun gördüğü İLK ekran)
      · `GuestEntryView.swift`  (misafir girişi)
Hiçbirinde muafiyet kaydı YOK (arandı). Oyuncu tarafındaki karşılığı: giriş
duvarında 13 ekran doktrin atmosferi, 2 ekran düz levha.

═══ NİYE BU KAPI BİR MANDAL, "DÜZELT" DEĞİL ══════════════════════════════
`ThresholdBackdrop` ucuz bir arka plan DEĞİL: `startBG` 2048×2048 ve
`EsikGorseli.swift`in ölçümüne göre bellekte 16 MiB ARGB; o dosya zaten
prod'da 21 MetricKit donmasının 9'unu giriş duvarında bulduğu için doğdu.
İki ekrana daha eklemek ÖLÇÜLMEMİŞ bir maliyettir ve performans tabanı
(KAPI-1) bugün ALINAMADI — prod'daki 500 örneğin 500'ü Debug/simülatör.
Ölçmeden maliyet eklemek, bu deponun adıyla reddettiği kör optimizasyonun
ters yönüdür.

⇒ Kapının bugünkü işi: KAPSAM DARALMASIN. 13 ekran backdrop'u bırakamaz ve
  atmosfer backdrop'un içinden çıkamaz. Boşluk KAYITLI; kapanışı KAPI-1'in
  ardında.

Üç yasa:
  Y1  KAPSAM: `ThresholdBackdrop` kullanan ekran sayısı tabanın ALTINA düşmez.
  Y2  TAŞIYICI: `DoctrineAtmosphere` `ThresholdBackdrop.swift` içinde KALIR —
      oradan çıkarsa 13 ekran sessizce atmosfersiz kalır.
  Y3  VAKUM: dizin okunamaz ya da dosya sayısı çökmüşse KIRMIZI.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
AUTH = KOK / "CryptoHighway/View/Auth"
BACKDROP = AUTH / "ThresholdBackdrop.swift"
TABAN_DOSYA = Path(__file__).resolve().parent / "esik_atmosferi_taban.txt"
MIN_DOSYA = 12


def kodu_ayikla(metin: str) -> str:
    """Yorum ve dizeler BOŞLUKLA değiştirilir — satır sayısı korunur.

    Bu dosyanın kendi başlığı `ThresholdBackdrop` ve `DoctrineAtmosphere`
    sözcüklerini taşıyor; yorumu koda saymak kuralı anlatan cümleyi ihlal
    sanmaktır ([[feedback_yorum_kodu_taklit_eder]]).
    """
    metin = re.sub(r"/\*.*?\*/", lambda m: " " * len(m.group(0)), metin, flags=re.S)
    metin = re.sub(r"//[^\n]*", lambda m: " " * len(m.group(0)), metin)
    metin = re.sub(r'"(?:[^"\\\n]|\\.)*"', lambda m: " " * len(m.group(0)), metin)
    return metin


def taban_oku():
    if not TABAN_DOSYA.exists():
        return None
    for satir in TABAN_DOSYA.read_text(encoding="utf-8").splitlines():
        s = satir.strip()
        if s and not s.startswith("#"):
            try:
                return int(s.split()[0])
            except ValueError:
                return None
    return None


def main() -> int:
    # ═══ Y3 · VAKUM ══════════════════════════════════════════════════════
    if not AUTH.is_dir():
        print("🔴 VAKUM: %s yok — kapı ÖLÇEMEZ." % AUTH)
        return 2
    dosyalar = sorted(AUTH.rglob("*.swift"))
    if len(dosyalar) < MIN_DOSYA:
        print("🔴 VAKUM: giriş zincirinde yalnız %d .swift var (beklenen ≥%d) "
              "— ağaç budanmış olabilir; 'ihlal yok' burada iyi haber DEĞİL."
              % (len(dosyalar), MIN_DOSYA))
        return 2
    if not BACKDROP.exists():
        print("🔴 VAKUM: `ThresholdBackdrop.swift` yok — atmosferin taşıyıcısı "
              "kayıp; bu bir 'ihlal yok' hâli DEĞİLDİR.")
        return 2

    kullanan = []
    for p in dosyalar:
        if p.name == BACKDROP.name:
            continue
        if "ThresholdBackdrop" in kodu_ayikla(p.read_text(encoding="utf-8")):
            kullanan.append(p.relative_to(AUTH))

    # ═══ Y2 · TAŞIYICI ═══════════════════════════════════════════════════
    if "DoctrineAtmosphere" not in kodu_ayikla(BACKDROP.read_text(encoding="utf-8")):
        print("🔴 ATMOSFER TAŞIYICIDAN ÇIKMIŞ — `ThresholdBackdrop.swift` artık "
              "`DoctrineAtmosphere` çağırmıyor.")
        print("   Sonucu tek cümle: backdrop'u kullanan %d ekran atmosferi "
              "SESSİZCE kaybeder — hiçbiri kendi başına çağırmıyor."
              % len(kullanan))
        return 1

    taban = taban_oku()
    if taban is None:
        print("🔴 TABAN YOK — `%s` kurulmadan bu kapı bir MANDAL değildir."
              % TABAN_DOSYA.name)
        return 1

    # ═══ Y1 · KAPSAM ═════════════════════════════════════════════════════
    if len(kullanan) < taban:
        print("🔴 EŞİK ATMOSFERİ DARALDI — %d < taban %d" % (len(kullanan), taban))
        print("   Backdrop'u bırakan ekran, giriş duvarında düz bir levhaya "
              "döner; oyuncu aynı zincirde İKİ ayrı dokuda gezinir.")
        print("   Bugün kullanan: " + " · ".join(str(x) for x in kullanan))
        return 1

    if len(kullanan) > taban:
        print("⚠ TABAN YÜKSELTİLEBİLİR: %d > taban %d — `%s` güncellenmeli "
              "(kapsam büyüdü, mandal onu kilitlemeli)."
              % (len(kullanan), taban, TABAN_DOSYA.name))
        return 1

    print("✅ EŞİK ATMOSFERİ TUTUYOR — %d ekran `ThresholdBackdrop` kullanıyor "
          "(= taban %d) · atmosfer taşıyıcının İÇİNDE · %d dosya tarandı "
          "(yorum ve dizeler SOYULDU)" % (len(kullanan), taban, len(dosyalar)))
    return 0


sys.exit(main())
