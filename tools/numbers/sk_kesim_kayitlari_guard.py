#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
KESİM KAYITLARI NÖBETİ — WINNER RECORDS satırı ve kesim ödülü kayıtları YALNIZ
sunucudan (2026-10-08 birlesim-6 tur 19, orkestra local_78b23f53; plan
`karne/tahta-serit/PLAN.md` › Tur 19)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
Server `GET /sk/cutoff/history` oyuncunun kesim kayıtlarını (yeni → eski;
`totalKeyUnits` · `h2o` · `goldPaid` · `lines[]`) veriyordu; web tablonun
"N RANKED" satırına "· WINNER RECORDS OPEN AFTER EACH CUTOFF" ⓘ boards.records
yazıyor (son kayıt varsa, iki Craft kulvarında), profilinde CUTOFF REWARDS
çiziyordu (M0 `boards` + `profile`). iOS `/sk/cutoff/*` HİÇ çağırmıyordu.
Tuzak: sunucunun `summary` alanı yalnız EN — TR oyuncuya İngilizce satır
düşerdi; satır aynı kaydın sayılarından seçili dille kurulur (KARAR 52 h).

═══ YASALAR ══════════════════════════════════════════════════════════════════
  K1 · UÇ       — servis `"/sk/cutoff/history"` çağırır; BOARDS kökü servisi
                  kurar, kayıt kartını çizer ve son-kayıt bayrağını tabloya verir.
  K2 · SAYI     — kayıt DTO'su `totalKeyUnits` · `h2o` · `goldPaid` · `lines`
                  (satır `lane` · `label` · `rank`) taşır; KEYS
                  `SKKeysBicim.metin(`; kart dosyalarında `.summary` okunmaz,
                  yerel ödül hesabı 0 (`SKOdul` · `harmonik` · `kulvarOnizleme`).
  K3 · SATIR    — tablo `sk.kesimKayit.kayitlarAcik` + ⓘ `boards.records`
                  yazar; koşul iki Craft kulvarı (`donemli`) VE son kayıt.
  K4 · DÜRÜST   — hâl beş: soruluyor · offline · kapali · okunamadi · kayitlar.
                  404 → kapali · decoding → okunamadi · gerisi offline. Kayıt
                  sabiti/örnek 0 (`SKKesimKaydiDTO(` kurucusu · ISO tarih literali).
  K5 · DİL      — kodun andığı her `sk.kesimKayit.*` EN + TR'de var, EN'deki
                  her anahtar kodda anılır; 13 kulvar adı (`kulvar.<lane>`);
                  TR'de pano/tahta/şerit 0 (KARAR 59 n/o · 77); TR blok
                  "iOS doğumlu" + "KARAR 23" damgası.
  K6 · SUNUCU   — Server `kesimGecmisi` + `kesimDto` (`totalKeyUnits`, `h2o`,
                  `goldPaid`, `lines`) + `router.get('/cutoff/history'`.
VAKUM: Server kesim dosyaları ya da dil dosyası yoksa YEŞİL DEMEZ (2); kart
dosyası yoksa KIRMIZI (1). Mutasyon: `python3 tools/numbers/sk_kesim_kayitlari_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

UYG = KOK / "CryptoHighway"
SERVIS = UYG / "SK/Servis/SKKesimKayitlariServisi.swift"
KART = UYG / "SK/Ekranlar/SKKesimKayitlari.swift"
TAHTA = UYG / "SK/Ekranlar/SKKulvarTahtasi.swift"
KOK_EKRAN = UYG / "SK/Ekranlar/SKBoardsKoku.swift"
EN_LOC = UYG / "Localization/en.lproj/Localizable.strings"
TR_LOC = UYG / "Localization/tr.lproj/Localizable.strings"

KULVARLAR = ("tradeAvg", "account", "team", "play", "arcade", "manip", "lfa", "mergeFall", "arena",
             "weeklyTradeAvg", "weeklyAccount", "monthlyTradeAvg", "monthlyAccount")
YEREL_ODUL = ("SKOdul", "harmonik", "laneReward", "seritHavuzu", "kulvarOnizleme")
HALLER = ("soruluyor", "offline", "kapali", "okunamadi", "kayitlar")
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


def oku(p: Path) -> str:
    return yorumsuz(p.read_text(encoding="utf-8")) if p.exists() else ""


def main() -> int:
    for p in (KOK_EKRAN, TAHTA, EN_LOC, TR_LOC):
        if not p.exists():
            print(f"🔴 VAKUM: {p.relative_to(KOK)} yok — ölçülemedi")
            return 2
    sunucu = ortak_kok("ev")
    kesim_servis = sunucu / "src/features/sk-kesim/kesim.service.ts"
    kesim_route = sunucu / "src/features/sk-kesim/kesim.route.ts"
    if not kesim_servis.exists() or not kesim_route.exists():
        print(f"🔴 VAKUM: Server kesim dosyaları yok ({sunucu}) — K6 ÖLÇÜLEMEDİ")
        return 2

    k: list[str] = []
    for p in (SERVIS, KART):
        if not p.exists():
            k.append(f"K1 {p.relative_to(KOK)} yok — iOS'ta `GET /sk/cutoff/history` çağıranı yok")
    servis, kart, tahta, kok = oku(SERVIS), oku(KART), oku(TAHTA), oku(KOK_EKRAN)
    kayit_dosyalari = servis + "\n" + kart

    # ── K1 uç ──────────────────────────────────────────────────────────────
    if '"/sk/cutoff/history"' not in servis:
        k.append('K1 servis `"/sk/cutoff/history"` çağırmıyor')
    if "SKKesimKayitlariServisi(" not in kok:
        k.append("K1 BOARDS kökü `SKKesimKayitlariServisi` kurmuyor")
    if "SKKesimKayitlari(" not in kok:
        k.append("K1 BOARDS kökü kesim kayıtları kartını çizmiyor")
    if not re.search(r"SKKulvarTahtasi\(\s*sonKayitVar:", kok):
        k.append("K1 BOARDS kökü son-kayıt bayrağını tabloya vermiyor")

    # ── K2 sayı yalnız sunucudan ───────────────────────────────────────────
    kayit_dto = govde(servis, "struct SKKesimKaydiDTO")
    for alan in ("totalKeyUnits", "h2o", "goldPaid", "lines", "cutoffAt"):
        if not re.search(rf"\blet\s+{alan}\s*:", kayit_dto):
            k.append(f"K2 `SKKesimKaydiDTO.{alan}` yok")
    satir_dto = govde(servis, "struct SKKesimSatiriDTO")
    for alan in ("lane", "label", "rank"):
        if not re.search(rf"\blet\s+{alan}\s*:", satir_dto):
            k.append(f"K2 `SKKesimSatiriDTO.{alan}` yok")
    if "SKKeysBicim.metin(" not in kayit_dosyalari:
        k.append("K2 KEYS `SKKeysBicim.metin(` ile yazılmıyor")
    if re.search(r"\.summary\b", kart) or re.search(r"\blet\s+summary\b", kayit_dto):
        k.append("K2 sunucunun yalnız-EN `summary` alanı okunuyor (satır sayılardan, seçili dille kurulur)")
    if "String(format:" in kayit_dosyalari:
        k.append("K2 sayı `String(format:` ile biçimleniyor (dil kuralı dışı)")
    for ad in YEREL_ODUL:
        if re.search(rf"\b{ad}\b", kayit_dosyalari):
            k.append(f"K2 kayıt dosyalarında yerel ödül hesabı: `{ad}`")

    # ── K3 WINNER RECORDS satırı ───────────────────────────────────────────
    if '"sk.kesimKayit.kayitlarAcik"' not in tahta:
        k.append("K3 tablo `sk.kesimKayit.kayitlarAcik` yazmıyor")
    if 'SKBilgiDugmesi(kimlik: "boards.records")' not in tahta:
        k.append("K3 satırın ⓘ `boards.records` yok")
    if not re.search(r"\bsonKayitVar\b[^\n]*donemli|donemli[^\n]*\bsonKayitVar\b", tahta):
        k.append("K3 satırın koşulu `donemli` + `sonKayitVar` değil (web: son kayıt + iki Craft kulvarı)")

    # ── K4 dürüst hâller ───────────────────────────────────────────────────
    hal = govde(servis, "enum SKKesimKayitHali")
    for h in HALLER:
        if not re.search(rf"\bcase\s+{h}\b", hal):
            k.append(f"K4 `SKKesimKayitHali.{h}` yok")
    sinif = govde(servis, "static func sinifla")
    if not re.search(r"404[^\n]*\.kapali", sinif):
        k.append("K4 404 → `.kapali` yok")
    if not re.search(r"\.decoding[^\n]*\.okunamadi", sinif):
        k.append("K4 decoding → `.okunamadi` yok")
    if not re.search(r"return\s+\.offline\s*\}?\s*$", sinif.strip().rstrip("}").strip()):
        k.append("K4 sınıflamanın son dalı `.offline` değil")
    if "SKKesimKaydiDTO(" in kayit_dosyalari or "SKKesimSatiriDTO(" in kayit_dosyalari \
            or re.search(r'"20\d\d-\d\d-\d\d', kayit_dosyalari):
        k.append("K4 kayıt dosyalarında kayıt sabiti/örnek tarih var")

    # ── K5 dil ─────────────────────────────────────────────────────────────
    en, tr = tablo(EN_LOC), tablo(TR_LOC)
    tum = kayit_dosyalari + "\n" + tahta
    kodda = set(re.findall(r'"(sk\.kesimKayit\.[A-Za-z0-9_.]+)"', tum))
    if re.search(r'"sk\.kesimKayit\.kulvar\.\\\(', tum):
        kodda |= {f"sk.kesimKayit.kulvar.{x}" for x in KULVARLAR}
    en_k = {a for a in en if a.startswith("sk.kesimKayit.")}
    if not en_k:
        k.append("K5 EN `sk.kesimKayit.*` yok (kesim kaydı dili yok)")
    for a in sorted(kodda):
        for dil, t in (("en", en), ("tr", tr)):
            if a not in t:
                k.append(f"K5 {dil} `{a}` yok")
    for a in sorted(en_k - kodda):
        k.append(f"K5 EN `{a}` kodda anılmıyor (ölü anahtar)")
    for a in sorted({x for x in tr if x.startswith("sk.kesimKayit.")} - en_k):
        k.append(f"K5 TR `{a}` EN'de yok")
    for x in KULVARLAR:
        if f"sk.kesimKayit.kulvar.{x}" not in en_k:
            k.append(f"K5 kulvar adı `sk.kesimKayit.kulvar.{x}` EN'de yok")
    for a, v in tr.items():
        if a.startswith("sk.kesimKayit.") and re.search(r"\b(pano|tahta|şerit)", tr_kucuk(v)):
            k.append(f"K5 TR `{a}` «{v}» pano/tahta/şerit taşıyor (KARAR 59 n/o · 77)")
    tr_ham = TR_LOC.read_text(encoding="utf-8")
    ilk = tr_ham.find('"sk.kesimKayit.')
    damga = tr_ham[max(0, ilk - 600):ilk] if ilk >= 0 else ""
    if "iOS doğumlu" not in damga or "KARAR 23" not in damga:
        k.append("K5 TR `sk.kesimKayit.*` bloğu 'iOS doğumlu' + 'KARAR 23' damgası taşımıyor")

    # ── K6 sunucu ──────────────────────────────────────────────────────────
    sv = kesim_servis.read_text(encoding="utf-8")
    dto = govde(sv, "const kesimDto = ")
    for alan in ("totalKeyUnits", "h2o", "goldPaid", "lines", "cutoffAt"):
        if not re.search(rf"\b{alan}:", dto):
            k.append(f"K6 Server `kesimDto.{alan}` yok — sözleşme kaydı")
    # Server Blok 105: `kesimDto(r, dil)` (özet `Accept-Language` dilinde) — iki biçim de kayıt döner.
    if "export async function kesimGecmisi(" not in sv or not re.search(
            r"records:\s*sayfa\.map\((?:kesimDto|\(r\)\s*=>\s*kesimDto\(r,\s*dil\))\)", sv):
        k.append("K6 Server `kesimGecmisi` `records` dönmüyor")
    if "router.get('/cutoff/history'," not in kesim_route.read_text(encoding="utf-8"):
        k.append("K6 Server `router.get('/cutoff/history'` bağlı değil")

    if k:
        for x in k:
            print(f"🔴 {x}")
        print(f"🔴 KESİM KAYITLARI: {len(k)} ihlal")
        return 1
    print(f"✅ KESİM KAYITLARI: /sk/cutoff/history · sayı yalnız sunucudan, summary okunmaz · "
          f"WINNER RECORDS satırı ⓘ · 5 hâl · {len(kodda)} anahtar EN+TR · Server {sunucu.name} sözleşmesi")
    return 0


if __name__ == "__main__":
    sys.exit(main())
