#!/usr/bin/env python3
"""
ARENA NÖBETİ — düello + royale (M4 · I5-d, 2026-10-01)

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
Arena gerçek oyuncular arasında gerçek para (1.000 $ bankrol, batarya gold'u)
oynatır. Beş şey sessizce bozulabilir ve ekran "çalışıyor" görünmeye devam
eder: sahte rakip/koltuk, kopuştan sonra donan maç, bitiş yarışında yutulan
hata, iptalde görünmeyen iade, saniyede onlarca okuma.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  A1 ODA ÇİFTİ — `SK/Arena` içinde `subscribeSkOda(` çağıran her dosya
     `unsubscribeSkOda(` da çağırır; iki ekran `onAppear { vm.ac() }` +
     `onDisappear { vm.kapat() }` taşır, `kapat()` `unsubscribeSk()` çağırır
     (görünürken abone, kaybolurken çık — M4 notu §4.3).
  A2 YENİDEN BAĞLANMA — `RealTimeService.subscribeDesired()` `sk` sayacı
     açıksa `sk` konusunu ve maç odalarını (`skRooms:`) yeniden gönderir.
  A3 BOT YOK — `SK/Arena` içinde rakip/koltuk üreten hiçbir şey yok:
     `royaleBots` · `duelOpponent` · `botPnlPct` · `leagueLadder` ·
     `.random(` · `randomElement` · `shuffled` (§9 D6).
  A4 İPTAL + İADE — royale ekranı `CANCELLED` dalında `arena.royale.refund`
     satırını yazar; EN ve TR tablosunda satır var.
  A5 409 SÖZLEŞMESİ — Server `sk-arena` + terminal maç köprüsünün fırlattığı
     her 409/402 kodu `SKArenaHatasi.sinifla` içinde adıyla eşlenir;
     `MATCH_OVER` ve `MATCH_BUSY` zorunlu, `MATCH_BUSY` "yeniden dene" der
     (`yenidenDenenir`).
  A6 TİK BİRLEŞİR — iki VM `tikOku()` içinde `okumaUcusta` + `bekleyenOkuma`
     taşır (tik başına en çok bir uçuş; ≤ 1 okuma/s, §6).

VAKUM: dosya yoksa, sunucu bulunamazsa ya da sunucudan < 8 kod okunursa
YEŞİL DEMEZ (2).
Mutasyon: `python3 tools/numbers/sk_arena_mutasyon.py` (gölge kopyalarda).
"""
from __future__ import annotations

import argparse
import re
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
ARENA = KAYNAK / "SK/Arena"
SERVIS = KAYNAK / "Service/RealTime/RealTimeService.swift"
EN = KAYNAK / "Localization/en.lproj/SKArena.strings"
TR = KAYNAK / "Localization/tr.lproj/SKArena.strings"
YASAK_BOT = ["royaleBots", "duelOpponent", "botPnlPct", "leagueLadder", ".random(", "randomElement", "shuffled"]


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def govde(t: str, imza: str) -> str:
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("\n    }\n", i)
    return t[i:j] if j > 0 else t[i:]


def sunucu_kok() -> Path | None:
    r = subprocess.run(["bash", str(KOK / "tools/ortak/sunucu_koprusu.sh"), "--yol"],
                       capture_output=True, text=True)
    yol = r.stdout.strip()
    return Path(yol) if r.returncode == 0 and yol else None


def sunucu_kodlari(sunucu: Path) -> set[str]:
    kodlar: set[str] = set()
    dosyalar = list((sunucu / "src/features/sk-arena").glob("*.ts")) + [
        sunucu / "src/features/sk-arena/mac.baglam.ts",
        sunucu / "src/features/sk-terminal/terminal.service.ts",
    ]
    for p in dosyalar:
        if not p.is_file() or p.name.endswith(".rules.ts"):
            continue
        t = p.read_text(encoding="utf-8")
        for m in re.finditer(r"HttpError\(\s*(409|402)\b(.*?)\)\s*;?", t, flags=re.S):
            for k in re.findall(r"'([A-Z][A-Z_]{3,})'", m.group(2)):
                kodlar.add(k)
    return kodlar


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--arena", type=Path, default=ARENA, help="SK/Arena dizini (gölge olabilir)")
    ap.add_argument("--servis", type=Path, default=SERVIS)
    ap.add_argument("--en", type=Path, default=EN)
    ap.add_argument("--tr", type=Path, default=TR)
    a = ap.parse_args()

    dosyalar = {p.name: p for p in sorted(a.arena.glob("*.swift"))}
    gerekli = ["SKArenaService.swift", "SKArenaViewModel.swift", "SKArenaRoyaleViewModel.swift",
               "SKArenaDuelEkrani.swift", "SKArenaRoyaleEkrani.swift"]
    for ad in gerekli:
        if ad not in dosyalar:
            print(f"🔴 VAKUM: {a.arena}/{ad} yok")
            return 2
    for p in (a.servis, a.en, a.tr):
        if not p.is_file():
            print(f"🔴 VAKUM: {p} yok")
            return 2
    metin = {ad: yorumsuz(p.read_text(encoding="utf-8")) for ad, p in dosyalar.items()}
    kirmizi: list[str] = []
    olcum: list[str] = []

    # A1 — oda çifti + görünürlük
    cift = 0
    for ad, t in metin.items():
        if "subscribeSkOda(" in t:
            cift += 1
            if "unsubscribeSkOda(" not in t:
                kirmizi.append(f"A1 ODADAN ÇIKILMIYOR: {ad} `subscribeSkOda(` çağırıyor, `unsubscribeSkOda(` yok")
    if cift < 2:
        kirmizi.append(f"A1 VAKUM: maç odasına abone olan VM sayısı {cift} < 2 (düello + royale)")
    for ad in ("SKArenaDuelEkrani.swift", "SKArenaRoyaleEkrani.swift"):
        t = metin[ad]
        if not re.search(r"\.onAppear\s*\{[^}]*vm\.ac\(\)", t) or not re.search(r"\.onDisappear\s*\{\s*vm\.kapat\(\)", t):
            kirmizi.append(f"A1 GÖRÜNÜRLÜK: {ad} `onAppear {{ vm.ac() }}` + `onDisappear {{ vm.kapat() }}` taşımıyor")
    for ad in ("SKArenaViewModel.swift", "SKArenaRoyaleViewModel.swift"):
        g = govde(metin[ad], "func kapat()")
        if "unsubscribeSk()" not in g or "odadanCik()" not in g:
            kirmizi.append(f"A1 KAPANIŞ: {ad} `kapat()` odadan çıkıp `unsubscribeSk()` çağırmıyor")
    olcum.append(f"{cift} VM oda çifti")

    # A2 — yeniden bağlanma niyeti
    s = yorumsuz(a.servis.read_text(encoding="utf-8"))
    sd = govde(s, "private func subscribeDesired()")
    if not sd or "desiredSkSayaci > 0" not in sd or "skRooms:" not in sd:
        kirmizi.append("A2 KOPUŞTAN SONRA DONAR: `subscribeDesired()` `sk` konusunu ve maç odalarını yeniden göndermiyor")
    for imza in ("public func subscribeSkOda(", "public func unsubscribeSkOda("):
        if imza not in s:
            kirmizi.append(f"A2 ODA API'si yok: `{imza}`")

    # A3 — bot yok
    for ad, t in metin.items():
        for y in YASAK_BOT:
            if y in t:
                kirmizi.append(f"A3 SAHTE OYUNCU: {ad} `{y}` içeriyor — rakip/koltuk yalnız sunucunun satırı")

    # A4 — iptal + iade satırı
    re_ = metin["SKArenaRoyaleEkrani.swift"]
    if '"CANCELLED"' not in re_ or '"arena.royale.refund"' not in re_:
        kirmizi.append("A4 İADE GÖRÜNMÜYOR: royale ekranı `CANCELLED` dalında `arena.royale.refund` satırını yazmıyor")
    for p in (a.en, a.tr):
        if not re.search(r'^"arena\.royale\.refund" = "[^"]+";', p.read_text(encoding="utf-8"), flags=re.M):
            kirmizi.append(f"A4 İADE METNİ YOK: {p.parent.name}/{p.name}")

    # A5 — 409 sözleşmesi
    srv = sunucu_kok()
    if srv is None:
        print("🔴 VAKUM: sunucu bulunamadı (tools/ortak/sunucu_koprusu.sh --yol)")
        return 2
    kodlar = sunucu_kodlari(srv)
    if len(kodlar) < 8:
        print(f"🔴 VAKUM: sunucudan yalnız {len(kodlar)} arena kodu okundu ({srv.name})")
        return 2
    sinifla = govde(metin["SKArenaService.swift"], "static func sinifla(")
    for k in sorted(kodlar | {"MATCH_OVER", "MATCH_BUSY"}):
        if f'"{k}"' not in sinifla:
            kirmizi.append(f"A5 KOD EŞLENMEMİŞ: sunucu `{k}` döner, `SKArenaHatasi.sinifla` adıyla eşlemiyor")
    yd = re.search(r"var yenidenDenenir: Bool \{([^}]*)\}", metin["SKArenaService.swift"])
    if not yd or ".macMesgul" not in yd.group(1):
        kirmizi.append("A5 MATCH_BUSY: `yenidenDenenir` `.macMesgul`u kapsamıyor — oyuncuya 'yeniden dene' denmez")
    olcum.append(f"{len(kodlar)} sunucu kodu ({srv.name})")

    # A6 — tik birleşir
    for ad in ("SKArenaViewModel.swift", "SKArenaRoyaleViewModel.swift"):
        g = govde(metin[ad], "private func tikOku()")
        ertele = re.search(r"if okumaUcusta \{\s*bekleyenOkuma = true\s*return\s*\}", g)
        bosalt = re.search(r"if bekleyenOkuma \{\s*bekleyenOkuma = false\s*tikOku\(\)", g)
        if not ertele or not bosalt or "okumaUcusta = true" not in g:
            kirmizi.append(f"A6 TİK BİRLEŞMİYOR: {ad} `tikOku()` tek uçuş + bekleyen okuma taşımıyor")

    if kirmizi:
        for k in kirmizi:
            print("🔴 " + k)
        return 1
    print(f"✅ ARENA: oda çifti · yeniden bağlanma · bot yok · iade satırı · 409 sözleşmesi · tik birleşir — {cift} VM oda çifti · {len(kodlar)} sunucu kodu ({srv.name}) · {len(dosyalar)} dosya")
    return 0


if __name__ == "__main__":
    sys.exit(main())
