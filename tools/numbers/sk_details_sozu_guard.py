#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
SUNUCU SÖZÜ NÖBETİ — istemciye açık hata `details`indeki oyuncu cümlesi
(`{…bağlam, en, tr}`) iOS'ta yerel kataloğun ÖNÜNDE çizilir
(2026-10-09 iOS Blok 137, orkestra local_1ba99a12; Server Blok 125 / 136)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
DERSLER KARAR 85: Server merkez katmanı `details`ı yalnız `istemciyeAcik`
işaretli hatada yazar; oyuncu cümlesi `oyuncuHatasi(…, {en, tr})` ile düz
`details: {<bağlam>, en, tr}` olarak gider (Blok 125). iOS bu cümleyi
okumuyordu:
  · forge `POST /sk/forge/strike` reddi yalnız KODdan katalog satırı kuruyordu
    → `MATERIAL_IN_USE` · `MATERIAL_NOT_IDENTICAL` · `NO_KEYS` (katalogda
    karşılığı yok) "bu adım şu an atılamaz" genel satırına düşüyordu,
  · eşya aktarımı 409 `SK_ITEM_NOT_TRANSFERABLE` sunucunun cümlesini değil
    `errors.sk.notTransferable` kataloğunu çiziyordu,
  · paket `PACK_CURRENCY_CLOSED` okuyordu ama yorumu "ara katman `details`i
    yazmıyor" diyordu (Blok 125'ten beri yanlış).

═══ YASALAR ══════════════════════════════════════════════════════════════════
  S1 · OKUYUCU   — `APIError` `backendDetails` (gövdenin `details` nesnesi) ve
                   `sunucuSozu` (uygulama dili TR → `details.tr`, yoksa
                   `details.en`) taşır; dil `AppLocale.code`dan.
  S2 · FORGE     — `SKOrsVurusHatasi.sinifla` `details.blocker == kod` ise
                   sunucu cümlesini (`SKOrsEngelMetniDTO`) engele bağlar; hata
                   metni `SKOrsEngelMetni.metin(kod:sunucu:)`den (sunucu önce,
                   katalog yedek); vuruş ekranı `h.metin` çizer, anahtarı
                   kendisi çözmez.
  S3 · AKTARIM   — `AppError` `sunucuSozu` taşır ve `localizedMessage` onu
                   katalogdan ÖNCE döndürür; `ErrorMapper` sunucu dalında
                   `apiError.sunucuSozu`nu verir; `SK_ITEM_NOT_TRANSFERABLE`
                   eşlemesi yedek olarak durur.
  S4 · ENVANTER  — Server'da `oyuncuHatasi(` atan her dosyanın iOS tüketicisi
                   `TUKETICI`de beyanlı ve beyan doğru (tüketici dosyası sunucu
                   sözünü okuyor; "çağıran yok" beyanında ucun iOS'ta geçişi 0).
                   Server yeni bir oyuncu cümlesi açarsa beyan edilene dek
                   kırmızı.
  S5 · BAYAT     — "ara katman `details`i yazmıyor" yorumu kalmadı.
VAKUM: Server `core/types/error.ts` `oyuncuHatasi` yoksa ya da çağıran 0 ise
YEŞİL DEMEZ (2) — eski sunucu kökünde bu sözleşme ölçülemez.
Mutasyon: `python3 tools/numbers/sk_details_sozu_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

UYG = KOK / "CryptoHighway"
API = UYG / "Service/Core/APIClient.swift"
ORS = UYG / "SK/Ors/SKOrsServisi.swift"
VURUS = UYG / "SK/Ors/SKOrsVurusu.swift"
APPERR = UYG / "Model/AppError.swift"
MAPPER = UYG / "Utils/ErrorMapper.swift"
PAKET = UYG / "SK/Paket/SKPaketServisi.swift"
REFINE = UYG / "ViewModel/RefinementViewModel.swift"

# Server dosyası (src/ altı) → iOS tüketicisi. `None` = iOS'ta çağıran yok
# (ölçüldü); o hâlde `uc` iOS kaynağında 0 geçmeli.
TUKETICI: dict[str, dict] = {
    "features/sk-forge/forge.service.ts": {"ios": ORS, "okur": r"backendDetails"},
    "features/user/item/user.item.service.ts": {"ios": MAPPER, "okur": r"apiError\.sunucuSozu"},
    "features/sk-paket/paket.service.ts": {"ios": PAKET, "okur": r'd\?\["tr"\]'},
    "features/sk-efsane/efsane.service.ts": {"ios": None, "uc": "/sk/legend/claim"},
    # Server 425a (KARAR 130 a · onay 101): LEVELED_ITEM_NOT_TRADABLE — ilan (CreateStoreItem) ve
    # Terminal LIMIT/MARKET SELL `ErrorMapper` → `AppError.localizedMessage` yolundan (Blok 437-I).
    "features/store/item/store.item.service.ts": {"ios": MAPPER, "okur": r"apiError\.sunucuSozu"},
    "features/marketplace/deployment/market.deployment.service.ts": {"ios": MAPPER, "okur": r"apiError\.sunucuSozu"},
    # Server 425b (KARAR 130 b · onay 110): ITEM_RESERVED_ON_MARKET — geçitler Reforge (burnItem ·
    # refineItem) · aktarım · tüketim · hediye. Hediye/aktarım `ErrorMapper` → `localizedMessage`;
    # Reforge `mapRefinementError` ham EN `message` yedeğinden ÖNCE sunucu sözünü döndürür (Blok 470).
    "features/user/item/rezerv.kapisi.ts": {"ios": REFINE, "okur": r"if let soz = error\.sunucuSozu, !soz\.isEmpty \{\s*return soz"},
}


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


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
    sunucu = ortak_kok("ev")
    hata_tipi = sunucu / "src/core/types/error.ts"
    if not hata_tipi.exists() or "export function oyuncuHatasi(" not in hata_tipi.read_text(encoding="utf-8"):
        print(f"🔴 VAKUM: Server `oyuncuHatasi` yok ({sunucu.name}) — sözleşme bu kökte ÖLÇÜLEMEDİ")
        return 2
    for p in (API, ORS, VURUS, APPERR, MAPPER, PAKET, REFINE):
        if not p.exists():
            print(f"🔴 VAKUM: {p.relative_to(KOK)} yok — ölçülemedi")
            return 2

    k: list[str] = []
    api = yorumsuz(API.read_text(encoding="utf-8"))
    ors = yorumsuz(ORS.read_text(encoding="utf-8"))
    vurus = yorumsuz(VURUS.read_text(encoding="utf-8"))
    apperr = yorumsuz(APPERR.read_text(encoding="utf-8"))
    mapper = yorumsuz(MAPPER.read_text(encoding="utf-8"))

    # ── S1 okuyucu ─────────────────────────────────────────────────────────
    det = govde(api, "var backendDetails: [String: Any]?")
    if not det:
        k.append("S1 `APIError.backendDetails` yok")
    elif not re.search(r'json\["details"\]\s+as\?\s+\[String:\s*Any\]', det):
        k.append("S1 `backendDetails` gövdenin `details` nesnesini okumuyor")
    soz = govde(api, "var sunucuSozu: String?")
    if not soz:
        k.append("S1 `APIError.sunucuSozu` yok")
    else:
        if "backendDetails" not in soz:
            k.append("S1 `sunucuSozu` `backendDetails`ten okumuyor")
        if not re.search(r'AppLocale\.code\s*==\s*"tr"', soz):
            k.append("S1 `sunucuSozu` dili `AppLocale.code`dan seçmiyor")
        if not (re.search(r'\["tr"\]', soz) and re.search(r'\["en"\]', soz)):
            k.append("S1 `sunucuSozu` `details.tr` / `details.en` okumuyor")

    # ── S2 forge ───────────────────────────────────────────────────────────
    sinif = govde(ors, "static func sinifla(_ e: Error) -> SKOrsVurusHatasi")
    if not sinif:
        k.append("S2 `SKOrsVurusHatasi.sinifla` yok")
    else:
        if not re.search(r'\["blocker"\]\s+as\?\s+String\)?\s*==\s*kod', sinif):
            k.append("S2 `sinifla` `details.blocker == kod` sınamıyor (başka kodun cümlesi yapışabilir)")
        if not re.search(r"SKOrsEngelMetniDTO\(", sinif):
            k.append("S2 `sinifla` sunucu cümlesini `SKOrsEngelMetniDTO`ya kurmuyor")
        # Engel cümlesi taşıyan iki dal (402 bakiye · 409 engel) ayrı ayrı bağlar.
        for dal in ("402", "409"):
            satir = re.findall(rf"case {dal}:\s*return \.engel\([^\n]*", sinif)
            if not satir or not all(re.search(r",\s*sunucu:\s*sunucu\)", x) for x in satir):
                k.append(f"S2 `sinifla` {dal} dalı sunucu cümlesini engele bağlamıyor (`.engel(kod, sunucu: sunucu)`)")
    if not re.search(r"case\s+engel\(\s*String\s*,\s*sunucu:\s*SKOrsEngelMetniDTO\?", ors):
        k.append("S2 `SKOrsVurusHatasi.engel` sunucu cümlesi taşımıyor")
    metin = govde(govde(ors, "enum SKOrsVurusHatasi"), "var metin: String")
    if not re.search(r"SKOrsEngelMetni\.metin\(\s*kod:\s*\w+\s*,\s*sunucu:\s*\w+\s*\)", metin):
        k.append("S2 `SKOrsVurusHatasi.metin` engeli `SKOrsEngelMetni.metin(kod:sunucu:)`den kurmuyor")
    alt = govde(vurus, "private var altSatir: String")
    if not re.search(r"if let h = hata \{ return h\.metin \}", alt):
        k.append("S2 vuruş ekranı hata satırını `h.metin`den çizmiyor")
    if re.search(r"h\.metinAnahtari", vurus):
        k.append("S2 vuruş ekranı engel anahtarını kendisi çözüyor (sunucu sözü atlanır)")

    # ── S3 aktarım (AppError) ──────────────────────────────────────────────
    if not re.search(r"let\s+sunucuSozu:\s*String\?", apperr):
        k.append("S3 `AppError.sunucuSozu` yok")
    lm = govde(apperr, "var localizedMessage: String")
    i_soz = lm.find("sunucuSozu")
    i_kat = lm.find("AppLocale.t(key)")
    if i_soz < 0 or i_kat < 0 or i_soz > i_kat:
        k.append("S3 `localizedMessage` sunucu sözünü katalogdan ÖNCE döndürmüyor")
    i_srv = mapper.find("case .server(let status, let message):")
    srv = mapper[i_srv:mapper.find("case .decoding", i_srv)] if i_srv >= 0 else ""
    if len(re.findall(r"sunucuSozu:\s*apiError\.sunucuSozu", srv)) < 2:
        k.append("S3 `ErrorMapper` sunucu dalının iki çıkışı da `sunucuSozu: apiError.sunucuSozu` vermiyor")
    if '"SK_ITEM_NOT_TRANSFERABLE": (code: .conflict, key: "errors.sk.notTransferable")' not in mapper:
        k.append("S3 `SK_ITEM_NOT_TRANSFERABLE` yedek eşlemesi düştü")

    # ── S4 envanter ────────────────────────────────────────────────────────
    atanlar: set[str] = set()
    for p in sorted((sunucu / "src").rglob("*.ts")):
        if p == hata_tipi:
            continue
        if re.search(r"\boyuncuHatasi\(", yorumsuz(p.read_text(encoding="utf-8"))):
            atanlar.add(p.relative_to(sunucu / "src").as_posix())
    if not atanlar:
        print(f"🔴 VAKUM: Server'da `oyuncuHatasi(` atan dosya 0 ({sunucu.name}) — ölçülemedi")
        return 2
    ios_kaynak = "\n".join(p.read_text(encoding="utf-8") for p in UYG.rglob("*.swift"))
    for d in sorted(atanlar):
        b = TUKETICI.get(d)
        if b is None:
            k.append(f"S4 Server `{d}` oyuncu cümlesi açıyor; iOS tüketicisi beyan edilmedi (`TUKETICI`)")
            continue
        if b["ios"] is None:
            if b["uc"] in ios_kaynak:
                k.append(f"S4 `{b['uc']}` artık iOS'ta çağrılıyor; `{d}` cümlesinin tüketicisi beyan edilmeli")
        elif not re.search(b["okur"], yorumsuz(b["ios"].read_text(encoding="utf-8"))):
            k.append(f"S4 `{d}` → {b['ios'].relative_to(KOK)} sunucu sözünü okumuyor")
    for d in sorted(set(TUKETICI) - atanlar):
        k.append(f"S4 BAYAT BEYAN: Server `{d}` artık `oyuncuHatasi` atmıyor")

    # ── S5 bayat yorum ─────────────────────────────────────────────────────
    if re.search(r"`details`i cevaba\s*(//\s*)?yazmıyor", PAKET.read_text(encoding="utf-8")):
        k.append("S5 `SKPaketServisi` yorumu hâlâ \"ara katman `details`i yazmıyor\" diyor (Blok 125'ten beri yanlış)")

    if k:
        for x in k:
            print(f"🔴 {x}")
        print(f"🔴 SUNUCU SÖZÜ (KARAR 85): {len(k)} ihlal")
        return 1
    print(f"✅ SUNUCU SÖZÜ (KARAR 85): `details.<dil>` katalogdan önce · forge `blocker == kod` · "
          f"AppError sunucu sözü önce · Server oyuncu cümlesi {len(atanlar)} dosya = beyan · Server {sunucu.name}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
