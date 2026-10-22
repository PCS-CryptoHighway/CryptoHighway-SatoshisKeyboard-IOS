#!/usr/bin/env python3
"""
BAŞLIK 403 NÖBETİ — KARAR 122 iOS dilimi · DERSLER KARAR 122 (+ 57 d/f · 59 d′ · 94 · 118 a · 120 b/d · 121 a/b)
(iOS Blok 403 `sk-ios-baslik-403`; not `KARAR-NOTU-122-BASLIK-AILELERI-2026-10-23.md` §1 · §3 · §4)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Classic üst çubuğunun zincir başlığı (`HeaderView` › `ChainNesting`) eşleşme anahtarını ÇEVRİLMİŞ sayfa
 başlığından üretiyordu: TR «LFA Teçhizatı» ASCII tabloda yok → TR'de 6 ekran sınıfında (10 başlık) zincir
 notasyonu ve derinlik çizgisi DÜŞÜYORDU (EN'de var, TR'de yok = eksiltme). Yapraklar (EQUIPMENT · ITEM ·
 KEYBOARD) düz String'di; cins isim → ekranın her yerde kullandığı söz, ikiz anahtardan. Aynı ailede iki
 literal TR'de İngilizce kalıyordu: LFA skor kutusu «COMBO», bakiye patlaması «EARNED».

═══ YASALAR ═══════════════════════════════════════════════════════════════
  Z1 ZİNCİR — 10 zincir ekranının başlığı (Swift kaynağından modellenir: `HeaderView` anahtar satırı +
     `ChainNesting` tablosu, uzun/kısa biçim, genişlik bütçesi) HER İKİ dilde zincire düşer; çizilen bayt
     çapaya eşit. EN bayt bayt DEĞİŞMEZ (LFA(EQUIPMENT) … LFA(T(M(SOL)))); tek bilinçli EN değişimi Ö-5:
     LFA(T(FORGE)) → LFA(T(QUANTUM REFORGE)).
  Z2 YAPRAK — `ChainNesting.surface` yaprağı ya izinli ikiz anahtar (`AppLocale.t("…").buyukHarf(.dil)`;
     büyütme şart: VoiceOver ham dizeyi okur, EN etiketi «KEYBOARD» kalır) ya da adıyla
     literal: BTC · ETH · SOL (varlık, 121 a). Başka literal yaprak 0 — FORGE kırpığı dahil (Blok 414,
     Ö-5: yaprak `page.quantumForge` → QUANTUM REFORGE iki dilde; 57 f «dar alanda yerleşim uyarlanır, ad
     değişmez», kare SE + 16 Pro Max).
  Z3 KAYNAK — on ekranın başlık kaynağı yerinde (`.pageTitle(AppLocale.t("page.…"))`, `"LFA Play"`
     literali DURUM.md bilerek-literal listesinde kalır).
  Z4 İKİZ BAYT — kullanılan anahtarların TR/EN değeri çapaya bayt bayt eşit; yeni TR baytı 0 (defter 0).
  B1 COMBO — `LFAGame` skor kutusu `title: "COMBO"` 0 → `AppLocale.t("clash.card.combo")` (KOMBO).
     59 d′ merdiven basamakları `◇  COMBO  ◇` · `◇  HIGH COMBO  ◇` EN kalır (ters kural: anahtara
     dönerse 🔴).
  B2 EARNED — `BalanceDeltaWatcher` `subtitle: "EARNED"` 0 → `AppLocale.t("koken.band.earned")` ×2.
  B3 MOD KARTI (Blok 414) — `LFAMode.title` ikizi olan mod adları anahtardan: eski literalin AYNI cümle-anahtarı
     (`"LFA Equipment"` → TR «LFA Teçhizatı»; 118 a · 120 b · `"LFA Hub"` · `"LFA Laser"` özel ad, TR = EN) —
     başka anahtar onu yetim bırakır (strings_doctor C20 ARTAMAZ).
     İkizi olmayan Core · Rank · Information literal kalır (yeni bayt üretilmez; onay 97 adayı).
"""
from __future__ import annotations
import os
import pathlib
import re
import sys

KOK = pathlib.Path(os.environ.get("SK_BASLIK403_KOK") or pathlib.Path(__file__).resolve().parents[2])
CH = KOK / "CryptoHighway"
LOC = CH / "Localization"
HEADER = CH / "NewComponents" / "Activity" / "HeaderView.swift"
LFAGAME = CH / "View" / "Main" / "Game" / "LFAGame.swift"
LFAPLAY = CH / "View" / "Main" / "Game" / "LFAPlayView.swift"
DELTA = CH / "Components" / "Animations" / "BalanceDeltaWatcher.swift"

# (ekran, dosya, kaynak ifadesi, başlık üretimi)
EKRAN = [
    ("LFA Play", "View/Main/Game/LFAPlayView.swift", 'router.pageTitle = "LFA Play"', ("lit", "LFA Play")),
    ("LFA Equipment", "View/Main/Game/LFAGame.swift", '.pageTitle(AppLocale.t("page.lfaEquipment"))', ("key", "page.lfaEquipment")),
    ("Terminal", "View/Main/Terminal/NewTerminalView.swift", '.pageTitle(AppLocale.t("page.terminal"))', ("key", "page.terminal")),
    ("Item Detail", "View/Main/Pro/CoinDetailView.swift", 'AppLocale.t("page.item.detail")', ("key", "page.item.detail")),
    ("Quantum Reforge", "View/Main/Forge/QuantumForgeView.swift", '.pageTitle(AppLocale.t("page.quantumForge"))', ("key", "page.quantumForge")),
    ("Pro", "View/Main/Terminal/CryptoView.swift", '.pageTitle(AppLocale.t("page.pro"))', ("key", "page.pro")),
    ("Crypto Equipment", "View/Main/Game/CryptoEquipmentView.swift", '.pageTitle(AppLocale.t("page.cryptoEquipment"))', ("key", "page.cryptoEquipment")),
    ("BTC Detail", "View/Main/Pro/CoinDetailView.swift", 'String(format: AppLocale.t("page.symbol.detail"), symbol)', ("sym", "BTC")),
    ("ETH Detail", "View/Main/Pro/CoinDetailView.swift", 'String(format: AppLocale.t("page.symbol.detail"), symbol)', ("sym", "ETH")),
    ("SOL Detail", "View/Main/Pro/CoinDetailView.swift", 'String(format: AppLocale.t("page.symbol.detail"), symbol)', ("sym", "SOL")),
]
# Çizilen bayt (ekranda `appBuyukHarf` o dilin yereliyle büyütür).
CAPA = {
    "en": ["LFA", "LFA(EQUIPMENT)", "LFA(TERMINAL)", "LFA(T(ITEM))", "LFA(T(QUANTUM REFORGE))", "LFA(T(M))",
           "LFA(T(M(KEYBOARD)))", "LFA(T(M(BTC)))", "LFA(T(M(ETH)))", "LFA(T(M(SOL)))"],
    "tr": ["LFA", "LFA(TEÇHİZAT)", "LFA(TERMINAL)", "LFA(T(EŞYA))", "LFA(T(QUANTUM REFORGE))", "LFA(T(M))",
           "LFA(T(M(KLAVYE)))", "LFA(T(M(BTC)))", "LFA(T(M(ETH)))", "LFA(T(M(SOL)))"],
}
IZINLI_ANAHTAR = {"activity.section.equipment", "terminal.tab.item", "item.cins.keyboard", "page.quantumForge"}
LITERAL_YAPRAK = {"BTC": "varlık 121 a", "ETH": "varlık 121 a", "SOL": "varlık 121 a"}
IKIZ_CAPA = {  # anahtar: (EN, TR) — KARAR 120 d: ikizin baytı, yeni bayt yok
    "activity.section.equipment": ("EQUIPMENT", "TEÇHİZAT"),
    "terminal.tab.item": ("Item", "Eşya"),
    "item.cins.keyboard": ("Keyboard", "Klavye"),
    "clash.card.combo": ("COMBO", "KOMBO"),
    "koken.band.earned": ("EARNED", "KAZANILDI"),
    "page.quantumForge": ("Quantum Reforge", "Quantum Reforge"),
    "LFA Equipment": ("LFA Equipment", "LFA Teçhizatı"),
    "LFA Hub": ("LFA Hub", "LFA Hub"),
    "LFA Laser": ("LFA Laser", "LFA Laser"),
}
MOD = CH / "Components" / "LFAGame" / "LFAPairSelectCard.swift"
MOD_ANAHTAR = {"equipment": "LFA Equipment", "hub": "LFA Hub", "laser": "LFA Laser"}


def tablo(dil: str) -> dict[str, str]:
    t = (LOC / f"{dil}.lproj" / "Localizable.strings").read_text(encoding="utf-8")
    return {m.group(1): m.group(2).replace('\\"', '"')
            for m in re.finditer(r'^"((?:[^"\\]|\\.)+)"\s*=\s*"((?:[^"\\]|\\.)*)";', t, re.M)}


def buyut(s: str, dil: str) -> str:
    if dil == "tr":
        s = s.replace("i", "İ").replace("ı", "I")
    return s.upper()


def main() -> int:
    bulgu: list[str] = []
    for p in (HEADER, LFAGAME, LFAPLAY, DELTA):
        if not p.exists():
            print(f"🔴 baslik_403_guard: {p.relative_to(KOK)} yok (ölçülemedi, temiz değil)")
            return 1
    src = HEADER.read_text(encoding="utf-8")
    L = {d: tablo(d) for d in ("en", "tr")}

    # — Swift modeli —
    m = re.search(r"let anahtar = router\.pageTitle\.isEmpty \? \"TERMINAL\" : (.+)", src)
    anahtar_ifade = m.group(1).strip() if m else ""
    kod_kipi = anahtar_ifade.startswith("ChainNesting.kod(for: router.pageTitle)")
    if not m:
        bulgu.append("Z1 HeaderView anahtar satırı bulunamadı (ölçülemedi)")
    yerel: list[tuple[str, str]] = []
    semboller: list[str] = []
    if kod_kipi:
        b = re.search(r"yerelBasliklar[^=]*=\s*\[(.*?)\n\s*\]", src, re.S)
        yerel = re.findall(r'\("([^"]+)",\s*"([^"]+)"\)', b.group(1)) if b else []
        s = re.search(r"detaySembolleri\s*=\s*\[([^\]]*)\]", src)
        semboller = re.findall(r'"([^"]+)"', s.group(1)) if s else []
        if not yerel:
            bulgu.append("Z1 `yerelBasliklar` tablosu okunamadı")
    sw = re.search(r"static func surface\(for title: String\).*?\n    \}\n", src, re.S)
    govde = sw.group(0) if sw else ""
    satirlar = re.findall(r'case (.+?):\s+return \(\.(\w+), (.+?)\)\s*$', govde, re.M)
    halka = {"hand": 1, "ledger": 2, "deep": 3}
    yuzey: dict[str, tuple[int, str]] = {}
    for basliklar, h, yaprak in satirlar:
        for b in re.findall(r'"([^"]+)"', basliklar):
            yuzey[b] = (halka.get(h, 0), yaprak.strip())
    if len(yuzey) < 12:
        bulgu.append(f"Z1 surface tablosu {len(yuzey)} başlık (≥12 beklenir; ölçülemedi)")
    uzun = re.findall(r'"([^"]+)"', re.search(r"static let long = \[([^\]]*)\]", src).group(1))
    kisa = re.findall(r'"([^"]+)"', re.search(r"static let short = \[([^\]]*)\]", src).group(1))
    butce = int(re.search(r"static let widthBudget = (\d+)", src).group(1))

    # Z2
    for b, (_, yaprak) in sorted(yuzey.items()):
        if yaprak == "nil":
            continue
        a = re.fullmatch(r'AppLocale\.t\("([^"]+)"\)(\.buyukHarf\(\.dil\))?', yaprak)
        lit = re.fullmatch(r'"([^"]+)"', yaprak)
        if a:
            if not a.group(2):
                bulgu.append(f"Z2 {b}: yaprak `.buyukHarf(.dil)` almıyor — VoiceOver ham dizeyi okur, EN etiketi kayar")
            if a.group(1) not in IZINLI_ANAHTAR:
                bulgu.append(f"Z2 {b}: yaprak anahtarı {a.group(1)} izinli ikiz değil")
        elif lit:
            if lit.group(1) not in LITERAL_YAPRAK:
                bulgu.append(f"Z2 {b}: literal yaprak «{lit.group(1)}» (cins isim → ikiz anahtar; KARAR 122)")
        else:
            bulgu.append(f"Z2 {b}: yaprak ifadesi tanınmadı «{yaprak}» (ölçülemedi)")
    gorulen_lit = {re.fullmatch(r'"([^"]+)"', y).group(1) for _, y in yuzey.values() if re.fullmatch(r'"([^"]+)"', y)}
    for lit, neden in LITERAL_YAPRAK.items():
        if lit not in gorulen_lit:
            bulgu.append(f"Z2 istisna «{lit}» ({neden}) artık yok → istisnayı sil (bayat)")

    def yaprak_metni(y: str, dil: str) -> str | None:
        if y == "nil":
            return None
        a = re.fullmatch(r'AppLocale\.t\("([^"]+)"\)(\.buyukHarf\(\.dil\))?', y)
        if a:
            v = L[dil].get(a.group(1), a.group(1))
            return buyut(v, dil) if a.group(2) else v
        lit = re.fullmatch(r'"([^"]+)"', y)
        return lit.group(1) if lit else y

    def nest(p: list[str]) -> str:
        return p[0] if len(p) == 1 else p[0] + "(" + nest(p[1:]) + ")"

    def cizilen(baslik: str, dil: str) -> str:
        if kod_kipi:
            k = next((kd for d, kd in yerel if L[dil].get(d) == baslik), None)
            if k is None:
                k = next((f"{s} DETAIL" for s in semboller
                          if L[dil].get("page.symbol.detail", "").replace("%@", s) == baslik), None)
            if k is None:
                k = baslik.upper()
        else:
            k = baslik.upper()  # kod yereli en_US_POSIX
        if k not in yuzey:
            return buyut(baslik, dil) + "  [zincir YOK]"
        r, y = yuzey[k]
        yt = yaprak_metni(y, dil)
        parca = lambda adlar: adlar[:r] + ([yt] if yt else [])
        tam = nest(parca(uzun))
        return buyut(tam if len(tam) <= butce else nest(parca(kisa)), dil)

    # Z1 + Z3
    for i, (ad, dosya, kaynak, (tur, deger)) in enumerate(EKRAN):
        f = CH / dosya
        if not f.exists() or kaynak not in f.read_text(encoding="utf-8"):
            bulgu.append(f"Z3 {ad}: başlık kaynağı `{kaynak}` {dosya}'da yok")
        for dil in ("en", "tr"):
            if tur == "lit":
                b = deger
            elif tur == "key":
                b = L[dil].get(deger, "")
            else:
                b = L[dil].get("page.symbol.detail", "").replace("%@", deger)
            c = cizilen(b, dil)
            if c != CAPA[dil][i]:
                bulgu.append(f"Z1 {dil.upper()} {ad}: çizilen «{c}» ≠ çapa «{CAPA[dil][i]}»")

    # Z4
    for k, (en, tr) in IKIZ_CAPA.items():
        if L["en"].get(k) != en or L["tr"].get(k) != tr:
            bulgu.append(f"Z4 {k}: EN «{L['en'].get(k)}» TR «{L['tr'].get(k)}» ≠ çapa «{en}» / «{tr}»")

    # B1
    g = LFAGAME.read_text(encoding="utf-8")
    if 'title: "COMBO"' in g:
        bulgu.append('B1 LFAGame skor kutusu `title: "COMBO"` literal (→ AppLocale.t("clash.card.combo"))')
    B1_ANAHTAR = 'title: AppLocale.t("clash.card.combo")'
    if g.count(B1_ANAHTAR) != 1:
        bulgu.append(f"B1 LFAGame `{B1_ANAHTAR}` {g.count(B1_ANAHTAR)} yer (1 beklenir)")
    p = LFAPLAY.read_text(encoding="utf-8")
    for basamak in ('return "◇  COMBO  ◇"', 'return "◇  HIGH COMBO  ◇"'):
        if basamak not in p:
            bulgu.append(f"B1 59 d′ merdiven basamağı `{basamak}` yerinde değil (EN kalır; ters kural)")

    # B2
    d = DELTA.read_text(encoding="utf-8")
    B2_LIT, B2_ANAHTAR = 'subtitle: "EARNED"', 'subtitle: AppLocale.t("koken.band.earned")'
    if B2_LIT in d:
        bulgu.append(f"B2 BalanceDeltaWatcher `{B2_LIT}` {d.count(B2_LIT)} literal (→ AppLocale.t(\"koken.band.earned\"))")
    if d.count(B2_ANAHTAR) != 2:
        bulgu.append(f"B2 `{B2_ANAHTAR}` {d.count(B2_ANAHTAR)} yer (2 beklenir)")

    # B3 — `var title` gövdesindeki vakalar
    mtxt = MOD.read_text(encoding="utf-8") if MOD.exists() else ""
    tg = mtxt.split("var title: String {", 1)[1].split("var subtitle", 1)[0] if "var title: String {" in mtxt else ""
    if not tg:
        bulgu.append("B3 LFAMode.title gövdesi bulunamadı (ölçülemedi)")
    for vaka, anahtar in MOD_ANAHTAR.items():
        satir = next((l.strip() for l in tg.splitlines() if l.strip().startswith(f"case .{vaka}:")), "")
        if f'AppLocale.t("{anahtar}")' not in satir:
            bulgu.append(f"B3 LFAMode.{vaka} başlığı ikiz anahtar `{anahtar}` değil: «{satir[:70]}»")

    ozet = f"kip {'kod' if kod_kipi else 'ham'} · surface {len(yuzey)} · ekran {len(EKRAN)} · ikiz {len(IKIZ_CAPA)}"
    if bulgu:
        print(f"🔴 baslik_403_guard: {len(bulgu)} bulgu [{ozet}]")
        for b in bulgu:
            print("   ·", b)
        return 1
    print(f"✅ baslik_403_guard: 10 zincir başlığı iki dilde zincirde (EN yalnız Ö-5 yaprağında değişti; TR TEÇHİZAT · EŞYA · KLAVYE "
          f"ikiz baytı) · literal yaprak yalnız BTC/ETH/SOL · QUANTUM REFORGE (Ö-5) · mod kartı ikiz · KOMBO · KAZANILDI · 59 d′ basamakları EN "
          f"[{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
