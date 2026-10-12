#!/usr/bin/env python3
"""
i18n 171 NÖBETİ — Daily Challenge sayacı · Fight Arena çıplak EN · bağla
düğmesi tek söz (iOS Blok 171 `sk-ios-i18n-171`; DERSLER KARAR 57 · 81 · 88)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 (1) `DailyChallengeView` reset sayacı saat çözülene kadar sabit "SYNCING"
     basıyordu; aynı sayacın Activity kartındaki ikizi Blok 163'ten beri
     `daily.card.syncing` okur (TR «EŞİTLENİYOR»). Aynı rol tek söz.
     Server kataloğunda bu anahtar yok (sk.* değil) — iOS-yerli satır.
 (2) Fight Arena `String` alan bileşenlere (BrandChip · ceremonyStat ·
     FightStance.styleSignature) sabit EN veriyordu; `Text(String)` çeviri
     aramaz, TR oyuncu EN görürdü: "EQUIPPED", "FIRST CLEAR", "NEW BEST",
     "PERFECT/HIT/MISS", "BALANCED FORM"… `navigationTitle("…")` ise tabloda
     olmayan bir anahtarı arıyordu (geri düğmesi EN). Sonuç sayımı aynı
     ekranın canlı hüküm etiketiyle aynı roldedir: `etiket.perfect/hit/whiff`
     (MISS → WHIFF / ISKA; M0 `ch-sk-m0.html` fightarena "WHIFF · 3").
     ÖZEL AD (çevrilmez): PARRY · ART · STRIKE hamle adları — dayanak
     `tr.lproj/Localizable.strings` "Kart adları — [K], EN ile AYNI"
     (`clash.card.parry` PARRY · `clash.card.strike` STRIKE) + web sözlüğü
     `CryptoHighwayApp-tr/karne/web/tr-taslak/SOZLUK.md` › Biçim ("FIRST
     STRIKE" İngilizce kalır). Duruş adları (RONIN · BUSHIDŌ · TEMPEST ·
     TETSU), kombo kademeleri (ZANSHIN · STORMBREAK · ŌMEGATSU), KATA ve
     `doctrine` satırları zaten [K].
 (3) `uyanis.baglanti.bagla` Blok 163'te "Connect account" / "Hesabı bağla"
     oldu (i18n_163_guard B1 kilitler); bu nöbet yalnız aynı rolün öteki
     yüzeyi kalmadığını sayar (B1 burada: Swift'te çıplak "Connect" düğmesi).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  S1 SAYAÇ — `DailyChallengeView`de "SYNCING" sabiti yok;
     `AppLocale.t("daily.card.syncing")` okunur.
  S2 DAILY TARAMA — Daily ekranı + Activity Daily kartlarında `?? "<harf>`
     biçiminde çıplak durum yedeği yok.
  F1 FIGHT ARENA — klasörde (yorum dışı) `BrandChip("` · `ceremonyStat("` ·
     `.navigationTitle("` sabiti yok; `FightPad(label: "…")` yalnız ÖZEL AD.
  F2 ÇAĞRI — çipler/istatistikler/stil imzası/başlıklar beklenen anahtarı
     okur (aşağıdaki CAGRILAR).
  K1 ÖZEL AD DAYANAĞI — TR `clash.card.parry/strike` EN ile aynı; düşerse
     PARRY/STRIKE kararının dayanağı düşer → 🔴.
  B1 BAĞLA — Swift'te yorum dışı `Text("Connect")` / `"Connect"` düğme
     sabiti yok.
  D1 BEKLENEN + DEFTER — yeni satırlar beklenen değerde (EN ve TR); TR
     satırları Blok 212'de ONAY'landı (TR onay 4 §B) → `i18n171_onaysiz_tr.txt`de kalmaz.
  V1 VAKUM — Fight Arena Swift 5 · beklenen 7 · çağrı ≥ 12 · EN .strings ≥ 20.
"""
from __future__ import annotations
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
EN_LPROJ = UYG / "Localization" / "en.lproj"
TR_LPROJ = UYG / "Localization" / "tr.lproj"
DEFTER = KOK / "tools" / "i18n" / "i18n171_onaysiz_tr.txt"

GUNLUK = UYG / "View" / "Main" / "DailyChallenge" / "DailyChallengeView.swift"
GUNLUK_KARTLARI = sorted((UYG / "NewComponents" / "Activity").glob("Daily*.swift"))
FA = UYG / "View" / "Main" / "Games" / "FightArena"
BOUT = FA / "FightBoutView.swift"
ODA = FA / "StanceChamberView.swift"
KAPI = FA / "DojoGateView.swift"
DURUS = FA / "FightStance.swift"

BEKLENEN: dict[str, tuple[str, str]] = {
    "fight.stance.equipped": ("EQUIPPED", "KUŞANILI"),
    "fight.bout.firstClear": ("FIRST CLEAR", "İLK GEÇİŞ"),
    "fight.bout.newBest": ("NEW BEST", "YENİ REKOR"),
    "fight.stance.style.ronin": ("BALANCED FORM", "DENGELİ FORM"),
    "fight.stance.style.bushido": ("PARRY DISCIPLINE", "PARRY DİSİPLİNİ"),
    "fight.stance.style.tempest": ("STRIKE VELOCITY", "STRIKE HIZI"),
    "fight.stance.style.tetsu": ("ENDURANCE STANCE", "DAYANIKLILIK DURUŞU"),
}
# Değişmeyen ama bu dilimin dayandığı satırlar (Localizable).
DAYANAK: dict[str, tuple[str, str]] = {
    "daily.card.syncing": ("SYNCING", "EŞİTLENİYOR"),
    "etiket.perfect": ("PERFECT", "KUSURSUZ"),
    "etiket.hit": ("HIT", "İSABET"),
    "etiket.whiff": ("WHIFF", "ISKA"),
    "page.stanceChamber": ("Stance Chamber", "Duruş Odası"),
    "page.dojo": ("Dōjō", "Dōjō"),
}
OZEL_AD_DAYANAK = {"clash.card.parry": "PARRY", "clash.card.strike": "STRIKE"}
OZEL_AD_PAD = {"PARRY", "ART", "STRIKE"}

CAGRILAR: list[tuple[pathlib.Path, str]] = [
    (GUNLUK, 'Text(vm.resetCountdown ?? AppLocale.t("daily.card.syncing"))'),
    (ODA, 'BrandChip(AppLocale.t("fight.stance.equipped")'),
    (ODA, '.navigationTitle(AppLocale.t("page.stanceChamber"))'),
    (KAPI, '.navigationTitle(AppLocale.t("page.dojo"))'),
    (BOUT, 'BrandChip(AppLocale.t("fight.bout.firstClear")'),
    (BOUT, 'BrandChip(AppLocale.t("fight.bout.newBest")'),
    (BOUT, 'ceremonyStat(AppLocale.t("etiket.perfect")'),
    (BOUT, 'ceremonyStat(AppLocale.t("etiket.hit")'),
    (BOUT, 'ceremonyStat(AppLocale.t("etiket.whiff")'),
    (DURUS, 'AppLocale.t("fight.stance.style.ronin")'),
    (DURUS, 'AppLocale.t("fight.stance.style.bushido")'),
    (DURUS, 'AppLocale.t("fight.stance.style.tempest")'),
    (DURUS, 'AppLocale.t("fight.stance.style.tetsu")'),
]

STRINGS_SATIR = re.compile(r'^\s*(?:/\*.*?\*/\s*)?"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
FA_SABIT = re.compile(r'(?:BrandChip|ceremonyStat)\(\s*"|\.navigationTitle\(\s*"')
PAD = re.compile(r'FightPad\(\s*label:\s*"([^"]*)"')
DAILY_YEDEK = re.compile(r'\?\?\s*"[A-Za-z]')
BAGLA_SABIT = re.compile(r'"(?:Connect|CONNECT|Bağla|BAĞLA)"')


def strings_tablosu(yol: pathlib.Path) -> dict[str, str]:
    d: dict[str, str] = {}
    if not yol.exists():
        return d
    yorumda = False
    for s in yol.read_text(encoding="utf-8").splitlines():
        if yorumda:
            if "*/" in s:
                yorumda = False
            continue
        if s.strip().startswith("/*") and "*/" not in s:
            yorumda = True
            continue
        m = STRINGS_SATIR.match(s)
        if m:
            d.setdefault(m.group(1), m.group(2))
    return d


def kodsuz(metin: str) -> list[tuple[int, str]]:
    """Yorum dışı satırlar (satır yorumu + blok yorumu atılır; dize içi `//` korunur)."""
    sonuc = []
    blok = False
    for n, s in enumerate(metin.splitlines(), 1):
        if blok:
            if "*/" in s:
                blok = False
                s = s.split("*/", 1)[1]
            else:
                continue
        t = s.lstrip()
        if t.startswith("/*") and "*/" not in t:
            blok = True
            continue
        if t.startswith("//"):
            continue
        cikti, i, dizede = [], 0, False
        while i < len(s):
            c = s[i]
            if c == "\\" and dizede:
                cikti.append(s[i:i + 2]); i += 2; continue
            if c == '"':
                dizede = not dizede
            if not dizede and s.startswith("//", i):
                break
            cikti.append(c); i += 1
        sonuc.append((n, "".join(cikti)))
    return sonuc


def oku(yol: pathlib.Path) -> str:
    return yol.read_text(encoding="utf-8") if yol.exists() else ""


def main() -> int:
    bulgu: list[str] = []
    en = strings_tablosu(EN_LPROJ / "Localizable.strings")
    tr = strings_tablosu(TR_LPROJ / "Localizable.strings")
    en_tablo_sayisi = len(list(EN_LPROJ.glob("*.strings")))

    # S1 sayaç
    for n, s in kodsuz(oku(GUNLUK)):
        if '"SYNCING"' in s:
            bulgu.append(f"S1 DailyChallengeView.swift:{n} sabit «SYNCING» — TR'de EN basılır")
    # S2 daily tarama
    for yol in [GUNLUK, *GUNLUK_KARTLARI]:
        for n, s in kodsuz(oku(yol)):
            if DAILY_YEDEK.search(s):
                bulgu.append(f"S2 {yol.name}:{n} çıplak durum yedeği ({s.strip()[:60]})")

    # F1 Fight Arena sabitleri
    fa_dosyalar = sorted(FA.glob("*.swift"))
    for yol in fa_dosyalar:
        for n, s in kodsuz(oku(yol)):
            if FA_SABIT.search(s):
                bulgu.append(f"F1 {yol.name}:{n} sabit dize ({s.strip()[:60]}) — String alan bileşen çevirmez")
            for m in PAD.finditer(s):
                if m.group(1) not in OZEL_AD_PAD:
                    bulgu.append(f"F1 {yol.name}:{n} FightPad «{m.group(1)}» özel ad listesinde değil")
    durus = oku(DURUS)
    imza = re.search(r"var styleSignature: String \{(.*?)\n    \}", durus, re.S)
    if imza is None:
        bulgu.append("F1 FightStance.styleSignature bulunamadı")
    elif re.search(r'return\s+"', imza.group(1)):
        bulgu.append("F1 FightStance.styleSignature sabit EN döndürüyor")

    # F2 çağrılar
    for yol, cagri in CAGRILAR:
        if cagri not in oku(yol):
            bulgu.append(f"F2 {yol.name} «{cagri[:70]}» yok")

    # K1 özel ad dayanağı
    for a, deger in OZEL_AD_DAYANAK.items():
        if en.get(a) != deger or tr.get(a) != deger:
            bulgu.append(f"K1 {a} EN «{en.get(a)}» TR «{tr.get(a)}» ≠ «{deger}» — PARRY/STRIKE özel ad dayanağı düştü")

    # B1 bağla düğmesi
    for yol in sorted(UYG.rglob("*.swift")):
        for n, s in kodsuz(yol.read_text(encoding="utf-8")):
            if BAGLA_SABIT.search(s):
                bulgu.append(f"B1 {yol.relative_to(UYG)}:{n} çıplak bağla sözü ({s.strip()[:60]})")

    # D1 beklenen + defter
    defter: set[str] = set()
    for s in oku(DEFTER).splitlines():
        s = s.split("#", 1)[0].strip()
        if s:
            defter.add(s)
    for a, (e, t) in {**BEKLENEN, **DAYANAK}.items():
        if en.get(a) != e:
            bulgu.append(f"D1 EN {a} «{en.get(a)}» ≠ «{e}»")
        if tr.get(a) != t:
            bulgu.append(f"D1 TR {a} «{tr.get(a)}» ≠ «{t}»")
    # Blok 212: S1–S7 ONAY (DENETIM-TR-ONAY-4 §B) → satırlar defterden çıktı; değerler yukarıda sabit.
    for a in BEKLENEN:
        if a in defter:
            bulgu.append(f"D1 {a} onaylı (TR onay 4 §B) ama {DEFTER.name}'de kalmış")
    for a in defter - set(BEKLENEN):
        bulgu.append(f"D1 defterde beklenmeyen satır {a}")

    vakum = [
        ("Fight Arena Swift", len(fa_dosyalar), 5),
        ("beklenen", len(BEKLENEN), 7),
        ("çağrı", len(CAGRILAR), 12),
        ("EN .strings", en_tablo_sayisi, 20),
    ]
    for ad, sayi, alt in vakum:
        if sayi < alt:
            bulgu.append(f"V1 VAKUM: {ad} {sayi} < {alt}")

    ozet = " · ".join(f"{ad} {sayi}" for ad, sayi, _ in vakum)
    if bulgu:
        print(f"🔴 i18n_171_guard: {len(bulgu)} yer (Daily sayacı · Fight Arena çıplak EN · bağla) [{ozet}]")
        for b in bulgu:
            print("   " + b)
        return 1
    print(f"✅ i18n_171_guard: SYNCING tablodan · Fight Arena tablodan (PARRY/ART/STRIKE özel ad) · "
          f"bağla tek söz [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
