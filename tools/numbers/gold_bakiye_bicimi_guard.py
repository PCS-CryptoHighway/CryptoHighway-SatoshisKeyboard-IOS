#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
GOLD BAKİYESİ — TEK KAYNAK, TEK BİÇİM (elle doğrulama K3, 2026-10-02)

═══ NEDEN ═════════════════════════════════════════════════════════════════════
Gold'u 0 olan oyuncu üç yerde üç biçim görüyordu: üst çubuk "- gold", Caravan
onayı "from your — gold", OFFERS "0". Kök tek: Server liste ucu `quantity > 0`
süzer (`user.item.service.ts`), Gold 0'da GOLD satırı HİÇ gelmez; istemci
`goldItem` nil kalır ve her yüzey "yokluğu" kendi işaretiyle uydururdu. Aynı
kök 23 → 0 düşüşünde eski "23"ü ekranda bırakıyordu (nil yazılmıyordu).

KARAR (ZeroLaw para yüzeyi sınırı): "sunucu cevap verdi, satır yok" = 0 (gerçek
değer, "0" basılır) · "cevap gelmedi" = bilinmiyor (`ZeroLaw.unknownTight` "—").

═══ YASALAR ═══════════════════════════════════════════════════════════════════
  G1 TEK KAYNAK: `UserViewModel` dışında hiçbir Swift KODU `goldItem` okumaz;
     Gold bakiyesi `goldBakiyesi` (Int?) ya da `goldMetni` (String) ile okunur.
  G2 TEK BİÇİM: `goldMetni` = `goldBakiyesi.map { TrueScale.exact($0, dil:
     AppLocale.paraDili) } ??  (K6 I-K6-8: seçili dil, KARAR 52 b)
     ZeroLaw.unknownTight`; `goldBakiyesi` satır yokken `goldYanitlandi ? 0 : nil`.
  G3 YANIT = BİLGİ: `fetchGoldItem` başarısı `goldItem`ı KOŞULSUZ yazar (nil
     dahil — eski bakiye kalmaz) ve `goldYanitlandi = true` der.
  G4 TERMİNAL KARTLARI: OFFERS cüzdan satırı (TerminalCashCard ·
     TerminalMerchantsCard) GOLD'u `userVM.goldMetni` ile basar (`userItems`
     ilk sayfası GOLD'u taşımayabilir — "0" uydurulmaz).
  G5 YOKLUK İŞARETİ: Gold bakiyesi yanında `?? "-"`, `?? "…"`, `?? 0` yok
     (goldBakiyesi/goldMetni okuyan satırlarda) — Market hata metni hariç
     (`%d` biçimi; satır sayılır, ihlal değil — ⓘ).
  G6 DİL (K6 · I-K6-8, KARAR 52 b): `TrueScale.exact/exactAmount/exactMoney`
     çağrısı `dil:` alır (uygulamanın SEÇİLİ dili). Dilsiz (deprecated) çağrı
     yalnız `DILSIZ_IZIN`deki dosyalarda, izin sayısını aşmadan — liste YALNIZ
     AZALIR (çağrı yerinin sahibi başka dilim: I-K6-5 Uyanış, I-K6-7 Künye).
  G7 VEKTÖR: `TrueScale` + çekirdek `swiftc` ile derlenir (`truescale/main.swift`);
     EN = eski (dilsiz) çıktı BAYT BAYT, TR = yalnız ayraç değişir, `.floor`
     iki dilde aynı. Derlenemezse ÖLÇÜLEMEDİ = kırmızı.
  G8 CİHAZ BÖLGESİ YOK: `SK/Paket/*` ve `PackRevealHost.swift` sayıyı
     `.formatted(` / `NumberFormatter(` ile kurmaz (ikisi de cihaz bölgesini ya da
     sabit en-US'yi okur; H2O ve oran yüzdesi eskiden böyleydi). Sayı
     `TrueScale`/`SKSayi`/`SKKeysBicim` ile, seçili dilde.
  VAKUM: `goldMetni`/`goldBakiyesi` okuyan dosya < 10 ise çıkış 2.

Kullanım:  python3 tools/numbers/gold_bakiye_bicimi_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

import hashlib
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import yorumsuz  # noqa: E402

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
VM = UYG / "ViewModel" / "UserViewModel.swift"
KARTLAR = [UYG / "NewComponents" / "Terminal" / "TerminalCashCard.swift",
           UYG / "NewComponents" / "Terminal" / "TerminalMerchantsCard.swift"]
ASGARI_TUKETICI = 10
# G6 — dilsiz `TrueScale.*` çağrısı kalan dosyalar (yorum dışı satır sayısı).
# YALNIZ AZALIR: bir dosya dilim sahibinde dile geçince satırı silinir.
DILSIZ_IZIN = {
    "Components/Inventory/KunyeUcBlok.swift": 28,      # I-K6-7 dizeler · künye
    "SK/Uyanis/SKUyanisBaglantiSahnesi.swift": 2,      # I-K6-5 uyanış
    "SK/Uyanis/SKUyanisGold.swift": 1,                 # I-K6-5 uyanış
    # LFA dosyaları U2 (sk-u2-ekonomi) ile paralel yazılıyor → I-K6-8'in SON commit'i
    "Components/LFAGame/Loadout/TasinanYuk.swift": 3,
    "Model/LFAEquipment.swift": 1,
    "View/Main/Game/LFAGame.swift": 1,
    "View/Main/Game/LFAPlayView.swift": 1,
}
DILSIZ_BASLANGIC = 37
TRUESCALE_CAGRI = re.compile(r"TrueScale\.(exact|exactAmount|exactMoney)\(")
# G7 — derleme kaynakları (SKSayi çekirdeği + TrueScale) ve beklenen satırlar.
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
G7_KAYNAK = [UYG / "Extensions&Enums" / "TrueScale.swift",
             UYG / "SK" / "Cekirdek" / "SKSayi.swift",
             UYG / "SK" / "Cekirdek" / "SKSanalDolar.swift",
             UYG / "SK" / "Cekirdek" / "SKKlavyeMerdiveni.swift",
             UYG / "SK" / "Uyanis" / "SKStrikeBicim.swift",
             UYG / "Extensions&Enums" / "SymbolFormatting.swift",
             UYG / "Utils" / "BuyukHarf.swift"]
G7_HARNESS = pathlib.Path(__file__).with_name("truescale") / "main.swift"
G7_BEKLENEN = {   # ad → (EN, TR); EN aynı zamanda dilsiz eski çıktıdır
    "exact 1234567": ("1,234,567", "1.234.567"),
    "exact -5200": ("-5,200", "-5.200"),
    "exact 999": ("999", "999"),
    "exact 0": ("0", "0"),
    "money 12340.509": ("12,340.50", "12.340,50"),      # .floor: .509 → .50
    "money -0.005": ("-0.01", "-0,01"),                 # .floor: zarar TAM
    "money inf": ("0.00", "0,00"),
    "money dec": ("4,067,990,958,340,273.45", "4.067.990.958.340.273,45"),
    "money str": ("12.34", "12,34"),
    "money nil": ("0.00", "0,00"),
    "amount 1240.5": ("1,240.5", "1.240,5"),
    "amount 1240.509": ("1,240.5", "1.240,5"),
    "amount str 5200": ("5,200", "5.200"),
    "amount str abc": ("abc", "abc"),
}


def g7_olcum():
    """TrueScale'i derleyip koşar → ({ad: (en, tr, eski)}, hata)."""
    swiftc = shutil.which("swiftc")
    if not swiftc:
        p = subprocess.run(["xcrun", "-f", "swiftc"], capture_output=True, text=True,
                           env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
        swiftc = p.stdout.strip() if p.returncode == 0 else None
    if not swiftc:
        return None, "swiftc bulunamadı (DEVELOPER_DIR?)"
    eksik = [str(k) for k in G7_KAYNAK + [G7_HARNESS] if not k.is_file()]
    if eksik:
        return None, "kaynak yok: %s" % eksik
    # Önbellek DERLEMEYİ atlar, DENETİMİ atlamaz: ikili her koşuda çalışır.
    ozet = hashlib.sha256()
    for k in G7_KAYNAK + [G7_HARNESS]:
        ozet.update(k.read_bytes())
    onbellek = pathlib.Path(tempfile.gettempdir()) / ("sk-truescale-" + ozet.hexdigest()[:16])
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory() as td:
            gecici = pathlib.Path(td) / "ts"
            d = subprocess.run([swiftc, "-suppress-warnings", *map(str, G7_KAYNAK), str(G7_HARNESS),
                                "-o", str(gecici)], capture_output=True, text=True,
                               env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
            if d.returncode != 0:
                hata = [l for l in d.stderr.splitlines() if "error:" in l] or [""]
                return None, "swiftc derlemedi: " + hata[0]
            for eski in pathlib.Path(tempfile.gettempdir()).glob("sk-truescale-*"):
                try:
                    eski.unlink()
                except OSError:
                    pass
            shutil.copy2(gecici, onbellek)
            onbellek.chmod(0o755)
    r = subprocess.run([str(onbellek)], capture_output=True, text=True)
    if r.returncode != 0:
        return None, "harness çöktü"
    olcum = {}
    for l in r.stdout.splitlines():
        p = l.split("\t")
        if len(p) == 4:
            olcum[p[0]] = (p[1], p[2], p[3])
    return olcum, ""
# `%d` biçimli hata cümlesi — bilinmeyen Gold'da 0 der; sayılır, basılır.
BILINEN_ISTISNA = {"View/Main/Market/Market.swift"}


def vakum(m):
    print("🔴 VAKUM: " + m)
    print("   Boş küme hüküm veremez; 'bulamadım' ile 'yok' AYRI şeylerdir.")
    return 2


def main():
    for p in (VM, *KARTLAR):
        if not p.exists():
            return vakum("dosya yok — %s" % p.relative_to(KOK))
    ihlal, bilgi = [], []
    tuketici = []

    # G1 + G5
    for p in sorted(UYG.rglob("*.swift")):
        if p == VM:
            continue
        kod = yorumsuz(p.read_text(encoding="utf-8"))
        rel = str(p.relative_to(UYG))
        for m in re.finditer(r"\bgoldItem\b", kod):
            satir = kod.count("\n", 0, m.start()) + 1
            ihlal.append("G1 %s:%d `goldItem` okunuyor — tek kaynak `goldBakiyesi`/`goldMetni`." % (rel, satir))
        if re.search(r"\bgold(Bakiyesi|Metni)\b", kod):
            tuketici.append(rel)
        for m in re.finditer(r"goldBakiyesi[^\n]*\?\?\s*(\"-\"|\"…\"|0\b)", kod):
            satir = kod.count("\n", 0, m.start()) + 1
            if rel in BILINEN_ISTISNA:
                bilgi.append("ⓘ G5 %s:%d bilinen istisna (`%%d` hata cümlesi)" % (rel, satir))
            else:
                ihlal.append("G5 %s:%d Gold yokluğu uydurma işaretle: %r" % (rel, satir, m.group(0)))

    vm = yorumsuz(VM.read_text(encoding="utf-8"))
    # G2
    if not re.search(r"var goldMetni: String \{\s*goldBakiyesi\.map \{ TrueScale\.exact\(\$0, dil: AppLocale\.paraDili\) \} \?\? ZeroLaw\.unknownTight\s*\}", vm):
        ihlal.append("G2 `goldMetni` tek biçimde değil (TrueScale.exact · seçili dil · ZeroLaw.unknownTight).")
    gb = re.search(r"var goldBakiyesi: Int\? \{(.*?)\n    \}", vm, re.S)
    if not gb or "goldItem.availableQuantity" not in gb.group(1) or "goldYanitlandi ? 0 : nil" not in gb.group(1):
        ihlal.append("G2 `goldBakiyesi` satır yokken `goldYanitlandi ? 0 : nil` demiyor.")
    # G3
    fg = re.search(r"func fetchGoldItem\(.*?\n    \}", vm, re.S)
    if not fg:
        ihlal.append("G3 `fetchGoldItem` bulunamadı (ölçülemedi = kırmızı).")
    else:
        g = fg.group(0)
        if "self?.goldItem = gold\n" not in g or "self?.goldYanitlandi = true" not in g:
            ihlal.append("G3 `fetchGoldItem` yanıtı koşulsuz yazmıyor (eski bakiye kalır / 0 bilinmez).")
        if re.search(r"if let gold \{ self\?\.goldItem = gold \}", g):
            ihlal.append("G3 `fetchGoldItem` satır yokken goldItem'ı yazmıyor (23 → 0 düşüşü görünmez).")
    # G4
    for p in KARTLAR:
        kod = yorumsuz(p.read_text(encoding="utf-8"))
        if not re.search(r'== "GOLD"', kod) or "userVM.goldMetni" not in kod:
            ihlal.append("G4 %s OFFERS cüzdan satırı GOLD'u `userVM.goldMetni` ile basmıyor." % p.name)

    # G6 — dilsiz TrueScale çağrısı yalnız izinli dosyada, izni aşmadan
    dilsiz = {}
    for p in sorted(UYG.rglob("*.swift")):
        rel = str(p.relative_to(UYG))
        if rel == "Extensions&Enums/TrueScale.swift":
            continue
        kod = yorumsuz(p.read_text(encoding="utf-8"))
        for m in TRUESCALE_CAGRI.finditer(kod):
            j, d = m.end(), 1
            while j < len(kod) and d:
                d += (kod[j] == "(") - (kod[j] == ")")
                j += 1
            ic = kod[m.end():j - 1]
            if not re.search(r"(^|,)\s*dil:", ic):
                dilsiz[rel] = dilsiz.get(rel, 0) + 1
                satir = kod.count("\n", 0, m.start()) + 1
                if dilsiz[rel] > DILSIZ_IZIN.get(rel, 0):
                    ihlal.append("G6 %s:%d `TrueScale.%s(` dilsiz — `dil: AppLocale.paraDili` (KARAR 52 b)."
                                 % (rel, satir, m.group(1)))
    if sum(DILSIZ_IZIN.values()) > DILSIZ_BASLANGIC:
        ihlal.append("G6 MANDAL: dilsiz izin toplamı %d > başlangıç %d — liste büyüyemez."
                     % (sum(DILSIZ_IZIN.values()), DILSIZ_BASLANGIC))
    for rel, n in sorted(DILSIZ_IZIN.items()):
        if dilsiz.get(rel, 0) < n:
            bilgi.append("ⓘ G6 %s: dilsiz %d < izin %d — mandal düşebilir" % (rel, dilsiz.get(rel, 0), n))

    # G8 — paket yüzeyi cihaz bölgesi / POSIX formatter kurmaz
    g8 = sorted((UYG / "SK" / "Paket").glob("*.swift")) + [UYG / "Components" / "Animations" / "PackRevealHost.swift"]
    if len(g8) < 7 or not all(p.is_file() for p in g8):
        return vakum("G8 paket dosyaları eksik (%d)" % len(g8))
    for p in g8:
        kod = yorumsuz(p.read_text(encoding="utf-8"))
        for m in re.finditer(r"\.formatted\(|NumberFormatter\(", kod):
            satir = kod.count("\n", 0, m.start()) + 1
            ihlal.append("G8 %s:%d `%s` — sayı seçili dilde `TrueScale`/`SKSayi` ile kurulur (KARAR 52 b)."
                         % (p.relative_to(UYG), satir, m.group(0)))

    # G7 — derlenmiş vektörler
    olcum, hata = g7_olcum()
    if olcum is None:
        ihlal.append("G7 ÖLÇÜLEMEDİ: " + hata)
    else:
        for ad, (en, tr) in G7_BEKLENEN.items():
            if ad not in olcum:
                ihlal.append("G7 %s: harness satırı yok (ölçülemedi = kırmızı)." % ad)
                continue
            o_en, o_tr, o_eski = olcum[ad]
            if (o_en, o_tr) != (en, tr):
                ihlal.append("G7 %s: EN %r TR %r — beklenen %r / %r" % (ad, o_en, o_tr, en, tr))
            if o_eski != o_en:
                ihlal.append("G7 %s: dilsiz eski çıktı %r ≠ EN %r (eski çıktı korunmadı)" % (ad, o_eski, o_en))

    if len(tuketici) < ASGARI_TUKETICI:
        return vakum("`goldBakiyesi`/`goldMetni` okuyan dosya %d < %d" % (len(tuketici), ASGARI_TUKETICI))

    for b in bilgi:
        print(b)
    if ihlal:
        print("🔴 GOLD BAKİYESİ — %d ihlal" % len(ihlal))
        for i in ihlal:
            print("   · " + i)
        return 1
    print(f"✅ GOLD BAKİYESİ TEK KAYNAK, TEK BİÇİM — {len(tuketici)} tüketici dosya · 0 = \"0\" · bilinmiyor = \"—\""
          f" · dilsiz TrueScale {sum(dilsiz.values())}/{sum(DILSIZ_IZIN.values())} izin · EN+TR vektör {len(G7_BEKLENEN)}/{len(G7_BEKLENEN)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
