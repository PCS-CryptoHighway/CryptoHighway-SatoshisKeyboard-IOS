"""
API ÜRETİM ADRESİ NÖBETİ (2026-09-23, M1-B birleşim · denetim #1 kalıntısı)

`APIConfig` Release'te adres boşsa ÜRETİME düşüyordu ve onu yalnız
`scripts/testflight.sh`in kapısı tutuyordu — Xcode Organizer'dan alınan arşiv
kapıdan geçmez. Çare kodda: yedek YOK, adres yoksa `APIConfig.adres == nil`
ve uygulama OFFLINE açılır; üretim adresi M9'da build-config'ten gelir.
Bu nöbet o çarenin geri sökülmesini yakalar.

Ölçer (yorumlar sökülür):
  Y1 · `struct APIConfig` gövdesinde HİÇBİR adres dizgesi yok (`"http…"`,
       `"ws…"`) — yedek, hangi adres olursa olsun, kara listeye dönüştür.
  Y2 · `APIConfig.gomuluAdres` `URL?` ve bir `return nil` yolu var (boş = OFFLINE);
       `adres` = keşif ?? gömülü (2026-09-28, `sunucu_kesfi_guard` K5).
  Y3 · `CryptoHighway/**/*.swift` içinde üretim API'si yok: `api.cryptohighway.app`
       (büyük/küçük harf, sondaki nokta dahil), ham üretim IP'si `56.228.79.197`,
       ya da herhangi bir `*.cryptohighway.app` ALT ALANINA giden adres dizgesi.
       İstisna (yazılı): alt alansız site kökü `https://cryptohighway.app/…` —
       paylaşım bağlantısı, halka açık web sayfası; API değil.
  Y4 · `project.pbxproj`teki her `SK_API_BASE` değeri boş ya da
       `http://localhost:3000`; Info.plist `SKAPIBase` = `$(SK_API_BASE)`.
       (TestFlight'ın özel ağ adresi ortamdan gelir, projeye yazılmaz.)
Mutasyon: `python3 tools/numbers/api_uretim_adresi_mutasyon.py`
"""
from __future__ import annotations

import plistlib
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402

UYG = KOK / "CryptoHighway"
APICLIENT = UYG / "Service/Core/APIClient.swift"
PBX = KOK / "CryptoHighway.xcodeproj/project.pbxproj"
PLIST = UYG / "Info.plist"

URETIM = re.compile(r"api\.cryptohighway\.app|56\.228\.79\.197", re.I)
ALT_ALAN = re.compile(r"(?:https?|wss?)://(?:[a-z0-9-]+\.)+cryptohighway\.app", re.I)
ADRES_DIZGESI = re.compile(r'"\s*(?:https?|wss?)://', re.I)
IZINLI_API_BASE = {"", "http://localhost:3000"}


def govde(kod: str, bas: int) -> str:
    j = kod.find("{", bas)
    d, k = 0, j
    while k < len(kod):
        if kod[k] == "{":
            d += 1
        elif kod[k] == "}":
            d -= 1
            if d == 0:
                return kod[j:k + 1]
        k += 1
    return kod[j:]


def tara() -> tuple[int, list[str]]:
    hata: list[str] = []
    olcum = 0
    if not APICLIENT.is_file():
        return 0, [f"{APICLIENT.relative_to(KOK)} YOK — ölçülemedi"]
    kod = yorumsuz(APICLIENT.read_text(encoding="utf-8"))
    m = re.search(r"\bstruct\s+APIConfig\b", kod)
    if not m:
        return 0, ["`struct APIConfig` bulunamadı — ölçülemedi"]
    g = govde(kod, m.end())
    olcum += 1
    if ADRES_DIZGESI.search(g):
        satir = g[ADRES_DIZGESI.search(g).start():].split("\n", 1)[0]
        hata.append(f"Y1 · APIConfig gövdesinde adres dizgesi (yedek geri geldi): {satir.strip()}")
    olcum += 1
    # 2026-09-28 (sk-bonjour): taban artık iki katmanlı — `adres` keşif ?? gömülü
    # (`sunucu_kesfi_guard` K5), gömülü katman `gomuluAdres`. OFFLINE yolu
    # gömülü katmanın `nil`idir; keşif yalnız özel ağ IP'si üretir.
    gm = re.search(r"static\s+let\s+gomuluAdres\s*:\s*URL\?", g)
    if not gm:
        hata.append("Y2 · `static let gomuluAdres: URL?` yok — adres yokken OFFLINE yolu ölçülemiyor")
    elif "return nil" not in govde(g, gm.end()):
        hata.append("Y2 · `APIConfig.gomuluAdres` hiç `nil` dönmüyor — boş adres OFFLINE olmuyor")

    for f in sorted(UYG.rglob("*.swift")):
        k = yorumsuz(f.read_text(encoding="utf-8", errors="ignore"))
        olcum += 1
        for desen, ne in ((URETIM, "üretim API'si"), (ALT_ALAN, "*.cryptohighway.app alt alanı")):
            for x in desen.finditer(k):
                satir = k.count("\n", 0, x.start()) + 1
                hata.append(f"Y3 · {f.relative_to(KOK)}:{satir} {ne}: `{x.group(0)}`")

    if not PBX.is_file() or not PLIST.is_file():
        return olcum, hata + ["Y4 · pbxproj ya da Info.plist YOK — ölçülemedi"]
    degerler = re.findall(r'^\s*SK_API_BASE = (.*?);\s*$', PBX.read_text(encoding="utf-8"), re.M)
    if not degerler:
        hata.append("Y4 · pbxproj'te `SK_API_BASE` yok — ölçülemedi")
    for d in degerler:
        olcum += 1
        v = d.strip().strip('"')
        if v not in IZINLI_API_BASE:
            hata.append(f"Y4 · pbxproj `SK_API_BASE = {d}` — projede yalnız boş (OFFLINE) ya da localhost (Debug)")
    plist = plistlib.loads(PLIST.read_bytes())
    olcum += 1
    if plist.get("SKAPIBase") != "$(SK_API_BASE)":
        hata.append(f"Y4 · Info.plist `SKAPIBase` = {plist.get('SKAPIBase')!r} — `$(SK_API_BASE)` olmalı")
    return olcum, hata


def main() -> int:
    olcum, hata = tara()
    if hata:
        print("🔴 API ÜRETİM ADRESİ — kod üretime bakabilir (koruma kuralı 4):")
        for h in hata:
            print(f"   ✕ {h}")
        return 1
    if olcum < 100:
        print(f"🔴 VAKUM — yalnız {olcum} ölçüm; Swift taraması boş mu?")
        return 1
    print(f"✅ KODDA ÜRETİM ADRESİ YOK: APIConfig yedeksiz (boş = OFFLINE) · {olcum} ölçüm")
    return 0


sys.exit(main())
