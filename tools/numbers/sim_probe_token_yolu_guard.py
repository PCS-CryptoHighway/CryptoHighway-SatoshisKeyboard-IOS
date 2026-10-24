#!/usr/bin/env python3
"""
SİM PROBE TOKEN YOLU NÖBETİ — "probe, koştuğu ağaçtan mı token okuyor?"
(2026-10-24, Blok 441-I)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`scripts/mint-sim-token.sh` (sunucu deposu) token'ı SABİT bir yola yazar:
`$HOME/Documents/CryptoHighwayIOS/.sim-token` — o yol bu makinede ANA IOS
klasörüne symlink'tir. `scripts/sim-probe.sh` ise `<koştuğu ağaç>/.sim-token`
okur. Ana IOS'tan koşunca iki yol çakışır ve araç "çalışır"; bir worktree'den
koşunca mint ana IOS'a yazar, probe worktree'de arar → `cat` düşer, kare yok
(iOS 433 raporu: 4 adımın 2'sinde düşüş).

Kusurun şekli [[feedback_vakum_basari]]: araç yalnız TEK yerden koşulduğu
için cevap her koşuda doğruydu.

═══ NE ÖLÇER ════════════════════════════════════════════════════════════════
Gerçek düzenin birebir taklidi geçici bir klasörde kurulur:

    <kök>/ANA/            ← ana IOS (scripts/ + CryptoHighway/*.swift)
    <kök>/WT/             ← kardeş worktree (aynı içerik)
    <kök>/<betiğin MINT= satırındaki göreli yol>  (sahte mint)
    <ev>/Documents/CryptoHighwayIOS → <kök>/ANA   (symlink, gerçekteki gibi)

Sahte mint gerçeğinin SÖZLEŞMESİNİ taşır: sabit yola yazar, `→ <yol>` basar.
Sahte `xcrun`/`sips`/`sleep` PATH başına konur; `xcrun simctl launch`
argümanlarını kayda geçer. Her iki ağaçtan, token YOKKEN koşulur ve şunlar
istenir:
  1. çıkış 0 ve `4/4` satırı (kare çekildi),
  2. kare `<koşan ağaç>/karne/probe/<rota>.png` altında,
  3. launch'a giden `-fbCustomToken` değeri mint'in bastığı değere EŞİT
     (dosya var olması yetmez — doğru token uygulamaya gitmeli).
İki ağacın sonucu birebir aynı olmalı.

Gerçek simülatöre, gerçek mint'e, ağa DOKUNMAZ; token sahte ve sabittir.
"""
import os
import re
import shutil
import stat
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
BETIKLER = ("scripts/sim-probe.sh", "scripts/tazelik-kapisi.sh")
ROTA = "store"
# JWT biçimli sahte değer: üç nokta-ayrık parça, ≥200 bayt (probe'un kapısı).
SAHTE_TOKEN = "e30." + "a" * 240 + ".sig"

SAHTE_XCRUN = r"""#!/bin/bash
# simctl alt komutları — gerçek simülatöre dokunmaz.
KAYIT="${SAHTE_KAYIT:?}"
[ "$1" = "simctl" ] || exit 1
shift
case "$1" in
  list) echo "    Sahte (00000000-0000-0000-0000-000000000001) (Booted)";;
  get_app_container) echo "$SAHTE_APP";;
  launch) shift; printf '%s\n' "$@" > "$(mktemp "$KAYIT.launch.XXXXXX")";;
  io) echo "PNG" > "$4";;
  *) :;;
esac
exit 0
"""

SAHTE_MINT = r"""#!/bin/bash
# Gerçek mint'in sözleşmesi: SABİT yola yazar, `→ <yol>` basar.
OUT="$HOME/Documents/CryptoHighwayIOS/.sim-token"
printf '%s' "$SAHTE_TOKEN_DEGERI" > "$OUT"
echo "== TOKEN OK == sahte · JWT 3 parça"
echo "   → $OUT  (git-dışı; token ekrana BASILMADI)"
"""


def yaz_calisir(yol: Path, metin: str) -> None:
    yol.parent.mkdir(parents=True, exist_ok=True)
    yol.write_text(metin)
    yol.chmod(yol.stat().st_mode | stat.S_IXUSR | stat.S_IXGRP | stat.S_IXOTH)


def agac_kur(hedef: Path) -> None:
    for b in BETIKLER:
        kaynak = KOK / b
        if not kaynak.is_file():
            raise FileNotFoundError(kaynak)
        (hedef / b).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(kaynak, hedef / b)
    sw = hedef / "CryptoHighway" / "A.swift"
    sw.parent.mkdir(parents=True, exist_ok=True)
    sw.write_text("// sahte kaynak\n")
    os.utime(sw, (1_000_000_000, 1_000_000_000))  # ikiliden ESKİ → tazelik geçer


def kos(agac: Path, ortam: dict, kayit: Path) -> dict:
    for f in kayit.parent.glob(kayit.name + ".launch.*"):
        f.unlink()
    p = subprocess.run(["bash", str(agac / "scripts/sim-probe.sh"), ROTA],
                       cwd=agac, env=ortam, capture_output=True, text=True, timeout=60)
    kare = agac / "karne" / "probe" / f"{ROTA}.png"
    tokenlar = set()
    for f in sorted(kayit.parent.glob(kayit.name + ".launch.*")):
        satirlar = f.read_text().splitlines()
        for i, s in enumerate(satirlar):
            if s == "-fbCustomToken" and i + 1 < len(satirlar):
                tokenlar.add(satirlar[i + 1])
    return {
        "cikis": p.returncode,
        "dort": "== 4/4" in p.stdout,
        "kare": kare.is_file(),
        "token_dogru": tokenlar == {SAHTE_TOKEN},
        "token_sayisi": len(tokenlar),
        "son": (p.stdout + p.stderr).strip().splitlines()[-3:],
    }


def main() -> int:
    for b in BETIKLER:
        if not (KOK / b).is_file():
            print(f"🔴 SİM PROBE TOKEN YOLU: betik yok — {b} (ölçülemedi, kırmızı)")
            return 1
    m = re.search(r'^\s*MINT="\$IOS_DIR/\.\./([^"$]+)"', (KOK / BETIKLER[0]).read_text(), re.M)
    if not m:
        print("🔴 SİM PROBE TOKEN YOLU: `MINT=\"$IOS_DIR/../…\"` satırı bulunamadı "
              "(ölçülemedi, kırmızı)")
        return 1
    mint_goreli = m.group(1)
    with tempfile.TemporaryDirectory(prefix="probe-token-") as gecici:
        g = Path(gecici)
        kok, ev, bin_ = g / "kok", g / "ev", g / "bin"
        ana, wt = kok / "ANA", kok / "WT"
        agac_kur(ana)
        agac_kur(wt)
        # Mint'in yeri betiğin KENDİ `MINT=` satırından okunur: sabit yazılsaydı
        # betik yolu değiştirdiğinde nöbet eski yolu taklit eder, boşlukta geçerdi.
        yaz_calisir(kok / mint_goreli, SAHTE_MINT)
        (ev / "Documents").mkdir(parents=True)
        (ev / "Documents" / "CryptoHighwayIOS").symlink_to(ana)
        app = g / "Sahte.app"
        app.mkdir()
        (app / "Sahte").write_text("ikili")  # mtime = şimdi > kaynak
        yaz_calisir(bin_ / "xcrun", SAHTE_XCRUN)
        yaz_calisir(bin_ / "sips", "#!/bin/bash\nexit 0\n")
        yaz_calisir(bin_ / "sleep", "#!/bin/bash\nexit 0\n")
        kayit = g / "kayit"
        ortam = {
            "PATH": f"{bin_}:/usr/bin:/bin:/usr/sbin:/sbin",
            "HOME": str(ev),
            "SAHTE_KAYIT": str(kayit),
            "SAHTE_APP": str(app),
            "SAHTE_TOKEN_DEGERI": SAHTE_TOKEN,
            "LANG": "en_US.UTF-8",
            "LC_ALL": "en_US.UTF-8",
        }

        # Sıra bilinçli: önce WORKTREE (mint'in yazdığı yerde henüz token yok,
        # kusurun en çıplak hâli), sonra ANA.
        sonuc = {"worktree": kos(wt, ortam, kayit)}
        for f in (ana / ".sim-token", wt / ".sim-token"):
            f.unlink(missing_ok=True)
        sonuc["ana"] = kos(ana, ortam, kayit)

    kirmizi = []
    for ad, s in sonuc.items():
        if not (s["cikis"] == 0 and s["dort"] and s["kare"] and s["token_dogru"]):
            kirmizi.append(ad)
            print(f"🔴 SİM PROBE TOKEN YOLU — {ad} ağacından koşu DÜŞTÜ: "
                  f"çıkış {s['cikis']} · 4/4 {s['dort']} · kare {s['kare']} · "
                  f"launch token doğru {s['token_dogru']} ({s['token_sayisi']} farklı)")
            for satir in s["son"]:
                print(f"     | {satir}")
    ozet = {k: {x: v for x, v in s.items() if x != "son"} for k, s in sonuc.items()}
    if not kirmizi and ozet["worktree"] != ozet["ana"]:
        kirmizi.append("fark")
        print(f"🔴 SİM PROBE TOKEN YOLU — iki ağacın sonucu FARKLI: {ozet}")
    if kirmizi:
        print("   Token yolu koşulan ağaçtan türetilmeli; mint'in yazdığı yer "
              "(`→ <yol>`) probe'un okuduğu yere taşınmalı.")
        return 1
    print(f"✅ SİM PROBE TOKEN YOLU TEMİZ — {len(sonuc)} ağaç · "
          f"{sum(s['kare'] for s in sonuc.values())} kare · "
          f"{sum(s['token_sayisi'] for s in sonuc.values())} doğru token")
    print("   · ana IOS ve kardeş worktree'den, token YOKKEN: çıkış 0 · 4/4 · kare koşan ağaçta")
    print("   · launch `-fbCustomToken` = mint'in bastığı değer (iki ağaçta birebir)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
