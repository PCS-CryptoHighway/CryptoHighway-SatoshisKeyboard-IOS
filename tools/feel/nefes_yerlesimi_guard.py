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
  Y4  DEĞİŞKENLİ ANAHTAR (547 iniş D1, 2026-11-01): `screenKey:` bir dize değil
      bir ad ise (rozetin `nabizAnahtari`, sunum ⓘ'sinin `anahtar`ı) Y1'in regex'i
      onu GÖRMÜYORDU — «ekranın tek nabzı» ölçülmüyor, varsayılıyordu. Değişkenli
      çağrı yalnız kayıtlı (dosya, ad) çiftlerinde ve kayıtlı sayıda olur; LIVE
      rozetinin nabzı (`SKCanliRozeti(… nabiz: true …)`) yalnız izinli rozet
      anahtarlarıyla kurulur.
  Y5  EKRAN BAŞINA BİR SÜRÜCÜ (Train oynatıcısı; 547-b, 2026-11-01): `SK/Train/`
      altındaki bütün dosyalar tek ekrandır. Orada nabız SÜRÜCÜSÜ (dize ya da
      değişkenli `AmbientBreath`/`AmbientNabiz` · nabızlı rozet) TAM BİR tanedir —
      başlığın LIVE rozeti `train.oynatici.nabiz`. TÜKETİCİ en çok iki: o rozet +
      P01 açık tur dairesi (`AmbientNabizEsi`, AmbientGate kaydı açmaz, fazı
      sürücünün fabrikasından). İkisi AYNI periyotta: rozet `periyot:` ve eşin
      `period:` ikisi de `SKCanliRozeti.trainNabizPeriyodu` (pilot iki nabzı da
      `@keyframes nabiz 1.4s` ile sürer). Eş Train dışında kurulmaz. Eş SÜRÜCÜSÜNÜ
      izler (547-b d1, KARAR 97): `surucu:` o ekranın sürücü anahtarıdır, eşin
      kapısı `durum.atan.contains(surucu)` okur, sürücü (`AmbientNabiz`) atıp
      atmadığını deftere yazar — rozet OFFLINE/CONNECTING'de nabız kurmaz, eş de atmaz.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
SURUCU = KAYNAK / "Utils/AmbientBreath.swift"
KATMAN = KAYNAK / "Utils/AmbientNabiz.swift"   # 543-b katman kipi (sürücünün kendisi)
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
}

# Y4 · değişkenli anahtarlı sürücü çağrıları — (dosya, ad) → çağrı sayısı.
DEGISKEN_CAGRI = {
    ("SKCanliRozeti.swift", "nabizAnahtari"): 1,   # LIVE noktası (ekran başına bir rozet)
    ("SKSunumPaneli.swift", "anahtar"): 2,         # sunum ⓘ modu: arka dolgu + halka (UUID'li anahtar)
}
# LIVE rozeti nabzının izinli anahtarları (varsayılan `sk.terminal.canli`).
ROZET_VARSAYILAN = "sk.terminal.canli"
IZINLI_ROZET = {
    "sk.terminal.canli",       # Terminal kökü
    "train.oynatici.nabiz",    # Train oynatıcı başlığı — Train ekranının TEK nabzı
}
# Y5 · tek ekran sayılan ağaç ve orada beklenen tek sürücü.
EKRAN_TEK = {"CryptoHighway/SK/Train/": "train.oynatici.nabiz"}
# Y5 · eş (ikinci tüketici): yalnız bu ağaçta, en çok bir çağrı, ortak periyotla.
ES = re.compile(r"\bAmbientNabizEsi\s*\(([^()]*(?:\([^()]*\)[^()]*)*)\)")
ORTAK_PERIYOT = "SKCanliRozeti.trainNabizPeriyodu"
ES_EN_COK = 1
ES_DOSYA = KAYNAK / "Utils/AmbientNabizEsi.swift"
# 547-b d1: eş sürücüyü izler — eşin kapısı ve sürücünün defter yazımı (yorumsuz, boşluk sıkıştırılmış).
ES_IZLER = {
    ES_DOSYA: ("&& durum.atan.contains(surucu)", "@ObservedObject private var durum = AmbientNabizDurumu.ortak"),
    KATMAN: (".onChange(of: nabizAcik, initial: true) { _, a in AmbientNabizDurumu.ortak.bildir(screenKey, atiyor: a) }",
             ".onDisappear { AmbientNabizDurumu.ortak.bildir(screenKey, atiyor: false) }"),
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

# 543-b (2026-11-01): `AmbientNabiz` aynı sürücünün katman kipidir — aynı yasalarla sayılır.
SURUCU_ADI = r"(?:AmbientBreath|AmbientNabiz)"
CAGRI = re.compile(r"\b" + SURUCU_ADI + r"\s*\(\s*screenKey:\s*\"([^\"]+)\"")
DEGISKEN = re.compile(r"\b" + SURUCU_ADI + r"\s*\(\s*screenKey:\s*([A-Za-z_][\w.]*)")
HER_CAGRI = re.compile(r"\b" + SURUCU_ADI + r"\s*\(")
ROZET = re.compile(r"\bSKCanliRozeti\s*\(([^()]*(?:\([^()]*\)[^()]*)*)\)")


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
    degisken = {}
    ekran = {k: [] for k in EKRAN_TEK}
    esler = {k: [] for k in EKRAN_TEK}
    for p in dosyalar:
        if p.name in (SURUCU.name, KATMAN.name):
            continue
        kod = kodu_ayikla(p.read_text(encoding="utf-8"))
        goreli = str(p.relative_to(KOK))
        satir_no = lambda i: kod[:i].count("\n") + 1

        # ═══ Y4 · DEĞİŞKENLİ ANAHTAR ═════════════════════════════════════
        for m in DEGISKEN.finditer(kod):
            ad = m.group(1)
            degisken[(p.name, ad)] = degisken.get((p.name, ad), 0) + 1
            if (p.name, ad) not in DEGISKEN_CAGRI:
                ihlal.append("%s:%d — değişkenli anahtarla sürücü (`screenKey: %s`) kayıtlı değil: "
                             "dize anahtarı izinli kümeden ölçülür, adı ölçülemez." % (goreli, satir_no(m.start()), ad))
        for m in HER_CAGRI.finditer(kod):
            if not CAGRI.match(kod, m.start()) and not DEGISKEN.match(kod, m.start()):
                ihlal.append("%s:%d — `AmbientBreath(` anahtarı okunamıyor (screenKey: dize ya da ad değil)"
                             % (goreli, satir_no(m.start())))
        rozetler = []
        rozet_arglari = []
        for m in ROZET.finditer(kod):
            arg = m.group(1)
            if not re.search(r"\bnabiz:\s*true\b", arg):
                continue
            a = re.search(r'nabizAnahtari:\s*"([^"]+)"', arg)
            anahtar = a.group(1) if a else ROZET_VARSAYILAN
            rozetler.append((satir_no(m.start()), anahtar))
            rozet_arglari.append((satir_no(m.start()), anahtar, arg))
            if anahtar not in IZINLI_ROZET or re.search(r"nabizAnahtari:\s*[^\s\"]", arg):
                ihlal.append("%s:%d — LIVE rozeti nabzı izinli rozet anahtarıyla değil (`%s`; izinli: %s)"
                             % (goreli, satir_no(m.start()), anahtar, " · ".join(sorted(IZINLI_ROZET))))

        # ═══ Y5 · EKRAN BAŞINA BİR ═══════════════════════════════════════
        for kok in EKRAN_TEK:
            if goreli.startswith(kok):
                ekran[kok] += ["%s:%d %s" % (goreli, satir_no(m.start()), "AmbientBreath") for m in HER_CAGRI.finditer(kod)]
                ekran[kok] += ["%s:%d rozet %s" % (goreli, s_, k_) for s_, k_ in rozetler]
                for s_, k_, arg in rozet_arglari:
                    if not re.search(r"\bperiyot:\s*" + re.escape(ORTAK_PERIYOT) + r"\b", arg):
                        ihlal.append("%s:%d — Train rozeti ortak periyotta değil (`periyot: %s` yok)"
                                     % (goreli, s_, ORTAK_PERIYOT))
                for m in ES.finditer(kod):
                    esler[kok].append("%s:%d" % (goreli, satir_no(m.start())))
                    if f'surucu: "{EKRAN_TEK[kok]}"' not in m.group(1):
                        ihlal.append("%s:%d — nabız eşi ekranın sürücüsünü izlemiyor (`surucu: \"%s\"` yok)"
                                     % (goreli, satir_no(m.start()), EKRAN_TEK[kok]))
                    if not re.search(r"\bperiod:\s*" + re.escape(ORTAK_PERIYOT) + r"\b", m.group(1)):
                        ihlal.append("%s:%d — nabız eşi rozetle aynı periyotta değil (`period: %s` yok)"
                                     % (goreli, satir_no(m.start()), ORTAK_PERIYOT))
        if not any(goreli.startswith(k) for k in EKRAN_TEK) and p.name not in (KATMAN.name, ES_DOSYA.name):
            for m in ES.finditer(kod):
                ihlal.append("%s:%d — nabız eşi kayıtlı tek-sürücü ekranı dışında" % (goreli, satir_no(m.start())))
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

    for dosya, parcalar in ES_IZLER.items():
        if not dosya.is_file():
            ihlal.append("%s yok — eşin sürücüyü izlemesi ölçülemiyor" % dosya.relative_to(KOK))
            continue
        duz_kod = re.sub(r"\s+", " ", kodu_ayikla(dosya.read_text(encoding="utf-8")))
        for parca in parcalar:
            if parca not in duz_kod:
                ihlal.append("%s — eş sürücüyü izlemiyor (OFFLINE'da eş atar): `%s` yok"
                             % (dosya.relative_to(KOK), parca))
    for ciftt, n in DEGISKEN_CAGRI.items():
        if degisken.get(ciftt, 0) != n:
            ihlal.append("değişkenli sürücü %s · `%s`: %d çağrı, kayıtlı %d"
                         % (ciftt[0], ciftt[1], degisken.get(ciftt, 0), n))
    for kok, bek in EKRAN_TEK.items():
        if len(ekran[kok]) != 1 or ("rozet " + bek) not in ekran[kok][0]:
            ihlal.append("%s tek ekran: %d nabız sürücüsü (tam 1 olmalı — LIVE rozeti `%s`): %s"
                         % (kok, len(ekran[kok]), bek, " · ".join(ekran[kok]) or "yok"))
        if len(esler[kok]) > ES_EN_COK:
            ihlal.append("%s tek ekran: %d nabız eşi (en çok %d tüketici + rozet): %s"
                         % (kok, len(esler[kok]), ES_EN_COK, " · ".join(esler[kok])))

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

    print("✅ NEFES YERLEŞİMİ DOĞRU — %d sürücü izinli yüzeyde "
          "(%s) · değişkenli %d kayıtlı · Train ekranında tek sürücü (%s) + %d eş, ortak periyot · yasak yüzeylerde 0 · "
          "%d dosya tarandı (yorumlar SOYULDU)"
          % (len(bulunan), " · ".join(sorted(IZINLI)), sum(degisken.values()),
             " · ".join(EKRAN_TEK.values()), sum(len(v) for v in esler.values()), len(dosyalar)))
    return 0


sys.exit(main())
