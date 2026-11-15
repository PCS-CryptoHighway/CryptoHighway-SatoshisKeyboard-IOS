#!/usr/bin/env python3
"""TF 2013 DURUR NÖBETİ — iOS Blok 539 (orkestra 938ef051; `DEVIR-TF2013-KABUL.md` D1 · D2 · D5 · G3)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 TF 2013 öncesi bağımsız kabul (10-30) dört rol hatası buldu:
  D1 · P01 defterinde «TP» çıkış etiketi camgöbeği (`.vurgu` → `rdlVurgu`), grafikte aynı rol amber (hex tablosu
       `.vurgu → amber`) — tek rol iki renk; orkestra 535-a #1: TP amber · ENTRY veri · SL zarar, Train'in HER yerinde.
  G3 · P02 KÂR AL değeri K/Z işaretinden (camgöbeği) — 535-a #1 bağlar (pilot P02 mint TP pilot borcu).
  D2 · P05 şerit sayacı «TUR 6 / 5»: `tur.sira` kaçırılan turları da sayıyordu. Pilot P05-T030:446 `mode!=='missed'`
       sayar, Server `bitenTur` yalnız KAPANDI'da artar, P03 `turYeri` aynı kural → biten + açık tur, hedefi aşmaz.
  D5 · P02 kesme satırı: etiket + ⓘ + çipler tek satır → TR «GİRİŞ…» kesik.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D  DAVRANIŞ (swiftc probe) — `SKTrainRolSunum.turSirasi` elle yazılmış tabloyla birebir (kabul vakası 3 biten + 3 kaçırılan
     + 0 süren / hedef 5 → 3; süren tur +1; hedefte durur; hedefsiz). X275 · orkestra b194c933 11-15: süren tur sayılır
     (AÇIK ya da BEKLİYOR), üst sınır toplam — P05 5 biten + 1 bekleyen → 5 / 5 · P07 1 biten + 1 bekleyen → 2 / 3;
     `karneTurNo` (P07 karnesi) aynı kuraldan: VOID sıra harcamaz, VOID'den sonra karne = şerit; `SKDefterSunum.seviyeRolu(cikis:)` TP amber · SL zarar ·
     başka/küçük harf nil; seviye tablosu giris veri · tp amber · sl zarar.
  C  SAYAÇ ÇAĞIRANI — `SKTurDurumu.sayac` P03 dışı dalı TAM `turSirasi(bitenTur: sefer.bitenTur, sureVar: sefer.turlar.contains
     { $0.durum == .acik || $0.durum == .bekliyor }, hedefTur: sefer.hedefTur)` (X275 · orkestra b194c933 11-15: süren tur
     sayılır, üst sınır toplam); sayaçta `.sira` yok; P03 `cagriYeri` dalı yerinde · P07 karnesi (`SKP07TurDefteri`) numarayı
     `karneTurNo(kapananSiralar: KAPANDI turların sırası, sira: tur.sira, hedefTur:)`dan alır, `sira: tur.sira` geçmez.
  R  ROL TEKLİĞİ — Train'de `"TP" ?` / `"SL" ?` üçlü rol seçimi 0; SKDefterSunum'da `.vurgu` yalnız `durumRolu` (açık tur);
     `seviyeRolu(cikis:)` gövdesi `SKTrainRolSunum.seviyeRolu(.tp/.sl)`; P01 rozet + sütun + P02 neden onu çağırır;
     Kalıplarda `pnlRengi` 0 (TP/SL satırı rol rengi; 535-a V yasası satırları sayar).
  K  KESME SATIRI (D5) — `kesmeSatiri`nda etiketin HStack'i çip taşımaz (`kesmeCipi`/`ForEach` yok); çipler `ViewThatFits` →
     tek satır ya da 2 sütun `LazyVGrid`; 375 pt'de (kenar 12 + kart 12) etiket + ⓘ tam puntoda ve en uzun EN+TR çip yarım
     sütunda (SF Mono ve Inter ikisinde) sığar — metin kesilmez.
  V1 VAKUM — kaynak/çapa bulunur; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_tf_durur_539_guard.py · Mutasyon: `sk_tf_durur_539_mutasyon.py` (nöbet değildir).
"""
from __future__ import annotations

import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TRAIN = UYG / "SK" / "Train"
KALIP = TRAIN / "Kalip"
SAF = TRAIN / "SKTrainRolSunum.swift"
SUNUM = TRAIN / "SKDefterSunum.swift"
SERIT = TRAIN / "SKTurDurumu.swift"
P07K = TRAIN / "SKP07Karnesi.swift"
SINYAL = KALIP / "SKKalipSinyal.swift"
PROBE = Path(__file__).resolve().parent / "sk_tf_durur_539_probe.swift"
INTER = UYG / "Fonts/inter/Inter_18pt-Bold.ttf"
STRINGS = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("D", "C", "R", "K", "V1")

# ── D: beklenen tablo (ELLE) ─────────────────────────────────────────────────────────────────────
# [bitenTur, süren tur (0/1 — AÇIK ya da BEKLİYOR; X275), hedefTur]
# [5, 1, 5] = P05 5 biten + 1 bekleyen → «TUR 5 / 5» (539 «TUR 6 / 5» geri gelmez) · [1, 1, 3] = P07 1 biten + 1 bekleyen → «TUR 2 / 3».
SAYAC = [[3, 0, 5], [3, 1, 5], [0, 1, 5], [0, 0, 5], [5, 0, 5], [5, 1, 5], [4, 2, 5], [7, 1, None], [0, 0, None], [-1, 0, 5],
         [1, 1, 3], [2, 0, 3], [2, 1, 3], [1, 0, 3]]
SAYAC_BEKLENEN = [3, 4, 1, 0, 5, 5, 5, 8, 0, 0, 2, 2, 3, 1]
# X275 · karne: [KAPANDI turların sırası, kapanan turun sırası, hedefTur] → karne numarası (VOID sıra harcamaz).
# Senaryo P07: sıra 1 KAPANDI · 2 VOID · 3 KAPANDI → karne 2 (eski `tur.sira` 3 derdi); şerit o anda SAYAC [2, 0, 3] → 2 (AYNI);
# sonraki tur BEKLİYOR → şerit [2, 1, 3] → 3.
KARNE = [[[1, 3], 3, 3], [[1, 2, 3], 3, 3], [[1], 1, 3], [[1, 3], 1, 3], [[1, 2, 4, 5, 6, 7], 7, 5], [[2, 5], 5, None]]
KARNE_BEKLENEN = [2, 3, 1, 1, 5, 2]
# Şerit = karne eşitliği, aynı tur (elle eşlenmiş çiftler: SAYAC indisi, KARNE indisi): VOID'den sonra [2, 0, 3] ↔ [[1, 3], 3, 3];
# VOID'siz ilk dolum [1, 0, 3] ↔ [[1], 1, 3].
ESIT = [(11, 0), (13, 2)]
CIKIS = ["TP", "SL", "SURE", "TIME", "tp", ""]
CIKIS_BEKLENEN = ["amber", "zarar", "-", "-", "-", "-"]
SEVIYE_BEKLENEN = {"giris": "veri", "tp": "amber", "sl": "zarar"}

# ── K: 375 pt geometri (en kötü) ─────────────────────────────────────────────────────────────────
EKRAN = 375.0
OLCEK = 375.0 / 393.0          # normalize s = min(w, h) / 393
KENAR, KART, CIP_ARALIK = 12.0, 12.0, 6.0
ICERIK = EKRAN - 2 * KENAR - 2 * KART
SUTUN = (ICERIK - CIP_ARALIK * OLCEK) / 2
ETIKET = (10.0, 2.2)           # RDL `.etiket` punto · aralık (0,22 em)
ROZET = (10.0, 1.5)            # RDL `.rozet` punto · aralık (0,15 em)
ROZET_BOSLUK = 6.0 * 2         # `rdlTusIcBoslugu(.rozet, 6)` iki yan (+ aralık sol)
BILGI = 16.0 + 6.0             # ⓘ + aralık (üst sınır)
# Server `MULTS` [1.5, 2, 2.5] (pilot P02-T022:225); dakika < IV_MIN (15) → en uzun «2,5x · 14 dk»; kapanış çipi.
CIP = {"en": ["1.5x · 14m", "2.5x · 14m", "{kapanis}"], "tr": ["1,5x · 14 dk", "2,5x · 14 dk", "{kapanis}"]}


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return "\n".join(re.sub(r"(^|\s)//.*$", "", l) for l in t.splitlines())


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    if not p.is_file():
        yasa["V1"].append(f"kaynak yok: {p.name}")
        return ""
    return p.read_text(encoding="utf-8")


def dengeli(t: str, i: int, ac: str = "(", kapa: str = ")") -> str:
    d = 0
    for j in range(i, len(t)):
        if t[j] == ac:
            d += 1
        elif t[j] == kapa:
            d -= 1
            if d == 0:
                return t[i:j + 1]
    return t[i:]


def fonksiyon(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    return t[i:j] + dengeli(t, j, "{", "}") if j >= 0 else None


def duz(s: str) -> str:
    return re.sub(r"\s+", " ", s).strip()


def strings(dil: str, yasa: dict[str, list[str]]) -> dict[str, str]:
    t = oku(STRINGS[dil], yasa)
    return {m.group(1): m.group(2) for m in re.finditer(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', t, re.M)}


def ust(s: str, dil: str) -> str:
    return s.replace("i", "İ").upper() if dil == "tr" else s.upper()


# ── D ────────────────────────────────────────────────────────────────────────────────────────────
def probe(yasa: dict[str, list[str]], olcu: list[dict]) -> list[float] | None:
    saf, sunum = oku(SAF, yasa), oku(SUNUM, yasa)
    if not saf or not sunum:
        return None
    m = re.search(r"^enum SKDefterRol\b[^{]*", sunum, re.M)
    cikis = fonksiyon(sunum, "static func seviyeRolu(cikis: String)")
    if not m or not cikis:
        yasa["V1"].append("SKDefterSunum: `enum SKDefterRol` ya da `seviyeRolu(cikis:)` yok")
        return None
    rol = sunum[m.start():m.end()] + dengeli(sunum, sunum.find("{", m.start()), "{", "}")
    kesim = "import Foundation\n" + rol + "\n\nenum SKDefterSunum {\n" + cikis + "\n}\n"
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    ozet = hashlib.sha256((saf + kesim).encode() + PROBE.read_bytes()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-tf-durur-539-{ozet}"
    with tempfile.TemporaryDirectory(prefix="sk-539-") as d:
        if not onbellek.is_file():
            (Path(d) / "kesim.swift").write_text(kesim, encoding="utf-8")
            (Path(d) / "saf.swift").write_text(saf, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(Path(d) / "kesim.swift"), str(Path(d) / "saf.swift"),
                                    str(PROBE), "-o", str(cikti)], capture_output=True, text=True, env=env, timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return None
            if r.returncode != 0:
                h = [l for l in r.stderr.splitlines() if "error:" in l] or r.stderr.strip().splitlines() or ["?"]
                yasa["D"].append(f"probe derlenmedi: {h[0][-220:]}")
                return None
            cikti.replace(onbellek)
        g = Path(d) / "girdi.json"
        g.write_text(json.dumps({"sayac": SAYAC, "karne": KARNE, "cikis": CIKIS, "olcu": olcu}), encoding="utf-8")
        k = subprocess.run([str(onbellek), str(g)], capture_output=True, text=True, timeout=120)
    if k.returncode != 0:
        yasa["D"].append(f"probe çöktü ({k.returncode}): {k.stderr.strip()[-200:]}")
        return None
    out = json.loads(k.stdout)
    if len(out.get("karne", [])) != len(KARNE):
        yasa["D"].append(f"karne çıktısı {len(out.get('karne', []))} ≠ {len(KARNE)}")
    for i, j in ESIT:
        if i < len(out["sayac"]) and j < len(out.get("karne", [])) and out["sayac"][i] != out["karne"][j]:
            yasa["D"].append(f"VOID'den sonra şerit {out['sayac'][i]} ≠ karne {out['karne'][j]} (aynı tur)")
    for ad, cikan, bek, girdi in (("sayac", out["sayac"], SAYAC_BEKLENEN, SAYAC), ("karne", out.get("karne", []), KARNE_BEKLENEN, KARNE),
                                  ("cikis", out["cikis"], CIKIS_BEKLENEN, CIKIS)):
        for i, (c, b) in enumerate(zip(cikan, bek)):
            if c != b:
                yasa["D"].append(f"{ad} {girdi[i]!r}: çıkan {c!r} · beklenen {b!r}")
    if out["seviye"] != SEVIYE_BEKLENEN:
        yasa["D"].append(f"seviye tablosu {out['seviye']} ≠ {SEVIYE_BEKLENEN}")
    return out["olcu"]


# ── C ────────────────────────────────────────────────────────────────────────────────────────────
def sayac(yasa: dict[str, list[str]]) -> None:
    serit = yorumsuz(oku(SERIT, yasa))
    b = fonksiyon(serit, "private var sayac: String")
    if not b:
        yasa["V1"].append("SKTurDurumu: `sayac` yok")
        return
    if "let s = SKTrainRolSunum.turSirasi(bitenTur: sefer.bitenTur, sureVar: sefer.turlar.contains { $0.durum == .acik || $0.durum == .bekliyor }, hedefTur: sefer.hedefTur)" not in b:
        yasa["C"].append("sayaç P03 dışı dalı `SKTrainRolSunum.turSirasi(bitenTur:sureVar: AÇIK ya da BEKLİYOR tur var mı, hedefTur:)` değil (X275)")
    if re.search(r"\.sira\b", b):
        yasa["C"].append("sayaç `.sira` okuyor (kaçırılan turları sayar)")
    if not re.search(r"if let cagri = cagriYeri \{\s*n = cagri\.map \{ \"\\\(\$0\.yer\)\" \} \?\? \"—\"", b):
        yasa["C"].append("P03 sayaç dalı (`cagriYeri`) yerinde değil")
    if len(re.findall(r"turSirasi\(", serit)) != 1:
        yasa["C"].append("SKTurDurumu'nda `turSirasi(` tam bir kez olmalı")
    # X275: P07 karnesi numarayı şeritle aynı kuraldan alır (VOID sıra harcamaz).
    k7 = yorumsuz(oku(P07K, yasa))
    gor = k7[k7.find("struct SKP07TurDefteri"):] if "struct SKP07TurDefteri" in k7 else ""
    if not gor:
        yasa["V1"].append("SKP07Karnesi: `SKP07TurDefteri` yok")
        return
    if not re.search(r"sira: SKTrainRolSunum\.karneTurNo\(kapananSiralar: sefer\.turlar\.filter \{ \$0\.durum == \.kapandi \}\.map\(\\\.sira\),\s*sira: tur\.sira, hedefTur: sefer\.hedefTur\)", gor):
        yasa["C"].append("P07 karnesi numarayı `karneTurNo(kapananSiralar: KAPANDI sıraları, sira: tur.sira, hedefTur:)`dan almıyor (X275)")
    if re.search(r"sira: tur\.sira, sembol:", gor):
        yasa["C"].append("P07 karnesi `sira: tur.sira` geçiyor (VOID sıra harcar — X275)")


# ── R ────────────────────────────────────────────────────────────────────────────────────────────
def rol(yasa: dict[str, list[str]]) -> None:
    sayi = 0
    for p in sorted(TRAIN.rglob("*.swift")):
        t = yorumsuz(p.read_text(encoding="utf-8"))
        sayi += 1
        for m in re.finditer(r'==\s*"(TP|SL)"\s*\?', t):
            yasa["R"].append(f"{p.name}: elle TP/SL rol seçimi: {t[m.start() - 40:m.end() + 20].strip()!r}")
        if p.parent == KALIP and "pnlRengi" in t:
            yasa["R"].append(f"{p.name}: `pnlRengi` (TP/SL satırı rol rengi olmalı, G3)")
    if sayi < 20:
        yasa["V1"].append(f"Train dosyası {sayi} < 20")
    s = yorumsuz(oku(SUNUM, yasa))
    if not s:
        return
    if len(re.findall(r"\.vurgu\b", s)) != 1 or "case .acik: return .vurgu" not in s:
        yasa["R"].append("SKDefterSunum'da `.vurgu` açık tur rozeti dışında kullanılıyor")
    cikis = duz(fonksiyon(s, "static func seviyeRolu(cikis: String)") or "")
    if 'case "TP": return SKTrainRolSunum.seviyeRolu(.tp)' not in cikis or 'case "SL": return SKTrainRolSunum.seviyeRolu(.sl)' not in cikis:
        yasa["R"].append("`seviyeRolu(cikis:)` SKTrainRolSunum.seviyeRolu tablosundan değil")
    p01 = duz(fonksiyon(s, "static func p01Satirlari(") or "")
    p02 = duz(fonksiyon(s, "static func p02Satirlari(") or "")
    if "SKDefterParca(metin: res, rol: seviyeRolu(cikis: res) ?? .zarar)" not in p01:
        yasa["R"].append("P01 TP/SL sütunu `seviyeRolu(cikis:)` değil")
    if "SKDefterParca(metin: neden, rol: seviyeRolu(cikis: neden) ?? yonRolu(" not in p02:
        yasa["R"].append("P02 neden TP/SL `seviyeRolu(cikis:)` değil")
    if not re.search(r'replacingOccurrences\(of: "%@", with: res\),\s*seviyeRolu\(cikis: res\) \?\? \.zarar\), nil\)', s):
        yasa["R"].append("P01 «TP HIT» rozeti `seviyeRolu(cikis:)` değil")


# ── K ────────────────────────────────────────────────────────────────────────────────────────────
def kesme(yasa: dict[str, list[str]]) -> list[dict]:
    t = yorumsuz(oku(SINYAL, yasa))
    b = fonksiyon(t, "private func kesmeSatiri(")
    if not b:
        yasa["V1"].append("SKKalipSinyal: `kesmeSatiri` yok")
        return []
    i = b.find('SKYuzeyEtiketi(metin: "ENTRY LIMIT"')
    h = b.rfind("HStack(", 0, i)
    if i < 0 or h < 0:
        yasa["V1"].append("kesme etiketi / HStack bulunamadı")
        return []
    etiket_satiri = dengeli(b, b.find("{", h), "{", "}")
    if re.search(r"kesmeCip|ForEach\(", etiket_satiri):
        yasa["K"].append("kesme etiketiyle çipler aynı satırda (TR etiket kesilir — D5)")
    v = b.find("ViewThatFits(in: .horizontal)")
    if v < 0 or "LazyVGrid(columns: Array(repeating: GridItem(.flexible()" not in b[v:] or "count: 2)" not in b[v:] \
            or len(re.findall(r"kesmeCipleri\(t,", b)) != 2:
        yasa["K"].append("kesme çipleri `ViewThatFits` → satır / 2 sütun ızgara değil")
    olcu: list[dict] = []
    for dil in ("en", "tr"):
        s = strings(dil, yasa)
        et, kap = s.get("sk.train.p02.kesme"), s.get("sk.train.p02.kesme.kapanis")
        if not et or not kap:
            yasa["V1"].append(f"{dil}: kesme anahtarları yok")
            continue
        for aile in ("sfMono", "inter"):
            f = {"aile": aile, "font": str(INTER)}
            olcu.append({**f, "metin": ust(et, dil), "punto": ETIKET[0] * OLCEK, "aralik": ETIKET[1] * OLCEK, "_": ("etiket", dil, aile)})
            for c in CIP[dil]:
                olcu.append({**f, "metin": ust(c.format(kapanis=kap), dil), "punto": ROZET[0] * OLCEK, "aralik": ROZET[1] * OLCEK,
                             "_": ("cip", dil, aile)})
    return olcu


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    sayac(yasa)
    rol(yasa)
    olcu = kesme(yasa)
    if not INTER.is_file():
        yasa["V1"].append("Inter fontu yok")
    genislik = probe(yasa, [{k: v for k, v in o.items() if k != "_"} for o in olcu])
    en_genis = {"etiket": 0.0, "cip": 0.0}
    if genislik is not None and len(genislik) == len(olcu) and olcu:
        for o, w in zip(olcu, genislik):
            tur, dil, aile = o["_"]
            if tur == "etiket":
                w2 = w + BILGI * OLCEK
                sinir = ICERIK
            else:
                w2 = w + (ROZET_BOSLUK + ROZET[1]) * OLCEK
                sinir = SUTUN
            en_genis[tur] = max(en_genis[tur], w2)
            if w2 > sinir:
                yasa["K"].append(f"{dil}/{aile} «{o['metin']}» {w2:.1f} pt > {sinir:.1f} pt (375 pt)")
    elif genislik is not None:
        yasa["V1"].append("ölçü sayısı tutmadı")
    if not olcu:
        yasa["V1"].append("kesme ölçüsü yok")
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        vakum = set(kirmizi) == {"V1"}
        print(f"{'🔴 ÖLÇÜLEMEDİ' if vakum else '🔴'} sk_tf_durur_539: {sum(map(len, kirmizi.values()))} bulgu")
        for k, v in kirmizi.items():
            for s in v:
                print(f"  {k} {s}")
        return 2 if vakum else 1
    print(f"✅ sk_tf_durur_539_guard — 4 yasa · sayaç {len(SAYAC)} · karne {len(KARNE)} · çıkış {len(CIKIS)} · kesme 375 pt: etiket ≤ {en_genis['etiket']:.1f}/{ICERIK:.0f} · "
          f"çip ≤ {en_genis['cip']:.1f}/{SUTUN:.1f}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
