#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
LFA LASER ÖNİZLEMESİ — soğuk açılışta birikim Server'dan (iOS Blok 348 · KARAR 112 D-2)

═══ KUSUR (ölçüldü) ═══════════════════════════════════════════════════════════
Server `GET /v3/tycoon/overload/preview` ucunu "ekran soğuk açılışta boş
kalmasın" diye kurdu (`tycoon.service.ts` `previewPassiveHarvest`: birikim,
oran, tavan, `canClaim`). iOS onu hiç çağırmıyordu (`git grep overload/preview`
= 0; `TycoonService` yalnız POST): oyuncu birikimi, oranı ve tavanı ancak
parayı TAHSİL ETTİKTEN sonra görüyordu. RN 340 (`LaserYieldCard`) önizlemeyle
doğdu; iOS aynı durumlara iner: ready · none · OFFLINE · canClaim:false · 403.

═══ YASALAR ═══════════════════════════════════════════════════════════════════
  L1  ÇAĞRI       `TycoonService` `GET /v3/tycoon/overload/preview` ucunu
                  `TycoonOnizlemeYaniti` ile okur; VM `onizlemeOku()` onu
                  çağırır; ekran açılınca (`.onAppear`) okunur; hasat
                  sonrası VM önizlemeyi tazeler.
  L2  DTO AYNASI  Swift `TycoonOnizleme` alanları = Server önizleme dönüşünün
                  anahtarları (`...RATE_META` açılır); hepsi ZORUNLU (opsiyonel
                  alan = eksikte sessiz sıfır → yasak).
  L3  LİTERAL 0   Laser dosyalarının KODUNDA oran/tavan/eşik sabiti 0:
                  Server sabitlerinin değeri (P1X_PER_HOUR · $ karşılığı ·
                  MAX_OFFLINE_HOURS saat dizesi), sabit adları, `?? <sayı>`
                  ile önizleme alanı doldurma, `SureBirimi.saat(<sayı>)`.
  L4  TEK GÖRÜNÜM Ekran kartı yalnız `LaserHasatGorunumu.hesapla(tycoonVM.onizleme…)`
                  çizer; OFFLINE rozeti `sk.rozet.cevrimdisi`; kapı
                  `SKOdulDuvari(kaynak: "lfa_laser")`; tavan satırı
                  `AppLocale.plural("lfa.laser.status.capped", …)`.
  L5  OFFLINE     Önizleme hatası `.cevrimdisi`; VM/ekran kendi
                  `TycoonOnizleme(` örneğini UYDURMAZ.
  L6  403         Hasat 403 `ACCOUNT_LINK_REQUIRED` → `.presentAccountLink`
                  ("lfa_laser"), KARAR 53/36 bağlama yolu.
  L7  METİN       `lfa.laser.status.capped` (stringsdict) EN/TR = mevcut
                  `lfa.laser.harvestBody` (sayısız varyant, onay 52 D-4) + tavan
                  yan cümlesi, sayı çoğul jetonuyla DTO'dan; biçim onay 52 baytı; TR satırları onay 52'de
                  ONAY: `karar110_onaysiz_tr.txt`e dönerse 🔴 (ters kural).
  L8  FİKSTÜR     gerçek `TycoonOnizleme.swift` derlenir ve koşar (ÇÖZ ·
                  OFFLINE · READY · NONE · TAVAN · KAPI · CLAIM0).
  L9  TEK AD      (onay 51 §D D-1 · D-3; KARAR 57 · 113 b · 111) ürünün adı
                  her yerde `lfa.laser.yieldTitle` («Laser Verimi» / "Laser
                  Yield"): bilgi sheet başlığı `harvestTitle` ve rehber alt
                  satırı `lfa.tut.nav.laser.sub` o adla başlar, mekanizma sözü
                  «hasat» (EN harvest) kalır; `lfa.laser.*` + rehber satırında
                  «Master» 0 (Server formülü yalnız süre). TR satırları onay 52'de
                  ONAY: deftere dönerse 🔴 (ters kural).
  VAKUM           dosya/çapa yoksa çıkış 2 (ölçülemedi ≠ temiz).

Ortam: iOS kökü `LASER_KOK` (mutasyon kopyası), sunucu kökü
`SK_SUNUCU_WORKTREE` / `CHW_SERVER` (`tools/ortak/sunucu_kok.py`).
Kullanım:  python3 tools/numbers/laser_onizleme_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""
from __future__ import annotations

import os
import pathlib
import plistlib
import re
import subprocess
import sys
import tempfile

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import yorumsuz  # noqa: E402
from sunucu_kok import ortak_kok  # noqa: E402

BURASI = pathlib.Path(__file__).resolve().parent
IOS_KOK = pathlib.Path(os.environ.get("LASER_KOK") or BURASI.parents[1])
UYG = IOS_KOK / "CryptoHighway"
SERVIS = UYG / "Service/BackendService/TycoonService.swift"
MODEL = UYG / "Service/BackendService/TycoonOnizleme.swift"
VM = UYG / "ViewModel/TycoonViewModel.swift"
EKRAN = UYG / "View/Main/Game/LFALaserView.swift"
LOC = UYG / "Localization"
DEFTER = IOS_KOK / "tools/i18n/karar110_onaysiz_tr.txt"
PROBE = BURASI / "laser_onizleme_probe.swift"

SRV = ortak_kok("ev")
SRV_SERVIS = SRV / "src/features/v3-tycoon/tycoon.service.ts"

TR_DICT_REL = "CryptoHighway/Localization/tr.lproj/Localizable.stringsdict"
TR_LZ_REL = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
ONAY52_CAPPED = {"en": "What the laser built while you were gone. It stops filling at %#@hours@.",
                 "tr": "Sen yokken lazerin ürettiği. %#@hours@ dolmayı bırakır."}
# L9 · onay 51 §D bayt bayt (D-1 RN 340 `lfa.laser.info.yieldTitle` emojisiz · D-3 onay 51 adayı)
TEK_AD = {
    "en": {"lfa.laser.harvestTitle": "Laser Yield — Server Harvest",
           "lfa.tut.nav.laser.sub": "Laser Yield — server harvest"},
    "tr": {"lfa.laser.harvestTitle": "Laser Verimi — Sunucu Hasadı",
           "lfa.tut.nav.laser.sub": "Laser Verimi — sunucu hasadı"},
}
TABAN_IDDIA = 33   # Blok 348 ölçümü: fikstür 33 iddia koşar; azı kördür


def vakum(m: str) -> int:
    print("🔴 VAKUM: " + m + " — ölçülemedi, temiz DEĞİL")
    return 2


def govde(metin: str, bas: str) -> str | None:
    """`bas` desenindeki ilk `{`ten eşleşen `}`e kadar gövde."""
    m = re.search(bas, metin)
    if not m:
        return None
    i = metin.find("{", m.start())
    if i < 0:
        return None
    d = 0
    for j in range(i, len(metin)):
        if metin[j] == "{":
            d += 1
        elif metin[j] == "}":
            d -= 1
            if d == 0:
                return metin[i + 1:j]
    return None


def strings_degeri(yol: pathlib.Path, anahtar: str) -> str | None:
    m = re.search(r'^"' + re.escape(anahtar) + r'" = "((?:[^"\\]|\\.)*)";$', yol.read_text(encoding="utf-8"), re.M)
    return m.group(1) if m else None


def server_olc(srv: str) -> tuple[set[str], dict[str, str]] | None:
    """Önizleme dönüşünün anahtarları + Server sabitleri."""
    g = govde(srv, r"export const previewPassiveHarvest\s*=\s*async")
    meta = re.search(r"const RATE_META\s*=\s*\{(.*?)\}\s*as const", srv, re.S)
    p1x = re.search(r"const P1X_PER_HOUR\s*=\s*([\d_]+)", srv)
    saat = re.search(r"const MAX_OFFLINE_HOURS\s*=\s*(\d+)", srv)
    if g is None or not meta or not p1x or not saat:
        return None
    ret = re.search(r"return\s*\{(.*?)\};", g, re.S)
    if not ret:
        return None
    anahtar: set[str] = set()
    for s in yorumsuz(ret.group(1)).splitlines():
        s = s.strip()
        if s.startswith("...RATE_META"):
            anahtar |= set(re.findall(r"(\w+)\s*:", meta.group(1)))
        else:
            k = re.match(r"(\w+)\s*[:,]", s)
            if k:
                anahtar.add(k.group(1))
    return anahtar, {"p1x": p1x.group(1).replace("_", ""), "saat": saat.group(1)}


def swift_dize_literalleri(kod: str) -> list[str]:
    return re.findall(r'"((?:[^"\\\n]|\\.)*)"', kod)


def fikstur() -> tuple[str, int, str]:
    dev = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
    with tempfile.TemporaryDirectory(prefix="chw-laser-348-") as d:
        ikili = pathlib.Path(d) / "probe"
        r = subprocess.run(
            ["xcrun", "swiftc", "-O", "-parse-as-library", str(MODEL), str(PROBE), "-o", str(ikili)],
            capture_output=True, text=True, env={**os.environ, "DEVELOPER_DIR": dev}, timeout=600)
        if r.returncode != 0:
            return "DERLENMEDI", r.returncode, (r.stderr or r.stdout)[-2000:]
        k = subprocess.run([str(ikili)], capture_output=True, text=True, timeout=120)
        return "KOSTU", k.returncode, k.stdout + k.stderr


def main() -> int:
    for ad, p in (("TycoonService", SERVIS), ("TycoonOnizleme", MODEL), ("TycoonViewModel", VM),
                  ("LFALaserView", EKRAN), ("fikstür", PROBE), ("onaysız TR defteri", DEFTER),
                  ("Server tycoon.service", SRV_SERVIS)):
        if not p.is_file():
            return vakum(f"{ad} dosyası yok: {p}")
    olcum = server_olc(SRV_SERVIS.read_text(encoding="utf-8"))
    if olcum is None:
        return vakum("Server `previewPassiveHarvest` dönüşü / RATE_META / sabitler ayrıştırılamadı")
    srv_anahtar, sabit = olcum
    if len(srv_anahtar) < 8:
        return vakum(f"Server önizleme anahtarı {len(srv_anahtar)} (< 8)")

    servis = yorumsuz(SERVIS.read_text(encoding="utf-8"))
    model = yorumsuz(MODEL.read_text(encoding="utf-8"))
    vm = yorumsuz(VM.read_text(encoding="utf-8"))
    ekran = yorumsuz(EKRAN.read_text(encoding="utf-8"))
    ihlal: list[str] = []

    # ── L1 · çağrı ───────────────────────────────────────────────────────
    onz = govde(servis, r"func\s+previewPassiveHarvest\s*\(")
    if onz is None:
        ihlal.append("L1 `TycoonService.previewPassiveHarvest` yok — önizleme ucunu çağıran 0")
    else:
        if not re.search(r'Endpoint\(\s*path:\s*"/v3/tycoon/overload/preview"\s*,\s*method:\s*\.GET\s*\)', onz):
            ihlal.append("L1 önizleme `GET /v3/tycoon/overload/preview` değil")
    if not re.search(r"func\s+previewPassiveHarvest\s*\([^)]*\)\s*->\s*AnyPublisher<\s*TycoonOnizlemeYaniti\s*,", servis):
        ihlal.append("L1 önizleme yanıtı `TycoonOnizlemeYaniti` ile okunmuyor (zorunlu sekiz alan)")
    vm_onz = govde(vm, r"func\s+onizlemeOku\s*\(\s*\)")
    if vm_onz is None or "TycoonService.shared.previewPassiveHarvest(" not in vm_onz:
        ihlal.append("L1 VM `onizlemeOku()` önizleme ucunu çağırmıyor")
    vm_hasat = govde(vm, r"func\s+claimPassiveHarvest\s*\(")
    if vm_hasat is None:
        return vakum("VM `claimPassiveHarvest` çapası yok")
    if "self.onizlemeOku()" not in vm_hasat:
        ihlal.append("L1 hasat sonrası önizleme tazelenmiyor (`self.onizlemeOku()` yok)")
    acilis = govde(ekran, r"\.onAppear\s*")
    if acilis is None or "tycoonVM.onizlemeOku()" not in acilis:
        ihlal.append("L1 ekran açılınca önizleme okunmuyor (`.onAppear` içinde `tycoonVM.onizlemeOku()` yok)")

    # ── L2 · DTO aynası ──────────────────────────────────────────────────
    st = govde(model, r"struct\s+TycoonOnizleme\s*:\s*Decodable")
    if st is None:
        return vakum("`struct TycoonOnizleme: Decodable` çapası yok")
    alanlar = dict(re.findall(r"^\s*let\s+(\w+)\s*:\s*([\w?]+)", st, re.M))
    if set(alanlar) != srv_anahtar:
        ihlal.append(f"L2 alan kümesi ayrışık: Swift {sorted(alanlar)} ≠ Server {sorted(srv_anahtar)}")
    opsiyonel = sorted(a for a, t in alanlar.items() if t.endswith("?"))
    if opsiyonel:
        ihlal.append(f"L2 opsiyonel alan {opsiyonel} — eksik alan sessiz sıfır olur (zorunlu olmalı)")
    if re.search(r"decodeIfPresent", st):
        ihlal.append("L2 `decodeIfPresent` — eksik alan okunamadı sayılmalı")
    if not re.search(r"struct\s+TycoonOnizlemeYaniti\s*:\s*Decodable\s*\{\s*let\s+data\s*:\s*TycoonOnizleme\s*\}", model):
        ihlal.append("L2 `TycoonOnizlemeYaniti.data` zorunlu `TycoonOnizleme` değil")

    # ── L3 · literal 0 ───────────────────────────────────────────────────
    p1x = sabit["p1x"]
    dolar = str(int(p1x) // 100)
    yasak = [
        (re.compile(r"(?<![\d_])" + r"_?".join(p1x) + r"(?![\d_])"), f"P1X_PER_HOUR değeri {p1x}"),
        (re.compile(r"(?<![\d_.,])" + r"[_.,]?".join(dolar) + r"(?![\d_])"), f"saatlik $ karşılığı {dolar}"),
        (re.compile(r"MAX_OFFLINE|P1X_PER_HOUR|RATE_META"), "Server sabit adı"),
        (re.compile(r"\b(maxHours|ratePerHour|pendingAmount|offlineHours)\s*\?\?\s*[\d\"]"), "önizleme alanı `?? sabit`"),
        (re.compile(r"SureBirimi\.saat\(\s*\d"), "`SureBirimi.saat(<sayı>)`"),
    ]
    saat_dize = re.compile(r"\b" + sabit["saat"] + r"\s*(h|hours?|sa|saat\w*)\b", re.I)
    for ad, kod in (("TycoonService", servis), ("TycoonOnizleme", model), ("TycoonViewModel", vm), ("LFALaserView", ekran)):
        for rx, neden in yasak:
            # Hasat (POST) yanıtının eski sarmalsız biçimi `TycoonHarvestResponse`
            # `claimed ?? false` ile gelir: claimed yoksa sonuç bloğu çizilmez, yani
            # `offlineHours ?? 0` ekrana sayı basmaz. Önizleme yolu bu kuralın tam
            # kapsamındadır (model · VM · ekran).
            if ad == "TycoonService" and "?? sabit" in neden:
                continue
            for m in rx.finditer(kod):
                ihlal.append(f"L3 {ad}: {neden} — `{m.group(0)}` (sayı Server DTO'sundan okunur)")
        for lit in swift_dize_literalleri(kod):
            if saat_dize.search(lit):
                ihlal.append(f"L3 {ad}: dize içinde tavan saati «{lit[:40]}»")

    # ── L4 · tek görünüm ─────────────────────────────────────────────────
    if not re.search(r"LaserHasatGorunumu\.hesapla\(\s*tycoonVM\.onizleme\s*,", ekran):
        ihlal.append("L4 kart `LaserHasatGorunumu.hesapla(tycoonVM.onizleme, …)` okumuyor")
    if 'SKRozet(metin: AppLocale.t("sk.rozet.cevrimdisi"' not in ekran:
        ihlal.append("L4 OFFLINE rozeti `sk.rozet.cevrimdisi` değil")
    if 'SKOdulDuvari(kaynak: "lfa_laser")' not in ekran:
        ihlal.append("L4 canClaim:false ödül duvarı (`SKOdulDuvari(kaynak: \"lfa_laser\")`) yok")
    if not re.search(r'AppLocale\.plural\(\s*"lfa\.laser\.status\.capped"', ekran):
        ihlal.append("L4 tavan satırı `AppLocale.plural(\"lfa.laser.status.capped\", …)` değil")
    for anahtar in ("lfa.laser.status.ready", "lfa.laser.status.none"):
        if f'AppLocale.t("{anahtar}")' not in ekran:
            ihlal.append(f"L4 `{anahtar}` çizilmiyor")
    if not re.search(r"P1XSymbol\.dolar\(\s*\w+\.bekleyenP1X", ekran) and \
            not re.search(r"P1XSymbol\.dolar\(\s*bekleyen\s*,", ekran):
        ihlal.append("L4 birikim sayısı `bekleyenP1X`ten (Server dizesi) basılmıyor")

    # ── L5 · OFFLINE ─────────────────────────────────────────────────────
    if vm_onz is not None and not re.search(r"\.failure.*?self\.onizleme\s*=\s*\.cevrimdisi", vm_onz, re.S):
        ihlal.append("L5 önizleme hatası `.cevrimdisi` yazmıyor (okunamadı ≠ boş)")
    for ad, kod in (("TycoonViewModel", vm), ("LFALaserView", ekran)):
        if re.search(r"\bTycoonOnizleme\s*\(", kod):
            ihlal.append(f"L5 {ad} kendi `TycoonOnizleme(` örneğini kuruyor — sayı uydurulur")

    # ── L6 · 403 ─────────────────────────────────────────────────────────
    if ".accountLinkRequired" not in vm_hasat or \
            not re.search(r"\.presentAccountLink\s*,\s*object:\s*\"lfa_laser\"", vm_hasat):
        ihlal.append("L6 hasat 403 `ACCOUNT_LINK_REQUIRED` bağlama yoluna (`.presentAccountLink` \"lfa_laser\") gitmiyor")

    # ── L7 · metin ───────────────────────────────────────────────────────
    # Blok 348 eki (onay 52 D-4): `harvestBody` artık sayısız varyant (DTO okunamazken);
    # tavan cümlesi = o cümle + tavan yan cümlesi, sayı jetonla `maxHours`tan. Biçim onay 52 baytı.
    for dil, yan, other_bek in (("en", " It stops filling at %#@hours@.", "%d hours"),
                                ("tr", " %#@hours@ dolmayı bırakır.", "%d saatte")):
        govde_metni = strings_degeri(LOC / f"{dil}.lproj/Localizable.strings", "lfa.laser.harvestBody")
        if govde_metni is None:
            return vakum(f"{dil} `lfa.laser.harvestBody` yok (rol çapası)")
        try:
            sd = plistlib.loads((LOC / f"{dil}.lproj/Localizable.stringsdict").read_bytes())
            giris = sd["lfa.laser.status.capped"]
            bicim, h = giris["NSStringLocalizedFormatKey"], giris["hours"]
        except (OSError, KeyError, TypeError, plistlib.InvalidFileException):
            ihlal.append(f"L7 {dil} stringsdict `lfa.laser.status.capped` yok")
            continue
        if bicim != ONAY52_CAPPED[dil]:
            ihlal.append(f"L7 {dil} biçim «{bicim}» ≠ onay 52 «{ONAY52_CAPPED[dil]}»")
        if bicim != govde_metni + yan:
            ihlal.append(f"L7 {dil} biçim «{bicim}» ≠ harvestBody rolü «{govde_metni + yan}»")
        if h.get("other") != other_bek or h.get("NSStringFormatValueTypeKey") != "d":
            ihlal.append(f"L7 {dil} çoğul `other` «{h.get('other')}» ≠ «{other_bek}»")
        if dil == "en" and h.get("one") != "%d hour":
            ihlal.append(f"L7 en çoğul `one` «{h.get('one')}» ≠ «%d hour»")
        if dil == "tr":
            defter = DEFTER.read_text(encoding="utf-8")
            for yol in ("lfa.laser.status.capped/NSStringLocalizedFormatKey", "lfa.laser.status.capped/hours/other"):
                if f"{TR_DICT_REL}\t{yol}\t" in defter:
                    ihlal.append(f"L7 TR `{yol}` onaylı (onay 52) deftere döndü — ters kural (KARAR 81 c)")

    # ── L9 · tek ad ──────────────────────────────────────────────────────
    defter_metni = DEFTER.read_text(encoding="utf-8") + "\n"
    for dil, beklenen in TEK_AD.items():
        tablo = LOC / f"{dil}.lproj/Localizable.strings"
        ad = strings_degeri(tablo, "lfa.laser.yieldTitle")
        if not ad:
            return vakum(f"{dil} `lfa.laser.yieldTitle` yok (ürün adı çapası)")
        for anahtar, bek in beklenen.items():
            v = strings_degeri(tablo, anahtar)
            if v != bek:
                ihlal.append(f"L9 {dil} `{anahtar}` «{v}» ≠ «{bek}» (onay 51 §D)")
            elif not v.startswith(ad + " — "):
                ihlal.append(f"L9 {dil} `{anahtar}` ürün adıyla («{ad}») başlamıyor — aynı ürüne ikinci ad")
            if dil == "tr" and f"{TR_LZ_REL}\t{anahtar}\t" in defter_metni:
                ihlal.append(f"L9 TR `{anahtar}` onaylı (onay 52) deftere döndü — ters kural (KARAR 81 c)")
        metin = tablo.read_text(encoding="utf-8")
        for m in re.finditer(r'^"(lfa\.laser\.[\w.]+|lfa\.tut\.nav\.laser\.sub)" = "((?:[^"\\]|\\.)*)";$', metin, re.M):
            if re.search(r"(?i)master", m.group(2)):
                ihlal.append(f"L9 {dil} `{m.group(1)}` «{m.group(2)[:50]}» Master'ı hasada bağlıyor — Server formülü yalnız süre")

    # ── L8 · fikstür ─────────────────────────────────────────────────────
    asama, rc, cikti = fikstur()
    yesil = 0
    if asama == "DERLENMEDI":
        print(cikti)
        ihlal.append("L8 fikstür DERLENMEDİ (derlenmeyen kanıt kanıt değildir)")
    else:
        yesil, kirmizi = cikti.count("  ✓ "), cikti.count("  ✕ ")
        for s in cikti.splitlines():
            if s.startswith("  ✕ "):
                ihlal.append("L8 " + s.strip())
        if yesil + kirmizi < TABAN_IDDIA:
            return vakum(f"fikstür {yesil + kirmizi} iddia koştu (< {TABAN_IDDIA})")
        if rc != 0 and not kirmizi:
            ihlal.append(f"L8 fikstür rc={rc}")

    if ihlal:
        print(f"🔴 LFA LASER ÖNİZLEMESİ — {len(ihlal)} ihlal (KARAR 112 D-2):")
        for s in ihlal:
            print("   ✕ " + s)
        return 1
    print(f"✅ LFA Laser önizlemesi: GET preview ekran açılınca + hasat sonrası · DTO {len(srv_anahtar)} alan "
          f"Server ile birebir, zorunlu · oran/tavan literal 0 · OFFLINE/ödül duvarı/403 yolu · "
          f"tavan satırı harvestBody rolü (EN+TR, onay 52) · tek ad «Laser Verimi» (sheet + rehber) · "
          f"fikstür {yesil} iddia")
    return 0


if __name__ == "__main__":
    sys.exit(main())
