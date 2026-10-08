#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
KULVAR TAHTASI NÖBETİ — çekmece BOARDS satırları ve ödülü YALNIZ sunucudan
(2026-10-08 birlesim-6 tur 18, orkestra local_78b23f53; plan `karne/tahta-serit/PLAN.md`)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
Server `GET /sk/boards` her kulvarın ilk 100 satırını ve satırın kendi ödülünü
(`rows[].reward` · `me.reward` = {key, h2o, gold}; KARAR 76 b) veriyordu; web
(Blok 98) ve RN (Blok 99) çiziyordu. iOS bu ucu HİÇ çağırmıyordu: BOARDS kökü
`/sk/boards/me` yoklamasıyla tek satır durum yazıyordu. Parite açığı.
Tuzak: iOS'ta harmonik ödül hesabı (`SKOdul`) hazır duruyor — ona bağlamak
"yerel ödül tablosu" olurdu; ödül sunucunun (kesim runner'ı öder, önizleme
aynı kaynaktan). Bu nöbet o kapıyı kapalı tutar.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  T1 · UÇ       — servis `"/sk/boards"` (tam yol, `/me` değil) + `lane` sorgusu
                  çağırır; görünüm servisi, BOARDS kökü görünümü kurar.
  T2 · ÖDÜL     — satır DTO'su `reward: SKKulvarOdulDTO?` taşır (key·h2o·gold);
                  görünümdeki ödül hücresi `SKTahtaOdulu.metin(<satır>.reward`
                  ile çizilir. Tahta dosyalarında yerel ödül hesabı 0
                  (`SKOdul` · `harmonik` · `laneReward` · `seritHavuzu` ·
                  `odenenSira` · `kulvarOnizleme`).
  T3 · BİÇİM    — KEYS `SKKeysBicim.metin(` (keyUnits, KARAR 52 i); ödül yoksa
                  ya da H2O ve gold ikisi de 0 ise `nil` (hücre çizilmez).
  T4 · DÜRÜST   — hâl yedi: soruluyor · offline · kapali · kurulmamis ·
                  tahtaYok · okunamadi · tahta. Sınıflama: 404
                  `LANE_NOT_INSTALLED` → kurulmamis · 404 → kapali · decoding →
                  okunamadi · gerisi offline. Satır sabiti/örnek oyuncu 0
                  (`SKKulvarSatiriDTO(` / `SKKulvarTahtasiDTO(` kurucusu · `"@ad` sabiti).
                  Boş liste `sk.m3.durum.bos`.
  T5 · DİL      — kodun andığı her `sk.boards.*` anahtarı EN + TR'de var ve
                  EN'deki her `sk.boards.*` kodda anılır; TR değerlerinde
                  "pano"/"tahta" 0 (KARAR 59 n/o: board = tablo); TR blok
                  "iOS doğumlu" + "KARAR 23" damgası taşır (Server'da karşılık
                  yok, ayna FAZLA raporlar).
  T6 · SUNUCU   — Server `kesim.service.ts` `BoardSatiri` `reward: { key:
                  number; h2o: number; gold: number }` ve `rows: BoardSatiri[]`
                  taşır, `kesim.route.ts` `router.get('/boards'` bağlar.
  T7 · KAPI     — BOARDS kökü `/sk/boards/me` yoklamasını tutar; tahta yalnız
                  `.acik`/`.bos`ta çizilir, öteki hâlde iskelet dürüst durum
                  yazar (`sk_kok_durum_guard` aynı kökü sayar).
VAKUM: Server kökü ya da dil dosyası yoksa YEŞİL DEMEZ (2); tahta dosyası yoksa
ya da EN `sk.boards.*` < 30 ise KIRMIZI (1). Mutasyon: `python3 tools/numbers/sk_serit_tahtasi_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

UYG = KOK / "CryptoHighway"
SERVIS = UYG / "SK/Servis/SKKulvarTahtasiServisi.swift"
GORUNUM = UYG / "SK/Ekranlar/SKKulvarTahtasi.swift"
KOK_EKRAN = UYG / "SK/Ekranlar/SKBoardsKoku.swift"
EN_LOC = UYG / "Localization/en.lproj/Localizable.strings"
TR_LOC = UYG / "Localization/tr.lproj/Localizable.strings"
ASGARI_ANAHTAR = 30

YEREL_ODUL = ("SKOdul", "harmonik", "laneReward", "seritHavuzu", "odenenSira", "kulvarOnizleme")
HALLER = ("soruluyor", "offline", "kapali", "kurulmamis", "tahtaYok", "okunamadi", "tahta")
STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def tr_kucuk(s: str) -> str:
    return s.replace("I", "ı").replace("İ", "i").lower()


def tablo(yol: Path) -> dict[str, str]:
    t: dict[str, str] = {}
    for s in yol.read_text(encoding="utf-8").splitlines():
        m = STRINGS_SATIR.match(s)
        if m:
            t[m.group(1)] = m.group(2)
    return t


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


def main() -> int:
    for p in (KOK_EKRAN, EN_LOC, TR_LOC):
        if not p.exists():
            print(f"🔴 VAKUM: {p.relative_to(KOK)} yok — ölçülemedi")
            return 2
    sunucu = ortak_kok("ev")
    kesim_servis = sunucu / "src/features/sk-kesim/kesim.service.ts"
    kesim_route = sunucu / "src/features/sk-kesim/kesim.route.ts"
    if not kesim_servis.exists() or not kesim_route.exists():
        print(f"🔴 VAKUM: Server kesim dosyaları yok ({sunucu}) — T6 ÖLÇÜLEMEDİ")
        return 2

    k: list[str] = []
    for p in (SERVIS, GORUNUM):
        if not p.exists():
            k.append(f"T1 {p.relative_to(KOK)} yok — iOS'ta `GET /sk/boards` çağıranı yok")
    servis = yorumsuz(SERVIS.read_text(encoding="utf-8")) if SERVIS.exists() else ""
    gorunum = yorumsuz(GORUNUM.read_text(encoding="utf-8")) if GORUNUM.exists() else ""
    kok = yorumsuz(KOK_EKRAN.read_text(encoding="utf-8"))
    tum = servis + "\n" + gorunum + "\n" + kok

    # ── T1 uç ──────────────────────────────────────────────────────────────
    if '"/sk/boards"' not in servis:
        k.append('T1 servis `"/sk/boards"` çağırmıyor')
    if 'URLQueryItem(name: "lane"' not in servis:
        k.append("T1 servis `lane` sorgusunu göndermiyor")
    if "SKKulvarTahtasiServisi(" not in gorunum:
        k.append("T1 görünüm `SKKulvarTahtasiServisi` kurmuyor")
    if "SKKulvarTahtasi(" not in kok:
        k.append("T1 BOARDS kökü `SKKulvarTahtasi` çizmiyor")

    # ── T2 ödül yalnız sunucudan ───────────────────────────────────────────
    satir_dto = govde(servis, "struct SKKulvarSatiriDTO")
    if not re.search(r"\blet\s+reward\s*:\s*SKKulvarOdulDTO\?", satir_dto):
        k.append("T2 `SKKulvarSatiriDTO` `reward: SKKulvarOdulDTO?` taşımıyor")
    odul_dto = govde(servis, "struct SKKulvarOdulDTO")
    for alan in ("key", "h2o", "gold"):
        if not re.search(rf"\blet\s+{alan}\s*:", odul_dto):
            k.append(f"T2 `SKKulvarOdulDTO.{alan}` yok")
    if not re.search(r"SKTahtaOdulu\.metin\(\s*\w+\.reward\b", gorunum):
        k.append("T2 ödül hücresi `SKTahtaOdulu.metin(<satır>.reward` ile çizilmiyor")
    for ad in YEREL_ODUL:
        if re.search(rf"\b{ad}\b", tum):
            k.append(f"T2 tahta dosyalarında yerel ödül hesabı: `{ad}`")

    # ── T3 biçim ───────────────────────────────────────────────────────────
    odul = govde(servis, "enum SKTahtaOdulu")
    if "SKKeysBicim.metin(" not in odul:
        k.append("T3 KEYS `SKKeysBicim.metin(` ile yazılmıyor")
    if not re.search(r"guard\s+let\s+\w+\s*=?\s*\w*\s+else\s*\{\s*return\s+nil\s*\}", odul):
        k.append("T3 ödülsüz satır `nil` dönmüyor")
    if not re.search(r"h2o\s*>\s*0\s*\|\|\s*\w+\.gold\s*>\s*0\s+else\s*\{\s*return\s+nil\s*\}", odul):
        k.append("T3 H2O ve gold ikisi 0 iken `nil` dönmüyor")
    if "String(format:" in odul:
        k.append("T3 ödül `String(format:` ile biçimleniyor (dil kuralı dışı)")

    # ── T4 dürüst hâller ───────────────────────────────────────────────────
    hal = govde(servis, "enum SKTahtaHali")
    for h in HALLER:
        if not re.search(rf"\bcase\s+{h}\b", hal):
            k.append(f"T4 `SKTahtaHali.{h}` yok")
    sinif = govde(servis, "static func sinifla")
    if not re.search(r'"LANE_NOT_INSTALLED"[^\n]*\.kurulmamis', sinif):
        k.append("T4 404 LANE_NOT_INSTALLED → `.kurulmamis` yok")
    if not re.search(r"404[^\n]*(?:\n[^\n]*){0,2}\breturn\s+\.kapali", sinif):
        k.append("T4 404 → `.kapali` yok")
    if not re.search(r"\.decoding[^\n]*\.okunamadi", sinif):
        k.append("T4 decoding → `.okunamadi` yok")
    if not re.search(r"return\s+\.offline\s*\}?\s*$", sinif.strip().rstrip("}").strip()):
        k.append("T4 sınıflamanın son dalı `.offline` değil")
    if "SKKulvarSatiriDTO(" in tum or "SKKulvarTahtasiDTO(" in tum or re.search(r'"@\w', tum):
        k.append("T4 tahta dosyalarında satır sabiti/örnek oyuncu var")
    if '"sk.m3.durum.bos"' not in gorunum:
        k.append("T4 boş liste `sk.m3.durum.bos` yazmıyor")

    # ── T5 dil ─────────────────────────────────────────────────────────────
    en, tr = tablo(EN_LOC), tablo(TR_LOC)
    kodda = set(re.findall(r'"(sk\.boards\.[A-Za-z0-9_.]+)"', tum))
    en_boards = {a for a in en if a.startswith("sk.boards.")}
    if len(en_boards) < ASGARI_ANAHTAR:
        k.append(f"T5 EN sk.boards.* {len(en_boards)} < {ASGARI_ANAHTAR} (tahta dili yok)")
    for a in sorted(kodda):
        for dil, t in (("en", en), ("tr", tr)):
            if a not in t:
                k.append(f"T5 {dil} `{a}` yok")
    for a in sorted(en_boards - kodda):
        k.append(f"T5 EN `{a}` kodda anılmıyor (ölü anahtar)")
    for a in sorted({x for x in tr if x.startswith("sk.boards.")} - en_boards):
        k.append(f"T5 TR `{a}` EN'de yok")
    for a, v in tr.items():
        if a.startswith("sk.boards.") and re.search(r"\b(pano|tahta)", tr_kucuk(v)):
            k.append(f"T5 TR `{a}` «{v}» pano/tahta taşıyor (KARAR 59 n/o: tablo)")
    tr_ham = TR_LOC.read_text(encoding="utf-8")
    ilk = tr_ham.find('"sk.boards.')
    damga = tr_ham[max(0, ilk - 600):ilk] if ilk >= 0 else ""
    if "iOS doğumlu" not in damga or "KARAR 23" not in damga:
        k.append("T5 TR `sk.boards.*` bloğu 'iOS doğumlu' + 'KARAR 23' damgası taşımıyor")

    # ── T6 sunucu ──────────────────────────────────────────────────────────
    sv = kesim_servis.read_text(encoding="utf-8")
    satir_tipi = re.search(r"export type BoardSatiri = \{[^\n]*\}", sv)
    if not satir_tipi or not re.search(r"reward:\s*\{\s*key:\s*number;\s*h2o:\s*number;\s*gold:\s*number\s*\}", satir_tipi.group(0)):
        k.append("T6 Server `BoardSatiri.reward {key,h2o,gold}` yok — sözleşme kaydı")
    if not re.search(r"rows:\s*BoardSatiri\[\]", sv):
        k.append("T6 Server `BoardDto.rows: BoardSatiri[]` yok")
    if "router.get('/boards'," not in kesim_route.read_text(encoding="utf-8"):
        k.append("T6 Server `router.get('/boards'` bağlı değil")

    # ── T7 kapı ────────────────────────────────────────────────────────────
    if "SKM3KokYoklamasi(.boards)" not in kok or "yokla()" not in kok:
        k.append("T7 BOARDS kökü `/sk/boards/me` yoklamasını tutmuyor")
    if not re.search(r"case\s+\.acik\s*,\s*\.bos\s*:[^\n]*(?:\n[^\n]*)?SKKulvarTahtasi\(", kok):
        k.append("T7 tahta yalnız `.acik, .bos`ta çizilmiyor")
    if "SKM3KokIskeleti(" not in kok:
        k.append("T7 öteki hâlde iskelet durum yazmıyor")

    if k:
        for x in k:
            print(f"🔴 {x}")
        print(f"🔴 KULVAR TAHTASI: {len(k)} ihlal")
        return 1
    print(f"✅ KULVAR TAHTASI: /sk/boards + lane · reward yalnız sunucudan · yerel ödül 0 · "
          f"7 hâl · {len(kodda)} anahtar EN+TR · Server {sunucu.name} reward sözleşmesi")
    return 0


if __name__ == "__main__":
    sys.exit(main())
