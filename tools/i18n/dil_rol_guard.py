#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""DİL-ROL NÖBETİ — TF 2009 kalanları (dil-rol dilimi, 2026-10-06).

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
TF 2009 elle denemesi (`IOS-tf2009/karne/tf2009/RAPOR.md` K5…K12) TR oyuncunun
İngilizce okuduğu yerleri ve aynı rolün iki biçimde basıldığı yerleri buldu.
Düzeltmeler bu nöbetle sabitlenir: eski literal geri gelirse ya da tek kapı
atlanırsa kırmızı.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  L1 · ESKİ LİTERAL YOK — yorumsuz Swift'te K5/K9 literalleri (başarım kartı
       başlığı + alt satırı, günlük ödül/operasyon/Order başlıkları, profil
       Showcase/Statistics, "SHOWCASE SET", oran satırının "· sim" eki).
  L2 · TR ANAHTARI VAR VE TÜRKÇE — dilimin anahtarları iki tabloda; TR değeri
       EN'e eşit değil (özel ad satırları hariç); bildirim konusu MarketPlace
       TR'de "MarketPlace" değil; ayarlar alt satırı TR push başlığını anar.
  G1 · GİRDİ AYRACI (K7) — uygulamanın girdi alanına yazdığı sayı tek kapıdan
       (`SKTerminalDurumu.girdiMetni`, ondalık `dil.ondalik`); SK Terminal'de
       `…Metni = String(format:` ve ajanın `Self.sayiMetni` ön dolumu YOK.
  S1 · SERİ TEK BİÇİM (K10) — `SKUstBarOzeti.seri` `Int?`; açılış tazelemesi
       seriyi de okur; okunmamış seri DAY ONE basmaz.
  P1 · GÖRÜNEN AD (K12) — Ayarlar profil başlığı `gorunenAd`dan.
  O1 · ORAN (K9) — oran satırı `oranMetni`nden: son fiyat > 0 değilse
       `terminal.price.none`; künye yumuşak para değilse kota birimi.
  Z1 · GEÇEN SÜRE (düzeltme turu 2) — "ne kadar önce" tek kapıdan
       (`SKGecenSure.kisa`, TR sn · dk · sa — KARAR 58 d); dört eski
       biçimleyici ona devreder; Swift'te "just now" / "Nm ago" literali yok.
       Blok 383 (KARAR 97 · onay 80 §D): saat sınırsız, gün kademesi YOK —
       kapıda «gün» / "d" dönüşü 🔴 (RN · web · prototip üç kademe; sınır
       tablosu `yas_parite_383_guard`).
  Z2 · ZEROLAW DİLİ — durum sözü (DAY ONE · NOT YET · UNSEALED · UNMARKED ·
       UNMEASURED · UNKNOWN · TO N) seçili dilde (KARAR 58 b, 61 a); başka
       dosyada sabit "DAY ONE"/"NOT YET" literali yok.
  K64 · STREAK (KARAR 64) — EN değeri "streak" diyen her TR satırı (Localizable
       + DayLedger · ParallelLanes · WhatRemains · Hunt) "Streak" taşır ve
       "seri" kökünü taşımaz (CHAINS "series" ayrı rol, EN'i streak demez);
       Sefer slot/yol şartı TR "Streak'in …" (sayaç currentStreak).
  K65 · DAILY OPERATION (KARAR 65) — sk.* aynası dışında EN "Daily Challenge" /
       "Daily Ops" / "DAILY OPS" yok; TR "Günlük Görev" (tekil), "günlük meydan",
       "Günlük Operasyon Tamamlandı" yok; görev şeridi EN DAILY QUESTS.
  U1 · OYUN PARASININ ADI (h.34, orkestra 10-07) — görünen Swift literalinde
       "<sayı> USD", "USD /", "/ USD" ve `ek: "USD"` yok; eşya pazarı başlığı ve
       Kervan/kur hücresi birimi `P1XSymbol.birimAdi` (virtual $ / sanal $).
       Gerçek kripto sembolü işlemleri (`replacingOccurrences`, `hasSuffix`,
       "BTCUSD") bu yasanın dışında.
VAKUM: dosya yoksa ya da tablo boşsa YEŞİL DEMEZ (2).
Mutasyon: `python3 tools/i18n/dil_rol_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
LOC = UYG / "Localization"
SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)

ESKI_LITERAL = {
    '"◇  ACHIEVEMENT UNLOCKED  ◇"': "başarım kartı başlığı (K5)",
    '"Every milestone is the next chain link."': "başarım kartı alt satırı (K5)",
    '"The chain continues."': "başarım kartı alt satırı (K5)",
    '"◇  FIRST DAILY CLAIM  ◇"': "günlük ödül başlığı (K5 rolü)",
    '"◇  DAILY OPERATION COMPLETE  ◇"': "günlük operasyon başlığı (K5 rolü)",
    '— DAILY OPS  ◇"': "günlük operasyon başlığı (K5 rolü)",
    '"◇  DAILY OPS CLEARED  ◇"': "günlük operasyon başlığı (K5 rolü)",
    'RISE  ◇"': "Order zafer başlığı (K5 rolü)",
    'itemTitle: "Showcase"': "Keyboard profili satırı (K5)",
    'itemTitle: "Statistics"': "Keyboard profili satırı (K5)",
    'Text("SHOWCASE")': "Vitrin başlığı (K5)",
    'Text("STATISTICS")': "İstatistik başlığı (K5)",
    'heroText: "SHOWCASE SET"': "vitrin kutlaması (K5)",
    ' · sim"': "oran satırı prototip eki (K9, KARAR 24)",
    ' RELIC\\(': "set köprüsü tören satırı sabit EN (KARAR 65 eki)",
    ' TRIALS PASSED"': "Activity kahraman kartı sınav sayacı sabit EN",
    ' : "DAY"': "iki parçalı DAY ONE sabit EN (ZeroLaw.dayOneParcalari okunmalı)",
    # SK-m1c kabul turu 59799879 (K6 · I-K6-7): TR ekranda EN etiket + yüzde biçimi.
    # #516: f6f4eef90 (X269) çizgiye `olcegeGirer:` ekledi → `baslik: "ENTRY")` deseni kör kalmıştı; kapanış ayracı düştü.
    'baslik: "ENTRY"': "grafik giriş çizgisi sabit EN (TR GİRİŞ; TP/SL/TRAIL KARAR 58 c ile iki dilde aynı)",
    'baslik: "LIQ"': "grafik likidasyon çizgisi sabit EN (TR LİK)",
    '+ " / h"': "saat başı birimi sabit EN (KARAR 58 d: TR sa)",
    'label: "PROGRESS")': "Günlük Operasyon çerçevesi sabit EN",
    'label: "TIMER")': "Günlük Operasyon çerçevesi sabit EN",
    '"%\\(asset.percentage)"': "Signal dağılımı iki dilde %55.0 (KARAR 52 i: EN 55% · TR %55)",
    '"\\(Int(oran * 100))%"': "terminal yüzde çipi % sonda (TR %10)",
    'title: "+%': "fiyat çipi iki dilde +%5 (EN +5%)",
    '?? "75%"': "numpad yüzde çipi % sonda (TR %75)",
    '?? "50%"': "numpad yüzde çipi % sonda (TR %50)",
    'llocation))%"': "Signal dağılım sayfası % sonda (TR %55)",
    'ntensity * 100).rounded()))%"': "grafik ayarı yüzde çipi % sonda (TR %80)",
    'renderScale * 100).rounded()))%"': "grafik ayarı yüzde çipi % sonda (TR %80)",
    'effectiveChance.rounded()))%"': "Reforge şans satırı % sonda (TR %75)",
    '(75, "75%")': "grafik ayarı ölçek çipi % sonda (TR %75)",
    'Text("+50%")': "Reforge eşit seviye çipi iki dilde +50% (TR +%50)",
    'format: "Base %.0f%%"': "Reforge taban şansı sabit EN + % sonda (TR Taban %50)",
    '?? "Current Market")': "Signal piyasa başlığı yedeği sabit EN",
    '?? "No Trend")': "Signal trend yedeği veri yokken uydurulmuş durum",
}

# (anahtar, TR=EN serbest mi) — serbest: özel ad (Laser Focus Again).
ANAHTARLAR = {
    "ach.cer.header": False, "ach.tagline.chain": False, "ach.tagline.attempt": False,
    "ach.tagline.tryAgain": False, "ach.tagline.milestone": False, "ach.tagline.accumulate": False,
    "ach.tagline.lfa": True, "daily.cer.header.first": False, "daily.cer.header": False,
    "quest.cer.header.worn": False, "quest.cer.header": False, "quest.cer.voice.bushido": False,
    "quest.cer.voice.tempest": False, "quest.cer.voice.tetsu": False, "quest.cer.voice.none": False,
    "orders.win.header": False, "profile.item.showcase": False, "profile.item.statistics": False,
    "profile.header.showcase": False, "profile.header.statistics": False, "showcase.set.hero": False,
    "terminal.price.none": False,
    "daily.ch.frame.progress": False, "daily.ch.frame.timer": False, "signal.horizon.long": False,
    "terminal.perHour": False, "signal.currentMarket": False,
}


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def tablo(dil: str) -> dict[str, str]:
    p = LOC / f"{dil}.lproj/Localizable.strings"
    return dict(SATIR.findall(p.read_text(encoding="utf-8"))) if p.is_file() else {}


def govde(t: str, imza: str) -> str:
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        d += t[k] == "{"
        d -= t[k] == "}"
        if d == 0:
            return t[j:k + 1]
    return ""


def oku(goreli: str) -> str:
    p = UYG / goreli
    return yorumsuz(p.read_text(encoding="utf-8")) if p.is_file() else ""


def main() -> int:
    kirmizi: list[str] = []
    dosyalar = sorted(UYG.rglob("*.swift"))
    en, tr = tablo("en"), tablo("tr")
    if len(dosyalar) < 500 or len(en) < 1000 or len(tr) < 1000:
        print(f"🔴 VAKUM: {len(dosyalar)} Swift · EN {len(en)} · TR {len(tr)} satır")
        return 2

    # L1
    for p in dosyalar:
        kod = yorumsuz(p.read_text(encoding="utf-8"))
        for lit, ne in ESKI_LITERAL.items():
            if lit in kod:
                kirmizi.append(f"L1 ESKİ LİTERAL: {p.relative_to(UYG)} `{lit}` — {ne}")

    # L2
    for k, serbest in ANAHTARLAR.items():
        if k not in en or k not in tr:
            kirmizi.append(f"L2 ANAHTAR: `{k}` EN/TR tablosunda yok")
        elif not serbest and en[k] == tr[k]:
            kirmizi.append(f"L2 TR İNGİLİZCE: `{k}` TR = EN «{tr[k]}»")
    for k in ("MarketPlace", "settings.notif.topic.marketplace"):
        if tr.get(k) == "MarketPlace":
            kirmizi.append(f"L2 TR İNGİLİZCE: `{k}` TR «MarketPlace» (bildirim konusu)")
    if "Your Daily Return" in tr.get("settings.notif.dailyReturn.sub", ""):
        kirmizi.append("L2 TR İNGİLİZCE: ayarlar alt satırı EN push başlığını anıyor (TR push «push.daily.title»)")
    elif tr.get("push.daily.title", "§") not in tr.get("settings.notif.dailyReturn.sub", ""):
        kirmizi.append("L2 ANMA: ayarlar alt satırı TR push başlığını (`push.daily.title`) birebir anmıyor")

    # G1
    durum = oku("SK/Terminal/SKTerminalDurumu.swift")
    gm = govde(durum, "static func girdiMetni(")
    if not gm or "dil.ondalik" not in gm:
        kirmizi.append("G1 GİRDİ: `SKTerminalDurumu.girdiMetni` yok ya da ayracı dilden almıyor")
    for p in sorted((UYG / "SK").rglob("*.swift")):
        kod = yorumsuz(p.read_text(encoding="utf-8"))
        for no, s in enumerate(kod.splitlines(), 1):
            if re.search(r"\b\w*Metni\s*=\s*String\(format:", s) and "girdiMetni" not in s and "let " not in s:
                kirmizi.append(f"G1 GİRDİ: {p.relative_to(UYG)}:{no} girdi alanına sabit noktalı sayı")
            if re.search(r"\.\w+Metni\s*=\s*Self\.sayiMetni\(", s):
                kirmizi.append(f"G1 GİRDİ: {p.relative_to(UYG)}:{no} ön dolum `girdiMetni`nden değil")
    if "girdiMetni(" not in govde(oku("SK/Terminal/SKPozisyonPaneli.swift"), "private static func sayiMetni("):
        kirmizi.append("G1 GİRDİ: açık kartın TP/SL ön dolumu `girdiMetni`nden değil")
    if "SKTerminalDurumu.girdiMetni(" not in oku("SK/Terminal/SKEmirPaneli.swift"):
        kirmizi.append("G1 GİRDİ: % çipi `girdiMetni`nden yazmıyor")

    # S1
    ust = oku("SK/Kabuk/SKUstBar.swift")
    if not re.search(r"var\s+seri\s*:\s*Int\?", ust):
        kirmizi.append("S1 SERİ: `SKUstBarOzeti.seri` `Int?` değil — okunmamış seri 0 sayılır (DAY ONE uydurur)")
    ac = ust[ust.find("acilistaTazelenir()"):][:400]
    if "fetchSignalProgress()" not in ac:
        kirmizi.append("S1 SERİ: açılış tazelemesi seriyi okumuyor (çip ilk Signal ziyaretine dek DAY ONE)")
    bosluksuz = re.sub(r"\s+", "", ust)
    if "ifletseri=depo.ozet.seri,seri>0{" not in bosluksuz or "elseifdepo.ozet.seri==0{" not in bosluksuz:
        kirmizi.append("S1 SERİ: çip okunmamış seriyi (nil) DAY ONE'dan ayırmıyor")

    # P1
    if "user?.gorunenAd" not in oku("View/Main/Settings/Settings.swift"):
        kirmizi.append("P1 AD: Ayarlar profil başlığı `gorunenAd` okumuyor (ad yoksa «—»)")
    if "username" not in govde(oku("Model/AppUser.swift"), "var gorunenAd: String"):
        kirmizi.append("P1 AD: `gorunenAd` kullanıcı adına düşmüyor")

    # O1
    bilgi = oku("NewComponents/Terminal/TerminalCashCardInfo.swift")
    om = govde(bilgi, "private var oranMetni: String")
    if not om or "v > 0" not in om or "terminal.price.none" not in om or "Text(oranMetni)" not in bilgi:
        kirmizi.append("O1 ORAN: oran satırı sıfır/yok fiyatı «Henüz fiyat yok» diye ayırmıyor")
    if not re.search(r'if\s+kotaDolar\s*\{\s*Text\(AppLocale\.t\("sim\.badge"\)\)\s*\}\s*else\s*\{\s*Text\(quoteUnit',
                     oku("NewComponents/Terminal/TerminalValueCard.swift")):
        kirmizi.append("O1 ORAN: tutar künyesi Gold ödemesinde de SANAL $ diyor")

    # Z1
    gs = oku("SK/Cekirdek/SKGecenSure.swift")
    if not all(b in gs for b in (' sn"', ' dk"', ' sa ')):
        kirmizi.append("Z1 SÜRE: `SKGecenSure` TR birimlerini (sn · dk · sa) taşımıyor")
    gs_kod = yorumsuz(gs)
    if "gün" in gs_kod or re.search(r'\)d"', gs_kod) or "/ 24" in gs_kod:
        kirmizi.append("Z1 SÜRE: `SKGecenSure` gün kademesi taşıyor — yaş saat + dakika yazılır, «1 gün» 23 sa 59 dk gizler (Blok 383, KARAR 97)")
    for goreli, imza in (("SK/Bilesen/SKPiyasaBicim.swift", "static func once(_ sn: TimeInterval)"),
                         ("SK/Terminal/SKAkisPaneli.swift", "static func once(_ s: String"),
                         ("SK/MergeFall/SKMergeFallOyunu.swift", "static func once(_ an: Date?"),
                         ("NewComponents/Common/TopNavigatorBar.swift", "private func syncedAgo()")):
        if "SKGecenSure.kisa(" not in govde(oku(goreli), imza):
            kirmizi.append(f"Z1 SÜRE: {goreli} `{imza}` tek kapıya devretmiyor")
    for p in dosyalar:
        kod = yorumsuz(p.read_text(encoding="utf-8"))
        for no, s in enumerate(kod.splitlines(), 1):
            for lit in re.findall(r'"((?:[^"\\]|\\.)*)"', s):
                if re.search(r"\bjust now\b|\)[mhds] ago\b", lit):
                    kirmizi.append(f"Z1 SÜRE: {p.relative_to(UYG)}:{no} sabit EN göreli zaman «{lit}»")

    # Z2
    zl = oku("Extensions&Enums/ZeroLaw.swift")
    for ad, tr_ in (("dayOne", "İLK GÜN"), ("notYet", "HENÜZ DEĞİL"), ("unsealed", "MÜHÜRSÜZ"),
                    ("unmarked", "İŞARETSİZ"), ("unmeasured", "ÖLÇÜLMEDİ"), ("unknown", "BİLİNMİYOR")):
        if not re.search(rf'static var {ad}: String \{{ dil\("[^"]+", "{tr_}"\) \}}', zl):
            kirmizi.append(f"Z2 ZEROLAW: `{ad}` seçili dilde değil (TR «{tr_}»)")
    if "AppLocale.paraDili == .tr" not in govde(zl, "private static func dil("):
        kirmizi.append("Z2 ZEROLAW: `dil` yardımcısı seçili dili okumuyor")
    for p in dosyalar:
        # `*Metin.swift` = EN yedek tablosu (anahtar → EN değer; TR değeri .strings'te).
        if p.name == "ZeroLaw.swift" or p.name.endswith("Metin.swift"):
            continue
        kod = yorumsuz(p.read_text(encoding="utf-8"))
        for no, s in enumerate(kod.splitlines(), 1):
            for lit in re.findall(r'"((?:[^"\\]|\\.)*)"', s):
                if re.match(r"^(DAY ONE|NOT YET)\b", lit):
                    kirmizi.append(f"Z2 ZEROLAW: {p.relative_to(UYG)}:{no} sabit «{lit[:40]}» — `ZeroLaw` okunmalı")

    # K64
    k64 = 0
    for ad in ("Localizable", "DayLedger", "ParallelLanes", "WhatRemains", "Hunt"):
        e_t = dict(SATIR.findall((LOC / f"en.lproj/{ad}.strings").read_text(encoding="utf-8")))
        t_t = dict(SATIR.findall((LOC / f"tr.lproj/{ad}.strings").read_text(encoding="utf-8")))
        for k, e in e_t.items():
            if k.startswith("sk.") or not re.search(r"\bstreaks?\b", e, re.I) or k not in t_t:
                continue
            k64 += 1
            t = t_t[k]
            if re.search(r"(?<![a-zçğıöşü])[Ss]eri(?:n|nin|si|ye|de|den|yi|niz|nizi)?\b|(?<![a-zçğıöşü])[Ss]eri[a-zçğıöşü]*", t) \
                    and not re.search(r"seri numara", t, re.I):
                kirmizi.append(f"K64 STREAK: {ad}:{k} TR «{t[:60]}» Daily Streak rolünde «seri» (KARAR 64)")
    if k64 < 50:
        kirmizi.append(f"K64 VAKUM: EN'i streak diyen yalnız {k64} satır — tablo okunmuyor")
    sef = dict(SATIR.findall((LOC / "tr.lproj/Sefer.strings").read_text(encoding="utf-8")))
    for k in ("sefer.slot.1.opens", "sefer.road.opens"):
        if not sef.get(k, "").startswith("Streak'in "):
            kirmizi.append(f"K64 STREAK: Sefer:{k} TR «{sef.get(k, '')}» — sayaç currentStreak, TR «Streak'in …»")

    # K65
    for k, e in en.items():
        if not k.startswith("sk.") and re.search(r"daily challenge|daily ops\b", e, re.I):
            kirmizi.append(f"K65 DAILY OP: EN {k} «{e[:50]}» — Daily Operation / DAILY QUESTS (KARAR 65)")
    for k, v in tr.items():
        if k.startswith("sk."):
            continue
        if re.search(r"Günlük Görev(?!ler)\b|günlük meydan|Günlük Operasyon Tamamlandı", v, re.I):
            kirmizi.append(f"K65 DAILY OP: TR {k} «{v[:50]}» — Günlük Operasyon / Günlük Görevler (KARAR 65)")
    if en.get("activity.quest.dailyOps") != "DAILY QUESTS":
        kirmizi.append("K65 DAILY OP: görev şeridi EN başlığı DAILY QUESTS değil")

    # U1
    for p in dosyalar:
        kod = yorumsuz(p.read_text(encoding="utf-8"))
        for no, s in enumerate(kod.splitlines(), 1):
            if 'ek: "USD"' in s:
                kirmizi.append(f"U1 USD: {p.relative_to(UYG)}:{no} girdi eki ham «USD» (oyun parası)")
            for lit in re.findall(r'"((?:[^"\\]|\\.)*)"', s):
                if re.search(r"\d\s*USD\b|\bUSD\s*/|/\s*USD\b", lit):
                    kirmizi.append(f"U1 USD: {p.relative_to(UYG)}:{no} «{lit[:40]}» — oyun parası virtual $ / sanal $")
    for goreli in ("NewComponents/Sheets/SelectPairSheet.swift", "NewComponents/Terminal/TerminalMerchantsCard.swift",
                   "NewComponents/Terminal/TerminalCashCard.swift"):
        if "P1XSymbol.birimAdi(" not in oku(goreli):
            kirmizi.append(f"U1 USD: {goreli} kota birimini `P1XSymbol.birimAdi`dan okumuyor (ham «USD»)")

    if kirmizi:
        for k in kirmizi:
            print(f"🔴 {k}")
        return 1
    print(f"✅ DİL-ROL: {len(dosyalar)} Swift'te eski literal 0 ({len(ESKI_LITERAL)} desen) · "
          f"{len(ANAHTARLAR)} anahtar iki dilde · girdi ayracı tek kapı · seri tek biçim · "
          f"görünen ad · oran dürüst · geçen süre tek kapı · ZeroLaw seçili dilde · "
          f"Streak {k64} satır (K64) · Daily Operation (K65)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
