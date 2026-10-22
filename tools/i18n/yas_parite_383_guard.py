#!/usr/bin/env python3
"""YAŞ BİÇİMİ ÜÇ PLATFORM PARİTESİ — iOS Blok 383 (KARAR 97 · denetim onay 80 §D, Seçenek A)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Aynı veri, aynı satır, iki platformda iki söz (KARAR 57): yerel
 `/market/chart` 31,6 sa eskiyken iOS «1 gün önce», RN «31 sa 05 dk» yazıyordu.
 iOS `SKGecenSure.kisa` dördüncü «gün» kademesi taşıyordu; tamsayı bölmesi
 24:00–47:59'u tek söze katlayıp yaşın 23 sa 59 dk'sını gizliyordu (KARAR 97
 «yaşıyla yaz»). Prototip `fmtAgo` (`sk-prototype/src/core/format.ts:98`),
 web `fmtAgoT` ve RN `yasYazisi` üç kademede kalır, saat sınırsız büyür.
 Orkestra 571a6c0f kararı: Seçenek A — iOS üç kademeye iner.

═══ ÖLÇÜ ═════════════════════════════════════════════════════════════════
 Üç platformun GERÇEK kodu aynı sınır tablosuyla koşturulur:
  · iOS  — `CryptoHighway/SK/Cekirdek/SKGecenSure.swift` swiftc ile derlenir
           (yanına yalnız `SKParaDili { en, tr }` eşi; gerçek enum'un vaka
           kümesi P0'da ölçülür).
  · RN   — `git show <SK_YAS_RN_REF, varsayılan origin/sk>`:
           `src/sk/terminal/grafik/cevrimdisi.ts` › `yasYazisi` ve
           `src/sk/terminal/dil.ts` › `bicimle` metinden çıkarılır, node'un tip
           silmesiyle koşar; birimler `src/sk/terminal/dil/yerli.json`.
           `sayiEkiDuzelt` özdeşle değişir: üç kalıpta kesme («'») yok (P0).
  · Web  — `git show <SK_YAS_WEB_REF, varsayılan origin/main>`:
           `src/i18n/ago.ts` › `fmtAgoT`, birimler `src/i18n/{en,tr}/common.json`
           (`ago.s · ago.m · ago.hm`), `{{x}}` yerleştirmesi.
 Okunamayan platform «ölçülemedi» = 🔴 (yeşil sayılmaz).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  P0 GİRDİ — üç kaynak okunur; iOS enum'u tam `en, tr`; RN kalıplarında «'» yok.
  P1 PARİTE — her sınır girdisinde iOS = RN = web, EN ve TR, bayt bayt.
  P2 ÇİVİ — çıktı `SINIR` tablosuyla bayt bayt (0 sn · 59 sn · 59 dk ·
     23 sa 59 dk · 24 sa 00 dk · 31 sa 05 dk · 100+ sa; negatif/kesir dahil).
  P3 GÜN 0 — hiçbir platformun hiçbir çıktısında «gün» / "d" birimi yok.
"""
from __future__ import annotations

import json
import os
import pathlib
import re
import subprocess
import sys
import tempfile

KOK = pathlib.Path(__file__).resolve().parents[2]
SWIFT = KOK / "CryptoHighway/SK/Cekirdek/SKGecenSure.swift"
ENUM = KOK / "CryptoHighway/SK/Cekirdek/SKSanalDolar.swift"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
RN_KOK = KOK.parent / "RN"
WEB_KOK = KOK.parent / "CryptoHighwayApp"
RN_REF = os.environ.get("SK_YAS_RN_REF", "origin/sk")
WEB_REF = os.environ.get("SK_YAS_WEB_REF", "origin/main")

# (saniye, EN, TR) — onay 80 §D-5 sınırları + orkestra 383 tablosu.
SINIR = [
    (-5, "0s", "0 sn"),
    (0, "0s", "0 sn"),
    (0.4, "0s", "0 sn"),
    (59, "59s", "59 sn"),
    (59.9, "59s", "59 sn"),
    (60, "1m", "1 dk"),
    (3540, "59m", "59 dk"),
    (3599, "59m", "59 dk"),
    (3600, "1h 00m", "1 sa 00 dk"),
    (86340, "23h 59m", "23 sa 59 dk"),
    (86399, "23h 59m", "23 sa 59 dk"),
    (86400, "24h 00m", "24 sa 00 dk"),
    (111900, "31h 05m", "31 sa 05 dk"),
    (360000, "100h 00m", "100 sa 00 dk"),
    (604800, "168h 00m", "168 sa 00 dk"),
    (31536000, "8760h 00m", "8760 sa 00 dk"),
]


def git_show(kok: pathlib.Path, ref: str, yol: str) -> str | None:
    # Push kancası GIT_DIR/GIT_INDEX_FILE sızdırır: komşu depoyu okurken temizlenir.
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    r = subprocess.run(["git", "-C", str(kok), "show", f"{ref}:{yol}"], capture_output=True, env=env)
    return r.stdout.decode("utf-8") if r.returncode == 0 else None


def blok(kaynak: str, bas: str) -> str | None:
    """`bas` ile başlayan üst düzey tanımı satır başındaki kapanışa (`}` / `};`) kadar keser."""
    i = kaynak.find(bas)
    if i < 0:
        return None
    m = re.compile(r"^\}\;?$", re.M).search(kaynak, i)
    return kaynak[i:m.end()] if m else None


def ios_cikti(bulgu: list[str]) -> dict[str, list[str]] | None:
    enum = ENUM.read_text(encoding="utf-8")
    m = re.search(r"public enum SKParaDili: Sendable \{\s*case ([a-z, ]+)\n", enum)
    if not m or [v.strip() for v in m.group(1).split(",")] != ["en", "tr"]:
        bulgu.append("P0 iOS `SKParaDili` vakaları tam `en, tr` değil — prob eşi geçersiz, ölçülemedi")
        return None
    girdiler = ", ".join(repr(float(s)) for s, _, _ in SINIR)
    prob = (
        "enum SKParaDili { case en, tr }\n"
        "@main struct YasProbu { static func main() {\n"
        f"  for d in [SKParaDili.en, .tr] {{ for s in [{girdiler}] as [Double] {{ print(SKGecenSure.kisa(s, dil: d)) }} }}\n"
        "} }\n"
    )
    with tempfile.TemporaryDirectory(prefix="yas383-") as d:
        p = pathlib.Path(d)
        (p / "prob.swift").write_text(prob, encoding="utf-8")
        r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(SWIFT), str(p / "prob.swift"), "-o", str(p / "prob")],
                           capture_output=True, text=True, env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR}, timeout=600)
        if r.returncode != 0:
            bulgu.append(f"P0 iOS `SKGecenSure.swift` derlenemedi — ölçülemedi: {((r.stderr or r.stdout).strip().splitlines() or ['?'])[0][:160]}")
            return None
        c = subprocess.run([str(p / "prob")], capture_output=True, timeout=60)
    satir = c.stdout.decode("utf-8").split("\n")[:-1]
    if c.returncode != 0 or len(satir) != 2 * len(SINIR):
        bulgu.append("P0 iOS prob çıktısı eksik — ölçülemedi")
        return None
    return {"en": satir[:len(SINIR)], "tr": satir[len(SINIR):]}


def node_kos(kod: str) -> list[str] | None:
    with tempfile.TemporaryDirectory(prefix="yas383-") as d:
        f = pathlib.Path(d) / "kos.ts"
        f.write_text(kod, encoding="utf-8")
        r = subprocess.run(["node", "--no-warnings", str(f)], capture_output=True, timeout=60)
    if r.returncode != 0:
        return None
    return r.stdout.decode("utf-8").split("\n")[:-1]


def ms_listesi() -> str:
    return "[" + ", ".join(str(round(s * 1000)) for s, _, _ in SINIR) + "]"


def rn_cikti(bulgu: list[str]) -> dict[str, list[str]] | None:
    cev = git_show(RN_KOK, RN_REF, "src/sk/terminal/grafik/cevrimdisi.ts")
    dil = git_show(RN_KOK, RN_REF, "src/sk/terminal/dil.ts")
    yerli = git_show(RN_KOK, RN_REF, "src/sk/terminal/dil/yerli.json")
    if not (cev and dil and yerli):
        bulgu.append(f"P0 RN `{RN_REF}` kaynakları okunamadı ({RN_KOK.name}) — ölçülemedi, temiz DEĞİL")
        return None
    yas = blok(cev, "export const yasYazisi")
    bic = blok(dil, "export const bicimle")
    if not yas or not bic:
        bulgu.append("P0 RN `yasYazisi` / `bicimle` tanımı bulunamadı — ölçülemedi")
        return None
    tablo = json.loads(yerli)
    anahtarlar = sorted(set(re.findall(r"'(sk\.terminal\.grafik\.yas\.[A-Za-z]+)'", yas)))
    if not anahtarlar:
        bulgu.append("P0 RN `yasYazisi` yaş anahtarı taşımıyor — ölçülemedi")
        return None
    for dl in ("en", "tr"):
        for a in anahtarlar:
            k = tablo.get(dl, {}).get(a)
            if k is None:
                bulgu.append(f"P0 RN `yerli.json` {dl} `{a}` yok — ölçülemedi")
                return None
            if "'" in k or "’" in k:
                bulgu.append(f"P0 RN `{a}` {dl} kalıbı kesme taşıyor — `sayiEkiDuzelt` özdeş sayılamaz, ölçülemedi")
                return None
    kod = (
        f"const TABLO: Record<string, Record<string, string>> = {json.dumps({d: tablo[d] for d in ('en', 'tr')}, ensure_ascii=False)};\n"
        "let DIL = 'en';\n"
        "const skDil = () => DIL;\n"
        "const sayiEkiDuzelt = (k: string, _d: unknown, _l: string) => k;\n"
        "const tT = (a: string) => TABLO[DIL][a];\n"
        + bic.replace("export const", "const") + "\n"
        "const tTf = (a: string, ...d: Array<string | number>) => bicimle(tT(a), ...d);\n"
        + yas.replace("export const", "const") + "\n"
        f"for (const d of ['en', 'tr']) {{ DIL = d; for (const ms of {ms_listesi()}) console.log(yasYazisi(ms)); }}\n"
    )
    satir = node_kos(kod)
    if satir is None or len(satir) != 2 * len(SINIR):
        bulgu.append("P0 RN `yasYazisi` koşturulamadı — ölçülemedi")
        return None
    return {"en": satir[:len(SINIR)], "tr": satir[len(SINIR):]}


def web_cikti(bulgu: list[str]) -> dict[str, list[str]] | None:
    ago = git_show(WEB_KOK, WEB_REF, "src/i18n/ago.ts")
    ce = git_show(WEB_KOK, WEB_REF, "src/i18n/en/common.json")
    ct = git_show(WEB_KOK, WEB_REF, "src/i18n/tr/common.json")
    if not (ago and ce and ct):
        bulgu.append(f"P0 web `{WEB_REF}` kaynakları okunamadı ({WEB_KOK.name}) — ölçülemedi, temiz DEĞİL")
        return None
    fn = blok(ago, "export function fmtAgoT")
    if not fn:
        bulgu.append("P0 web `fmtAgoT` tanımı bulunamadı — ölçülemedi")
        return None
    tablo = {"en": json.loads(ce), "tr": json.loads(ct)}
    kod = (
        f"const TABLO: Record<string, Record<string, string>> = {json.dumps(tablo, ensure_ascii=False)};\n"
        "let DIL = 'en';\n"
        "const t = (k: string, o: Record<string, unknown>) =>\n"
        "  TABLO[DIL][k.replace(/^common:/, '')].replace(/\\{\\{\\s*(\\w+)\\s*\\}\\}/g, (_: string, n: string) => String(o[n]));\n"
        + fn.replace("export function", "function") + "\n"
        f"for (const d of ['en', 'tr']) {{ DIL = d; for (const ms of {ms_listesi()}) console.log(fmtAgoT(ms)); }}\n"
    )
    satir = node_kos(kod)
    if satir is None or len(satir) != 2 * len(SINIR):
        bulgu.append("P0 web `fmtAgoT` koşturulamadı — ölçülemedi")
        return None
    return {"en": satir[:len(SINIR)], "tr": satir[len(SINIR):]}


def main() -> int:
    bulgu: list[str] = []
    platform = {"iOS": ios_cikti(bulgu), "RN": rn_cikti(bulgu), "web": web_cikti(bulgu)}
    if all(platform.values()):
        for i, (sn, en, tr) in enumerate(SINIR):
            for dl, beklenen in (("en", en), ("tr", tr)):
                cikan = {ad: c[dl][i] for ad, c in platform.items()}
                if len(set(cikan.values())) != 1:
                    bulgu.append(f"P1 {sn} sn {dl.upper()}: " + " · ".join(f"{a} «{v}»" for a, v in cikan.items()))
                for ad, v in cikan.items():
                    if v != beklenen:
                        bulgu.append(f"P2 {ad} {sn} sn {dl.upper()} «{v}» ≠ çivi «{beklenen}»")
                    if "gün" in v or re.search(r"\dd\b", v):
                        bulgu.append(f"P3 {ad} {sn} sn {dl.upper()} «{v}» gün kademesi (yaş saat + dakika yazılır, KARAR 97)")
    if bulgu:
        print("🔴 YAŞ PARİTESİ (Blok 383)")
        for b in bulgu:
            print("   ·", b)
        return 1
    print(f"✅ YAŞ PARİTESİ: iOS = RN ({RN_REF}) = web ({WEB_REF}) · {len(SINIR)} sınır × EN+TR bayt bayt "
          f"(0 sn · 59 sn · 59 dk · 23 sa 59 dk · 24 sa 00 dk · 31 sa 05 dk · 8760 sa 00 dk) · gün kademesi 0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
