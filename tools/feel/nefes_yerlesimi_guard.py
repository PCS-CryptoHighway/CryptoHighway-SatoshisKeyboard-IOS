#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""AMBIENT NEFES NEREDE DURUR — üç kalemin doktrini mekanizmaya çevrildi.
(indeks:26.20 · 26.21 · 26.22)

`Utils/AmbientBreath.swift` ambient nefesin TEK sürücüsü ve başlığı üç soruyu
birden cevaplıyor — üç indeks kalemi tam olarak bu üç satırdır:

  26.20  NEREDE VAR (yalnız 3 — tasarım kararı): LFA idle dōjō (mevcut nefes
         KAPILANDI, sürücü eklenmedi) · çekmece avatar halkası (yalnız
         açıkken) · Activity hero.
  26.21  NEREDE YASAK: top nav · tab bar · sheet'ler · scroll satırı ·
         LFA tap zone.
  26.22  NEREDE BİLEREK YOK: Terminal/Pro/Settings/Leaderboard — canlılıkları
         GERÇEK VERİDEN gelir; dekoratif nefes orada DÜRÜST ihlalidir.

🔴 ÜÇÜ DE UYGULANMIŞTI AMA HİÇBİRİ ÖLÇÜLMÜYORDU (2026-09-09). Doktrin bir
YORUMDA yaşıyordu; `AmbientBreath`in DEBUG assert'i yalnız "aynı ekranda İKİ
sürücü" hâlini yakalar — YASAK bir yüzeye TEK sürücü koymayı yakalamaz.
Hatırlamak bir mekanizma değildir ([[feedback_hatirlamak_mekanizma_degil]]).

⚠ 26.22'nin gerekçesi bu kapının en değerli cümlesidir ve korunur: Terminal ·
Pro · Settings · Leaderboard'ın canlılığı GERÇEK VERİDEN gelir. Oraya
dekoratif nefes koymak "hareket var → bir şey oluyor" yanılsaması üretir ve
bu, sahte kıtlık ile aynı sınıftan bir dürüstlük ihlalidir.

Üç yasa:
  Y1  İZİNLİ KÜME: her sürücü çağrısının `screenKey`i izinli kümededir.
  Y2  YASAK YÜZEY: yasak dosyalarda sürücü ÇAĞRISI yoktur (yorumda anılmak
      SAYILMAZ — bu depo yasaklarını yorumda yazar).
  Y3  VAKUM: sürücü dosyası yok, izinli küme boş ya da ağaç budanmışsa KIRMIZI.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
SURUCU = KAYNAK / "Utils/AmbientBreath.swift"
MIN_DOSYA = 400

# İzinli yüzeyler — `screenKey` değerleriyle. Üçüncü yüzey (LFA idle dōjō)
# sürücüyü KULLANMAZ: mevcut nefesi kapılandı, sürücü eklenmedi (dosyanın
# kendi kaydı). O yüzden burada İKİ anahtar vardır ve bu bir eksik değil,
# yazılı bir karardır.
IZINLI = {
    "sideMenu.avatarRing",   # çekmece avatar halkası — yalnız açıkken
    "activity.heroRing",     # Activity hero
    # M2 · I3-i (2026-09-28, M2-MIMARI-NOTU §6 "tek AmbientBreath(screenKey:)"):
    # klavye MALZEMESİNİN nefesi (Primal kalp atışı · PAL köz titremesi —
    # prototip `keyboard.css`). Terminal yuvası BİLEREK yok (26.22).
    "sk.klavye.envanter",    # Inventory (kart · raf · ItemStage)
    "sk.klavye.ors",         # Quantum Reforge
    "sk.klavye.karne",       # DEBUG karne kancası `-skKlavyeKademe`
    # Brif 547 (R3 I5 · R3-PLAN 1.1, orkestra 938ef051): P01 açık turun izi — pilot P01-T024:27 `.dots i.o` nabız
    # 1,4 s (pilot bağlar). Dekor değil SİNYAL: yalnız süren tur varken ve ekranda tek daire (`sk_p01_sunum_547_guard`
    # tek sürücü yasası); kapılar sürücünün (Reduce Motion · Düşük Güç · önde · ekranda). `SKCanliRozeti` LIVE nabzının emsali.
    "train.p01.iz.nabiz",
}

# Yasak yüzeyler — dosya adıyla. Doktrin "top nav · tab bar · sheet'ler ·
# scroll satırı · LFA tap zone" diyor; ölçülebilir çapası bu dosyalardır.
YASAK_DOSYA = {
    "TopNavigatorBar.swift",   # top nav
    "CustomTabBar.swift",      # tab bar
    "MainTabView.swift",       # tab bar kökü
    "LFAPlayView.swift",       # LFA tap zone
}
# Sheet ailesi klasörle yakalanır (tek tek dosya listelemek bayatlar).
YASAK_KLASOR = ("NewComponents/Sheets",)

CAGRI = re.compile(r"\bAmbientBreath\s*\(\s*screenKey:\s*\"([^\"]+)\"")


def kodu_ayikla(metin: str) -> str:
    """Yorum ve dizeler BOŞLUKLA — satır sayısı korunur.

    ⚠ Dize soyma burada TEHLİKELİ olurdu: `screenKey:` bir DİZE argümanıdır.
    Bu yüzden yalnız YORUMLAR soyulur; dizeler korunur. Sınır yazılıyor,
    gizlenmiyor ([[feedback_yorum_kodu_taklit_eder]]).
    """
    metin = re.sub(r"/\*.*?\*/", lambda m: " " * len(m.group(0)), metin, flags=re.S)
    metin = re.sub(r"//[^\n]*", lambda m: " " * len(m.group(0)), metin)
    return metin


def main() -> int:
    # ═══ Y3 · VAKUM ══════════════════════════════════════════════════════
    if not SURUCU.exists():
        print("🔴 VAKUM: `AmbientBreath.swift` yok — nefesin TEK sürücüsü "
              "kayıp; bu bir 'ihlal yok' hâli DEĞİLDİR.")
        return 2
    if not IZINLI or not YASAK_DOSYA:
        print("🔴 VAKUM: kural kümesi boşalmış — bu nöbet ÖLÇMÜYOR.")
        return 2
    dosyalar = sorted(KAYNAK.rglob("*.swift"))
    if len(dosyalar) < MIN_DOSYA:
        print("🔴 VAKUM: yalnız %d .swift tarandı (beklenen ≥%d) — kök yanlış."
              % (len(dosyalar), MIN_DOSYA))
        return 2

    ihlal, bulunan = [], []
    for p in dosyalar:
        if p.name == SURUCU.name:
            continue
        kod = kodu_ayikla(p.read_text(encoding="utf-8"))
        goreli = str(p.relative_to(KOK))
        for m in CAGRI.finditer(kod):
            anahtar = m.group(1)
            satir = kod[:m.start()].count("\n") + 1
            bulunan.append((goreli, satir, anahtar))

            # ═══ Y2 · YASAK YÜZEY ════════════════════════════════════════
            yasak = p.name in YASAK_DOSYA or any(k in goreli for k in YASAK_KLASOR)
            if yasak:
                ihlal.append(
                    "%s:%d — YASAK yüzeyde ambient nefes sürücüsü "
                    "(`%s`). Doktrin: top nav · tab bar · sheet'ler · scroll "
                    "satırı · LFA tap zone. Bu yüzeyler ya her karede "
                    "görünür ya dokunuş taşır; oraya sürekli hareket koymak "
                    "hem pil hem dikkat vergisidir."
                    % (goreli, satir, anahtar))
                continue

            # ═══ Y1 · İZİNLİ KÜME ════════════════════════════════════════
            if anahtar not in IZINLI:
                ihlal.append(
                    "%s:%d — `screenKey: \"%s\"` izinli kümede DEĞİL "
                    "(izinli: %s). Nefes 'yalnız 3 yüzey' bir TASARIM "
                    "KARARIDIR; dördüncü yüzey sessizce doğarsa dağınıklık "
                    "geri gelir — sürücünün var oluş sebebi buydu."
                    % (goreli, satir, anahtar, " · ".join(sorted(IZINLI))))

    if ihlal:
        print("🔴 NEFES YERLEŞİMİ KAYMIŞ — %d kusur" % len(ihlal))
        for i in ihlal:
            print("  ✕ " + i)
        return 1

    if len(bulunan) != len(IZINLI):
        print("🔴 NEFES SÜRÜCÜSÜ SAYISI DEĞİŞTİ — %d çağrı, izinli %d"
              % (len(bulunan), len(IZINLI)))
        for yol, satir, anahtar in bulunan:
            print("     · %s:%d  %s" % (yol, satir, anahtar))
        print("   Eksilme de bir kusurdur: bir yüzey nefesi KAYBETTİYSE "
              "'dünya açık' kanıtı orada susmuştur.")
        return 1

    print("✅ NEFES YERLEŞİMİ DOĞRU — %d sürücü, ikisi de izinli yüzeyde "
          "(%s) · yasak yüzeylerde 0 · %d dosya tarandı (yorumlar SOYULDU)"
          % (len(bulunan), " · ".join(sorted(IZINLI)), len(dosyalar)))
    return 0


sys.exit(main())
