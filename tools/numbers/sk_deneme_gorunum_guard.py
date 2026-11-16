#!/usr/bin/env python3
"""
SK DENEME GÖRÜNÜMÜ NÖBETİ — sunucu denemesi üst çubukta (Blok 267 · T3)
══════════════════════════════════════════════════════════════════════════════

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
Server `GET /sk/path › trial` (`DenemeDurumu`, deneme.service.ts) ilk 30
dakikayı sunucunun saatiyle tutar. iOS bu alanı okumuyordu: çip sabit GUIDE,
dürtü `trial` yolu tazelemiyordu. Web `w-trial-221` (`src/store/sunucu/
deneme.ts`) ile AYNI kural (IOS-RN-TRIAL-MIMARI-NOTU.md §4 · §6 · §9 T3):
faz `yok → canli → bitiyor → bitti`, `replay`; ilk cevapta sinema yok; kalan
oyun saatiyle. RN ikizi (Blok 268) aynı vektörü (`deneme_gecis_vektor.json`)
bayt bayt kopyalar — iki istemci aynı girdiden aynı geçişi üretir.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  S  DTO = SUNUCU — `SKDenemeDurumuDTO` alanları Server `DenemeDurumu`
     arayüzünün alanlarıyla birebir; `unlocked`/`next` öğesi {tier, plus,
     atMs}; `replay` {allowedToday, tier, tiers}; klavye alanları
     `SkKeyboardDTO`nun alt kümesi; `SKYolDurumuDTO.trial` OPSİYONEL (eski
     sunucu kırılmaz). Server kökü `sunucu_koprusu.sh --yol`
     (`SK_SUNUCU_WORKTREE`).
  G1 İLK CEVAPTA GÖSTERİM YOK · G2 yeni tier ∧ atMs>0 → tek açılım ·
  G3 `ended` false→true → bitiş · G4 replay klavyesi doğdu/düştü —
     fikstür: saf `SKDenemeKurali.gecis` ortak vektörle swiftc'de KOŞAR;
     servis her `/sk/path` cevabını `gecis`ten geçirir.
  G5 `trial` null / 404 / offline → çip GUIDE — fikstür (`cip` nil) + çip
     trial'ı yalnız `SKIlerlemeServisi.ortak.yol.veri?.trial`dan okur ve
     `cip` nil iken bugünkü `sk.bar.guide` dalını çizer; açılışta bir kez
     `/sk/path` okutur (`.task`, yoklama değil).
  G6 DÜRTÜ `trial` → `/sk/path` — saf `SKCuzdanDurtusu.yolTazeler` (yalnız
     "trial") + bağ `SKIlerlemeServisi.ortak.yenile()` çağırır.
  G7 KALAN OYUN SAATİYLE — fikstür (−90 sn kayma vektörü) + çip şimdiyi
     `SKDenemeKurali.oyunSimdiMs(cihazEpochMs: … kaynak.cihazEpochMs,
     sunucuFarkiMs: … saat.sunucuFarkiMs)` ile alır (`Date()` değil).
  Z  TEK ZAMANLAYICI — servis bir sonraki an (`siradakiAnMs`) için tek
     `Task.sleep` kurar; her cevapta önce `cancel()`; yoklama döngüsü
     (`while`) yok; aynı an bir kez sorulur.
  D  SÖZ — EN `sk.bar.trial` / `.ends` / `.aria` web `appbar:trial*` ile
     aynı metin (web `origin/w-trial-221`, yoksa `origin/main`); TR üç satır
     onay 21'de ONAY (DENETIM-TR-ONAY-21 §C): TR = web `tr/appbar.json`
     bayt bayt ve satır `tools/i18n/deneme267_onaysiz_tr.txt` defterine
     DÖNMEZ (ters kural; KARAR 81 · 23).

⚠ ÖLÇMEDİĞİ: canlı sunucu denemesinin ekranda koştuğunu (`SK_TRIAL_ENABLED`
  dev'de kapalı, Reader 0α) ve sinemaları (T5).
⚠ VAKUM: dosya, sunucu ya da swiftc yoksa 1 (bakılamayan temiz değil).
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
GORUNUM = KAYNAK / "SK/Rehber/SKDenemeGorunumu.swift"
DURTU = KAYNAK / "Service/RealTime/SKCuzdanDurtusu.swift"
BAG = KAYNAK / "Service/RealTime/SKCuzdanDurtusuBagi.swift"
SERVIS = KAYNAK / "SK/Servis/SKIlerlemeServisi.swift"
USTBAR = KAYNAK / "SK/Kabuk/SKUstBar.swift"
EN = KAYNAK / "Localization/en.lproj/Localizable.strings"
TR = KAYNAK / "Localization/tr.lproj/Localizable.strings"
PROBE = Path(__file__).resolve().parent / "sk_deneme_gorunum_probe.swift"
VEKTOR = Path(__file__).resolve().parent / "deneme_gecis_vektor.json"
DEFTER = KOK / "tools/i18n/deneme267_onaysiz_tr.txt"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
YASALAR = ("S", "G1", "G2", "G3", "G4", "G5", "G6", "G7", "Z", "D")
ANAHTARLAR = {"sk.bar.trial": "trial", "sk.bar.trial.ends": "trial.ends", "sk.bar.trial.aria": "trial.aria"}


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def govde(t: str, imza: str, kapanis: str = "\n    }\n") -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find(kapanis, i)
    return t[i:j if j > 0 else len(t)]


def swift_alanlari(t: str, yapi: str) -> list[str] | None:
    m = re.search(r"struct " + yapi + r"\b[^{]*\{(.*?)\n\}", t, flags=re.S)
    return re.findall(r"^\s*let (\w+)\s*:", m.group(1), flags=re.M) if m else None


def ts_alanlari(govdesi: str) -> list[str]:
    """Üst düzey alan adları (iç içe `{}` atlanır)."""
    adlar, derinlik, satir = [], 0, ""
    for ch in govdesi:
        if ch == "{":
            derinlik += 1
        elif ch == "}":
            derinlik -= 1
        if derinlik == 0 and ch in ";\n":
            m = re.match(r"\s*(?:readonly\s+)?(\w+)\??\s*:", satir)
            if m:
                adlar.append(m.group(1))
            satir = ""
        elif derinlik == 0:
            satir += ch
    return adlar


def sunucu_kok() -> Path | None:
    r = subprocess.run(["bash", str(KOK / "tools/ortak/sunucu_koprusu.sh"), "--yol"], capture_output=True, text=True)
    return Path(r.stdout.strip()) if r.returncode == 0 and r.stdout.strip() else None


def strings(p: Path) -> dict[str, str]:
    return dict(re.findall(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', p.read_text(encoding="utf-8"), flags=re.M))


def web_appbar(dil: str = "en") -> dict | None:
    for ref in ("origin/w-trial-221", "origin/main"):
        # Push kancası GIT_DIR/GIT_INDEX_FILE sızdırır: komşu depoyu okurken temizlenir.
        env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
        r = subprocess.run(["git", "-C", str(KOK.parent / "CryptoHighwayApp"), "show", f"{ref}:src/i18n/{dil}/appbar.json"],
                           capture_output=True, text=True, env=env)
        if r.returncode == 0:
            d = json.loads(r.stdout)
            if all(k in d for k in ANAHTARLAR.values()):
                return d
    return None


def fikstur(yasa: dict[str, list[str]]) -> str:
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-deneme-") as d:
        cikti = Path(d) / "probe"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(GORUNUM), str(DURTU), str(PROBE),
                                "-o", str(cikti)], capture_output=True, text=True, env=env, timeout=300)
        if derle.returncode != 0:
            son = (derle.stderr.strip().splitlines() or ["?"])[-1]
            for y in ("G1", "G2", "G3", "G4", "G5", "G6", "G7"):
                yasa[y].append(f"fikstür derlenmedi: {son[:160]}")
            return "derlenmedi"
        kos = subprocess.run([str(cikti), str(VEKTOR)], capture_output=True, text=True, timeout=60)
    m = re.search(r"IDDIA (\d+) DUSEN (\d+)", kos.stdout)
    if kos.returncode != 0 or not m:
        for y in ("G1", "G2", "G3", "G4", "G5", "G6", "G7"):
            yasa[y].append(f"probe çöktü (çıkış {kos.returncode})")
        return "çöktü"
    for l in kos.stdout.splitlines():
        l = l.strip()
        mm = re.match(r"✕ (G\d)\b", l)
        if mm and mm.group(1) == "G0":
            # Vektör DTO'ya çözülemedi: alan adları sunucu şeklinden ayrıştı (S) — G'ler ölçülemedi.
            for y in ("S", "G1", "G2", "G3", "G4", "G5", "G7"):
                yasa[y].append("fikstür: vektör DTO'ya çözülemedi")
        elif mm and mm.group(1) in yasa:
            yasa[mm.group(1)].append("fikstür: " + l[2:])
    for y in ("G1", "G2", "G3", "G4", "G5", "G6", "G7"):
        if not re.search(r"^✓ " + y + r"\b", kos.stdout, flags=re.M) and not yasa[y]:
            yasa[y].append("vektörde iddia yok")
    return f"{m.group(1)} iddia, {m.group(2)} düşen"


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    for p in (GORUNUM, DURTU, BAG, SERVIS, USTBAR, EN, TR, PROBE, VEKTOR, DEFTER):
        if not p.is_file():
            print(f"🔴 DENEME GÖRÜNÜMÜ: VAKUM — {p.relative_to(KOK)} yok; bakılamayan temiz sayılmaz.")
            print(f"   ✕ S VAKUM: {p.name} yok")
            return 1
    gor = yorumsuz(GORUNUM.read_text(encoding="utf-8"))
    servis = yorumsuz(SERVIS.read_text(encoding="utf-8"))
    bag = yorumsuz(BAG.read_text(encoding="utf-8"))
    ustbar = yorumsuz(USTBAR.read_text(encoding="utf-8"))
    durtu = yorumsuz(DURTU.read_text(encoding="utf-8"))

    # ── S · DTO = Server DenemeDurumu ─────────────────────────────────────
    sk = sunucu_kok()
    deneme = sk / "src/features/sk-ilerleme/deneme.service.ts" if sk else None
    klavye = sk / "src/features/sk-klavye/klavye.service.ts" if sk else None
    if not deneme or not deneme.is_file() or not klavye.is_file():
        yasa["S"].append(f"ÖLÇÜLEMEDİ: Server kaynağı okunamadı ({sk})")
    else:
        dt = deneme.read_text(encoding="utf-8")
        m = re.search(r"export interface DenemeDurumu \{(.*?)\n\}", dt, flags=re.S)
        km = re.search(r"export interface SkKeyboardDTO \{(.*?)\n\}", klavye.read_text(encoding="utf-8"), flags=re.S)
        if not m or not km:
            yasa["S"].append("Server `DenemeDurumu`/`SkKeyboardDTO` arayüzü bulunamadı")
        else:
            g = re.sub(r"/\*.*?\*/|//[^\n]*", "", m.group(1), flags=re.S)
            sunucu = ts_alanlari(g)
            acilim = re.findall(r"(\w+):", re.search(r"unlocked:\s*Array<\{([^}]*)\}>", g).group(1))
            nxt = re.findall(r"(\w+):", re.search(r"next:\s*\{([^}]*)\}", g).group(1))
            rep = re.findall(r"(\w+):", re.search(r"replay:\s*\{([^}]*)\}", g).group(1))
            kb = ts_alanlari(re.sub(r"/\*.*?\*/|//[^\n]*", "", km.group(1), flags=re.S))
            for yapi, bek in (("SKDenemeDurumuDTO", sunucu), ("SKDenemeAcilimDTO", acilim), ("SKDenemeReplayDTO", rep)):
                a = swift_alanlari(gor, yapi)
                if a is None or sorted(a) != sorted(bek):
                    yasa["S"].append(f"`{yapi}` {a} ≠ Server {bek}")
            if sorted(acilim) != sorted(nxt):
                yasa["S"].append(f"Server `unlocked` {acilim} ≠ `next` {nxt} — iOS tek DTO varsayıyor")
            k = swift_alanlari(gor, "SKDenemeKlavyesiDTO")
            if k is None or not set(k) <= set(kb) or not {"id", "tier", "plus", "trialEndsAt"} <= set(k):
                yasa["S"].append(f"`SKDenemeKlavyesiDTO` {k} `SkKeyboardDTO` alt kümesi değil")
            for satir in m.group(1).splitlines():
                if re.match(r"\s*(unlocked|keyboards):", satir) is None and "Array<" in satir:
                    yasa["S"].append(f"beklenmeyen dizi alanı: {satir.strip()}")
    yol = re.search(r"struct SKYolDurumuDTO\b[^{]*\{(.*?)\n\}", servis, flags=re.S)
    if not yol or not re.search(r"^\s*let trial: SKDenemeDurumuDTO\?\s*$", yol.group(1), flags=re.M):
        yasa["S"].append("`SKYolDurumuDTO.trial: SKDenemeDurumuDTO?` (opsiyonel) yok")
    if re.search(r"^\s*import\s+(?!Foundation\b)\w+", gor, flags=re.M):
        yasa["S"].append("`SKDenemeGorunumu.swift` Foundation dışı modül içe aktarıyor (saf kalmalı)")

    fikstur_ozet = fikstur(yasa)

    # ── G1–G4 · servis her cevabı dedektörden geçirir ────────────────────
    if "SKDenemeKurali.gecis(onceki:" not in servis:
        for y in ("G1", "G2", "G3", "G4"):
            yasa[y].append("servis `/sk/path` cevabını `SKDenemeKurali.gecis` dedektöründen geçirmiyor")

    # ── G5 · çip ─────────────────────────────────────────────────────────
    parcalar = [govde(ustbar, imza) for imza in ("private var rehberCipi: some View {",
                                                 "private func denemeCipi(", "private var rehberYazisi: some View {")]
    cip = None if any(p is None for p in parcalar) else "\n".join(parcalar)
    if cip is not None and ".task { await SKIlerlemeServisi.ortak.yenile() }" not in parcalar[0]:
        yasa["G5"].append("çip açılışta `/sk/path` okutmuyor (`.task { await SKIlerlemeServisi.ortak.yenile() }`)")
    if cip is None:
        yasa["G5"].append("`rehberCipi` / `denemeCipi` / `rehberYazisi` yok")
    else:
        for parca, neden in (("SKIlerlemeServisi.ortak.yol.veri?.trial", "trial'ı `yol.veri?.trial`dan okumuyor"),
                             ("SKDenemeKurali.cip(", "`SKDenemeKurali.cip` sormuyor"),
                             ('"sk.bar.guide"', "GUIDE dalı kalktı (eksiltme)"),
                             ("SKSayacTakvimi(.countdown(deadline:", "saat `SKSayacTakvimi(.countdown(deadline:))` (CountdownCadence) değil"),
                             (".rdlYazi(.rozet)", "rol rozet (`rdlYazi(.rozet)`) değil")):
            if parca not in cip:
                yasa["G5"].append(f"çip {neden}")
        # ── G7 · çip şimdisi oyun saatinden ──────────────────────────────
        if "SKDenemeKurali.oyunSimdiMs(cihazEpochMs: SKOyunSaati.ortak.kaynak.cihazEpochMs, " \
           "sunucuFarkiMs: SKOyunSaati.ortak.saat.sunucuFarkiMs)" not in re.sub(r"\s+", " ", cip):
            yasa["G7"].append("çip şimdiyi oyun saatinden (`SKOyunSaati.ortak` kaynak + sunucu farkı) almıyor")
        if re.search(r"\bDate\(\)", cip):
            yasa["G7"].append("çipte `Date()` — cihaz saati")

    # ── G6 · dürtü ───────────────────────────────────────────────────────
    if not re.search(r'static func yolTazeler\(_ sebep: String\) -> Bool \{\s*sebep == "trial"\s*\}', durtu):
        yasa["G6"].append("`SKCuzdanDurtusu.yolTazeler` yalnız \"trial\" değil")
    if not re.search(r"\.filter\(\s*SKCuzdanDurtusu\.yolTazeler\s*\)", bag) or \
            "SKIlerlemeServisi.ortak.yenile()" not in bag:
        yasa["G6"].append("bağ `trial` dürtüsünde `SKIlerlemeServisi.ortak.yenile()` çağırmıyor")

    # ── Z · tek zamanlayıcı ──────────────────────────────────────────────
    z = govde(servis, "private func zamanla(")
    if z is None:
        yasa["Z"].append("`zamanla(` yok")
    else:
        if "zamanlayici?.cancel()" not in z or z.count("Task.sleep") != 1 or re.search(r"\bwhile\b|repeat\s*\{", z):
            yasa["Z"].append("zamanlayıcı tek `Task.sleep` + önce `cancel()` değil ya da döngü var")
        if "sonSorulanAnMs" not in z:
            yasa["Z"].append("aynı an birden çok kez sorulabiliyor (`sonSorulanAnMs` yok)")
    if servis.count("zamanla(") < 2:
        yasa["Z"].append("servis `/sk/path` cevabından sonra `zamanla(` çağırmıyor")

    # ── D · söz ──────────────────────────────────────────────────────────
    en, tr = strings(EN), strings(TR)
    web = web_appbar()
    web_tr = web_appbar("tr")
    defter = {x.split("#", 1)[0].strip() for x in DEFTER.read_text(encoding="utf-8").splitlines()} - {""}
    if web is None:
        yasa["D"].append("ÖLÇÜLEMEDİ: web `appbar.json` (trial*) okunamadı")
    for anahtar, w in ANAHTARLAR.items():
        if web is not None and en.get(anahtar) != web[w]:
            yasa["D"].append(f"EN `{anahtar}` {en.get(anahtar)!r} ≠ web `appbar:{w}` {web[w]!r}")
        if not tr.get(anahtar):
            yasa["D"].append(f"TR `{anahtar}` yok")
        if web_tr is None:
            yasa["D"].append("ÖLÇÜLEMEDİ: web `tr/appbar.json` (trial*) okunamadı")
        elif tr.get(anahtar) != web_tr[w]:
            yasa["D"].append(f"TR `{anahtar}` {tr.get(anahtar)!r} ≠ web TR `appbar:{w}` {web_tr[w]!r} (onay 21)")
        if anahtar in defter:
            yasa["D"].append(f"TR `{anahtar}` onay 21'de ONAY'landı, onaysız deftere döndü")
    if cip is not None:
        for anahtar in ANAHTARLAR:
            if f'"{anahtar}"' not in cip:
                yasa["D"].append(f"çip `{anahtar}` okumuyor")

    kirmizi = [(y, l) for y, l in yasa.items() if l]
    print(f"ⓘ DENEME GÖRÜNÜMÜ: fikstür {fikstur_ozet} · Server kökü {sk}")
    if kirmizi:
        print(f"🔴 DENEME GÖRÜNÜMÜ: {len(kirmizi)} yasa kırık")
        for y, l in kirmizi:
            print(f"   ✕ {y} " + " · ".join(l[:4]))
        return 1
    print(f"✅ DENEME GÖRÜNÜMÜ: DTO = Server DenemeDurumu · geçiş G1–G4 ortak vektörle · çip GUIDE/TRIAL · "
          f"dürtü trial → /sk/path · kalan oyun saatiyle · tek zamanlayıcı · söz web ile aynı · fikstür {fikstur_ozet}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
