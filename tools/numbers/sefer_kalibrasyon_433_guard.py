#!/usr/bin/env python3
"""SEFER KALİBRASYON İSTEMCİSİ NÖBETİ — iOS Blok 433-I (DERSLER KARAR 128; Server Blok 421 · cc9ca554)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Merdiven 97ce8cd4'ten beri ekranda, ama «YATIR» düz bir Text idi ve canlı sayaç
 «bilerek basılmıyor» notuyla susuyordu: kalıcı zincir sayacı yoktu. Server 421
 sayacı (`LfaLeaderboard.playCount`) ve oyuncunun adımını (`POST /sefer/kalibrasyon`)
 yazdı; bayrak (`SK_SEFER_KALIBRASYON_ENABLED`) açıkken `GET /sefer/durum` gövdesi
 `kalibrasyon` alanını taşır, kapalıyken alan YOKTUR. İstemci düğmeyi yalnız
 alanın VARLIĞINA bakarak çizer; ret kararı sunucunun.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D1 DTO — `SeferDurumu.kalibrasyon: SeferKalibrasyonDurumu?` (opsiyonel: bayrak
     kapalı = bugünkü gövde). `SeferKalibrasyonDurumu` · `SeferKalibrasyonPenceresi` ·
     `SeferKalibrasyonSonucu` alanları Server kökü `sefer.kalibrasyon.ts`
     (`KalibrasyonDurumu` · `KalibrasyonPenceresi` · `KalibrasyonYatirSonucu`) ile
     BİREBİR, aynı sıra.
  P1 POST — `SeferService` `/sefer/kalibrasyon` `.POST` çağırır, gövde boş
     (`EmptyRequestBody`), zarf `data` → `SeferKalibrasyonSonucu`.
  H1 HATA — Server'ın kalibrasyon kodlarının HER biri (`sefer.kalibrasyon.ts`
     `HttpError(…, '<KOD>')`) `SeferViewModel`de adıyla eşlenir; kapalı (404)
     `SKM3KokDurumu.kapali.metin` (KARAR 57 + onay 69 D-2: aynı bayrak, aynı söz);
     bakiye (`INSUFFICIENT_USD`) `ErrorMapper` yolundan (`errors.backend.insufficientUSD`).
     Hata o kartın içinde çizilir (hata yerinde, K1 rolü).
  G1 GÖRÜNÜM — `kalibrasyonBlogu`: «YATIR» bir `Button`dır ve `vm.kalibrasyonYatir()`
     çağırır; düğme yalnız `d.kalibrasyon` VARKEN doğar (`if let k = d.kalibrasyon`);
     canlı sayaç `SeferMetin.cogul("sefer.calibration.counter"` ile basılır;
     `sefer.calibration.rungUp` basılır; «BİLEREK BASILMIYOR» notu 0.
  T1 TABLO — yeni Sefer anahtarları (`YENI`) EN + TR canlı tabloda, `.pending`
     ikizlerinde ve `SeferMetin.enYedek`te; EN bayt bayt aynı.
  K1 ONAY 97 — üç yeni satır (iki Sefer ret cümlesi + cüzdan etiketi) onay 97'de
     (`DENETIM-TR-ONAY-97-KALIB-2026-10-23.md`, 3 ONAY · 0 DÜZELT) onaylandı: TR ve EN
     tablo baytı `ONAY97` sha256[:12] çivisiyle eşit; `kalib433_onayli.txt` bu üç satırı
     aynı sha'larla taşır. Ters kural: satır onaysız deftere (`kalib433_onaysiz_tr.txt`
     ya da cüzdanın `karar110_onaysiz_tr.txt`) dönerse ya da onaylı defterden düşerse 🔴;
     onaysız defterde herhangi bir satır 🔴 (433-I defteri 0).
  V1 VAKUM — Server dosyası okunur; Server kod listesi ≥ 3.
Server kökü `tools/ortak/sunucu_kok` (tek kapı); çözülemezse ÖLÇÜLEMEDİ (2).
"""
from __future__ import annotations

import hashlib
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
SERVIS = UYG / "Service" / "BackendService" / "SeferService.swift"
VM = UYG / "ViewModel" / "SeferViewModel.swift"
GORUNUM = UYG / "Components" / "Sefer" / "SeferView.swift"
METIN = UYG / "Components" / "Sefer" / "SeferMetin.swift"
LOC = UYG / "Localization"
PAKET = KOK / "ContentPacks" / "sefer"
DEFTER = KOK / "tools" / "i18n" / "kalib433_onaysiz_tr.txt"
ONAYLI = KOK / "tools" / "i18n" / "kalib433_onayli.txt"
DEFTER_110 = KOK / "tools" / "i18n" / "karar110_onaysiz_tr.txt"
SRV_KALIB = "src/features/sefer/sefer.kalibrasyon.ts"

TR_AD = "CryptoHighway/Localization/tr.lproj/Sefer.strings"
TABLOLAR = {
    "en": (LOC / "en.lproj" / "Sefer.strings", PAKET / "Sefer.en.strings.pending"),
    "tr": (LOC / "tr.lproj" / "Sefer.strings", PAKET / "Sefer.tr.strings.pending"),
}
# Blok 433-I'nin yeni anahtarları (EN kanonik; TR K1 defterinde).
YENI = ("sefer.calibration.error.windowOpen", "sefer.calibration.error.top")
# Server arayüzü → iOS yapısı.
DTO = (("KalibrasyonDurumu", "SeferKalibrasyonDurumu"),
       ("KalibrasyonPenceresi", "SeferKalibrasyonPenceresi"),
       ("KalibrasyonYatirSonucu", "SeferKalibrasyonSonucu"))
# Onay 97 (3 ONAY · 0 DÜZELT): anahtar → (tablo adı, sha256[:12] TR, sha256[:12] EN).
ONAY97: dict[str, tuple[str, str, str]] = {
    "sefer.calibration.error.windowOpen": ("Sefer", "6aa53c1a0ace", "2601f8bc7ca9"),
    "sefer.calibration.error.top": ("Sefer", "306d403e629a", "9fe15607b908"),
    "uyanis.cuzdan.hareket.SEFER_KALIBRASYON": ("SKUyanis", "21f87d7074ae", "6bca84a2f82e"),  # Onay 293 (KARAR 44 b)
}
# Sunucu kodu → VM'de beklenen eşleme parçası.
HATA_BEK = {
    "SEFER_KALIBRASYON_KAPALI": "SKM3KokDurumu.kapali.metin",
    "SEFER_KALIBRASYON_PENCERE_ACIK": '"sefer.calibration.error.windowOpen"',
    "SEFER_KALIBRASYON_TAVAN": '"sefer.calibration.error.top"',
}

SATIR = re.compile(r'^\s*(?:/\*[^*]*\*/\s*)?"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)


def coz(s: str) -> str:
    return re.sub(r"\\(.)", lambda m: {"n": "\n", "t": "\t"}.get(m.group(1), m.group(1)), s)


def tablo(p: Path) -> dict[str, str]:
    return {coz(m.group(1)): coz(m.group(2)) for m in SATIR.finditer(p.read_text(encoding="utf-8"))} if p.is_file() else {}


def yedek(metin: str) -> dict[str, str]:
    return {coz(m.group(1)): coz(m.group(2))
            for m in re.finditer(r'^\s*"((?:[^"\\]|\\.)*)":\s*"((?:[^"\\]|\\.)*)",?\s*$', metin, re.M)}


def ts_alanlar(ts: str, ad: str) -> list[str] | None:
    m = re.search(r"export interface " + ad + r"\s*\{(.*?)\n\}", ts, re.S)
    if not m:
        return None
    return re.findall(r"^\s*readonly (\w+)\??:", m.group(1), re.M)


def sw_alanlar(sw: str, ad: str) -> list[str] | None:
    m = re.search(r"struct " + ad + r"\b[^{]*\{(.*?)\n\}", sw, re.S)
    if not m:
        return None
    return re.findall(r"^\s*let (\w+):", m.group(1), re.M)


def blok(kaynak: str, imza: str) -> str:
    """`imza` ile başlayan Swift fonksiyonunun gövdesi (süslü parantez dengesiyle)."""
    i = kaynak.find(imza)
    if i < 0:
        return ""
    j = kaynak.find("{", i)
    derinlik = 0
    for k in range(j, len(kaynak)):
        if kaynak[k] == "{":
            derinlik += 1
        elif kaynak[k] == "}":
            derinlik -= 1
            if derinlik == 0:
                return kaynak[i:k + 1]
    return kaynak[i:]


def defter_oku() -> dict[tuple[str, str], str]:
    out: dict[tuple[str, str], str] = {}
    if DEFTER.is_file():
        for s in DEFTER.read_text(encoding="utf-8").splitlines():
            if s.strip() and not s.startswith("#"):
                p = s.split("\t")
                if len(p) == 3:
                    out[(p[0], coz(p[1]))] = coz(p[2])
    return out


def main() -> int:
    bulgu: list[str] = []
    sunucu = ortak_kok("ev")
    try:
        srv = (sunucu / SRV_KALIB).read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 ÖLÇÜLEMEDİ: Server dosyası okunamadı ({sunucu.name}): {e}")
        return 2
    servis = SERVIS.read_text(encoding="utf-8")
    vm = VM.read_text(encoding="utf-8")
    gorunum = GORUNUM.read_text(encoding="utf-8")
    yd = yedek(METIN.read_text(encoding="utf-8"))

    # D1
    if not re.search(r"^\s*let kalibrasyon: SeferKalibrasyonDurumu\?", servis, re.M):
        bulgu.append("D1 `SeferDurumu.kalibrasyon: SeferKalibrasyonDurumu?` yok (opsiyonel: bayrak kapalı = alan yok)")
    for ts_ad, sw_ad in DTO:
        bek = ts_alanlar(srv, ts_ad)
        got = sw_alanlar(servis, sw_ad)
        if bek is None:
            bulgu.append(f"V1 Server `{ts_ad}` arayüzü yok ({sunucu.name})")
        elif got is None:
            bulgu.append(f"D1 `struct {sw_ad}` yok")
        elif got != bek:
            bulgu.append(f"D1 `{sw_ad}` alanları {got} ≠ Server `{ts_ad}` {bek} (birebir, aynı sıra)")

    # P1
    post = blok(servis, "func kalibrasyonYatir(")
    if not post:
        bulgu.append("P1 `SeferService.kalibrasyonYatir(` yok")
    else:
        if 'Endpoint(path: "/sefer/kalibrasyon", method: .POST)' not in post:
            bulgu.append("P1 `/sefer/kalibrasyon` `.POST` uç noktası yok")
        if "Optional<EmptyRequestBody>.none" not in post:
            bulgu.append("P1 gövde boş değil (`Optional<EmptyRequestBody>.none` beklenir)")
        if "SeferKalibrasyonZarfi" not in post:
            bulgu.append("P1 zarf `SeferKalibrasyonZarfi` (`data`) çözülmüyor")

    # H1
    kodlar = sorted(set(re.findall(r"HttpError\(\s*\d+\s*,[^;]*?'(SEFER_KALIBRASYON_[A-Z_]+)'", srv, re.S)))
    if len(kodlar) < 3:
        bulgu.append(f"V1 VAKUM Server kalibrasyon kodu {len(kodlar)} < 3")
    yatir = blok(vm, "func kalibrasyonYatir(")
    if not yatir:
        bulgu.append("H1 `SeferViewModel.kalibrasyonYatir(` yok")
    for kod in kodlar:
        bek = HATA_BEK.get(kod)
        if bek is None:
            bulgu.append(f"H1 Server yeni kod {kod} — VM eşlemesi ve HATA_BEK yazılır")
            continue
        if not re.search(r'"' + kod + r'"\)?\s*:?[^\n]*' + re.escape(bek), vm):
            bulgu.append(f"H1 VM {kod} → {bek} eşlemesi yok")
    if "ErrorMapper.toAppError" not in blok(vm, "static func kalibrasyonHatasi("):
        bulgu.append("H1 öteki hatalar (bakiye INSUFFICIENT_USD) ErrorMapper yolundan geçmiyor")
    if "vm.kalibrasyonHatasi" not in blok(gorunum, "private func kalibrasyonBlogu("):
        bulgu.append("H1 kalibrasyon hatası kartın içinde çizilmiyor (hata yerinde)")

    # G1
    g = blok(gorunum, "private func kalibrasyonBlogu(")
    if not g:
        bulgu.append("G1 `kalibrasyonBlogu` yok")
    else:
        # Düğmeyi doğuran dal: alan VAR + pencere YOK + sunucunun `basamak + 1`'i.
        if not re.search(r"if let k = d\.kalibrasyon, k\.pencere == nil, b\.basamak == k\.basamak \+ 1 \{\s*\n\s*yatirDugmesi\(", g):
            bulgu.append("G1 düğme `d.kalibrasyon` varlığına bağlı değil "
                         "(`if let k = d.kalibrasyon, k.pencere == nil, b.basamak == k.basamak + 1 { yatirDugmesi(`)")
        if g.count("yatirDugmesi(") != 1:
            bulgu.append(f"G1 `yatirDugmesi(` {g.count('yatirDugmesi(')} kez (tek dal, 1 olmalı)")
        # Canlı sayaç yalnız sunucunun açık penceresinde.
        if not re.search(r"if let k = d\.kalibrasyon, let p = k\.pencere, p\.hedefBasamak == b\.basamak \{", g):
            bulgu.append("G1 sayaç sunucunun açık penceresine bağlı değil (`p.hedefBasamak == b.basamak`)")
        dugme = blok(gorunum, "private func yatirDugmesi(")
        if "yatirDugmesi(" not in g or not re.search(r"Button\s*\{[^}]*vm\.kalibrasyonYatir\(\)", dugme, re.S):
            bulgu.append("G1 «YATIR» `yatirDugmesi` içinde `Button { … vm.kalibrasyonYatir() }` değil")
        if 'SeferMetin.cogul("sefer.calibration.counter"' not in g:
            bulgu.append("G1 canlı sayaç `sefer.calibration.counter` basılmıyor")
        if '"sefer.calibration.rungUp"' not in g:
            bulgu.append("G1 `sefer.calibration.rungUp` basılmıyor")
    if "BİLEREK BASILMIYOR" in gorunum:
        bulgu.append("G1 «BİLEREK BASILMIYOR» notu duruyor — sayaç doğdu, not kalkar")

    # T1
    tablolar = {d: (tablo(c), tablo(b)) for d, (c, b) in TABLOLAR.items()}
    for a in YENI:
        for d, (canli, bek) in tablolar.items():
            if not canli.get(a, "").strip():
                bulgu.append(f"T1 {d} canlı tabloda {a} yok")
            if bek.get(a) != canli.get(a):
                bulgu.append(f"T1 {d} .pending {a} canlı tablodan farklı")
        if yd.get(a) != tablolar["en"][0].get(a):
            bulgu.append(f"T1 enYedek {a} EN tablodan farklı")

    # K1 — onay 97
    defter = defter_oku()
    sha = lambda v: hashlib.sha256(v.encode("utf-8")).hexdigest()[:12]
    for a, (ad, s_tr, s_en) in ONAY97.items():
        for dil, bek in (("tr", s_tr), ("en", s_en)):
            v = tablo(LOC / f"{dil}.lproj" / f"{ad}.strings").get(a)
            if v is None:
                bulgu.append(f"K1 onay 97 {a} {dil} tabloda yok")
            elif sha(v) != bek:
                bulgu.append(f"K1 onay 97 {a} {dil} sha {sha(v)} ≠ onaylanan {bek} — yeni söz yeni onay ister")
    for (g_ad, a) in defter:
        bulgu.append(f"K1 onaysız defterde satır {a}" + (" — onaylı (onay 97) satır geri döndü, ters kural" if a in ONAY97 else ""))
    d110 = DEFTER_110.read_text(encoding="utf-8") if DEFTER_110.is_file() else ""
    for a in ONAY97:
        if f"\t{a}\t" in d110:
            bulgu.append(f"K1 onaylı (onay 97) {a} karar110 onaysız defterine döndü — ters kural")
    onayli: dict[str, tuple[str, str]] = {}
    if not ONAYLI.is_file():
        bulgu.append(f"K1 {ONAYLI.name} yok (ölçülemedi, temiz değil)")
    else:
        for satir in ONAYLI.read_text(encoding="utf-8").splitlines():
            if satir.strip() and not satir.startswith("#"):
                p = satir.split("\t")
                if len(p) != 4:
                    bulgu.append(f"K1 onaylı satırı 4 sütun değil: {satir[:60]}")
                    continue
                onayli[p[1]] = (p[2], p[3])
    for a, (_ad, s_tr, s_en) in ONAY97.items():
        if onayli.get(a) != (s_tr, s_en):
            bulgu.append(f"K1 onaylı defter {a} {onayli.get(a)} ≠ onay 97 ({s_tr}, {s_en})")
    for a in sorted(set(onayli) - set(ONAY97)):
        bulgu.append(f"K1 onaylı defterde çapasız satır {a}")

    ozet = f"kök {sunucu.name} · Server kod {len(kodlar)} · yeni anahtar {len(YENI)} · defter {len(defter)}"
    if bulgu:
        print(f"🔴 sefer_kalibrasyon_433_guard: {len(bulgu)} bulgu [{ozet}]")
        for b in bulgu:
            print("   ·", b)
        return 1
    print(f"✅ sefer_kalibrasyon_433_guard: DTO ≡ Server · POST boş gövde · {len(kodlar)} kod adıyla · "
          f"düğme alan varlığına bağlı · sayaç + rungUp basılı · onay 97 {len(onayli)}/3 sha çivili, defter {len(defter)} [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
