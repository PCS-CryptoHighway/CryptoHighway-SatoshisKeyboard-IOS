#!/usr/bin/env python3
"""LFK DEMİRCİ NÖBETİ — `+` / reforge / forge-log istemcisi (iOS Blok 469 · LFK I-5 · K21-1)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Server S5-a′'den beri `+` ve reforge M2'nin doğrulanabilir zarıyla AÇIK
 (`/me.forge.open = true`), `GET /items/:id/forge-log` adalet kaydını verir.
 iOS'ta üç uç da 0'dı; sheet «kapalı» satırı yazıyordu. Ölçülen iki kusur:
   (1) `SKLfkHatasi.sinifla` `(402, _) → .bakiyeYok` idi: demircinin 402
       `NO_GOLD`'u gelseydi ekran odak seansının cümlesini («A session needs a
       … stake») yazardı — yanlış rol.
   (2) `ECONOMY_CLAIM_LOST` (409) eşlenmiyordu: «ulaşılamadı»ya düşer, deneme
       kimliği kalır ve aynı kimlikle sonsuz yeniden denenirdi.
 Kararlar: plan turu S1–S7 (orkestra local_a8e036a3, `IOS-LFK-I5-MIMARI-NOTU.md`).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  U1 UÇ — Server `lfk.route.ts` `router.post('/items/:id/plus'` · `…/reforge'` ·
     `router.get('/items/:id/forge-log'` ↔ `SKLfkService` `gonder("/sk/lfk/items/\\(…)/plus"`
     · `…/reforge"` · `al("/sk/lfk/items/\\(…)/forge-log"` (yöntem dahil).
  D1 DTO — Server `DemirciSonucu` alanları ⊆ `SKLfkDemirciSonucuDTO`; `seed {hash,
     rotated}` ⊆ iç yapı; `atisDTO` dönüş alanları ⊆ `SKOrsAtisDTO` ve `rolls:
     [SKOrsAtisDTO]`; `LfkEsya.serial/season/reforges` ⊆ `SKLfkEsyaDTO`;
     `/me.forge.seed` + `clientSeed` ⊆ `SKLfkForgeDTO`.
  H1 HATA — `esyaDemirci` + `esyaDemirciDefteri` (+ çağırdıkları `esyaYok` ·
     `hesapVarMi` · `tekrarDenemesi`) gövdesindeki HER (durum, kod) çifti İKİ
     fırlatıcıdan okunur (`istemciHatasi(` VE `new HttpError(`); her biri
     `sinifla`da `(<durum>, "<KOD>")` adıyla eşlenir ve hiçbiri `.ulasilamadi`ye
     dönmez (kusur 2: `ECONOMY_CLAIM_LOST` · `ATTEMPT_ID_REUSED` dahil).
     Vakum: okuyucu ≥ 7 kod görür.
  H2 402 — `(402, "NO_GOLD")` satırı `(402, _)` satırından ÖNCE; NO_GOLD'un
     case'i `.bakiyeYok` değildir ve metin anahtarı `lfk.` ile başlar (kusur 1).
  A1 DENEME KİMLİĞİ — `SKLfkViewModel.demirci(` kimliği bekleyen denemeden
     yeniden kullanır (`bekleyenDeneme?.anahtar == anahtar ? … : UUID()`), servise
     bu kimliği yollar; `bekleyenDeneme = nil` tam iki yerde: başarıda ve
     `if h != .ulasilamadi, h != .sinirli { … }` içinde (ağ düşünce ya da 429'da —
     istek işlenmedi, 4xx-satiri-2 — kimlik KALIR, başka her hatada sıfırlanır →
     sonsuz yeniden deneme yok).
  K1 «TAZELENDİ» DOĞRU (onay 118 K-1) — `metinAnahtari`nda `lfk.error.attempt`a
     («… · eşya tazelendi») bağlı HER case `esyaTazelenir`de `true` döner; ve
     `demirci(` catch'inde `if h.esyaTazelenir { await yenile() }` satırı
     `forgeUyari = h`den ÖNCE gelir (cümle ekrana tazeleme bittikten sonra düşer;
     `yenile()` uyarıyı bugün silmese de «tazelendi» iddiası tazelemeden önce
     basılmaz).
  A2 ÇİFT DOKUNUŞ — `demirci(` gövdesinin ilk satırı `guard !forgeIsleniyor`;
     `SKLfkDemirciBlogu`ndaki her `vm.demirci(` tuşunun `acik:` ifadesi
     `forgeIsleniyor` taşır.
  Z1 ZAR SUNUCUNUN — VM + blok + sheet'te `SKZar.` · `atisBps(` yok; çekirdeğin
     `artiSansiBps(` / `artiBedeliGold(` / `yenidenDovmeBedeliGold(` çağrıları
     yalnız ön izleme fonksiyonlarında (`onizleme…`, sheet `artiSatiri`); sonuç
     kartı `forgeSonucu`nun `success` ve `rolls` alanından çizilir.
  Z2 VERIFY TELEFONDA — blok `SKAdaletDogrulama.denetle(` çağırır; LFK DTO
     dosyasında sunucu kararı Bool'u (`verified` · `valid` · `fair` …) yok.
  G1 YÜZEY (S1–S3, S7) — taahhüt satırı (`sk.ors.adalet.taahhut`) ilk tuştan
     ÖNCE; tuşlar yalnız `vm.forgeAcik` dalında, kapalıyken `lfk.forge.closed`
     kalır; forge-log `.prefix(5)`; sheet `lfk.sheet.reforges` satırını basar.
  T1 METİN — `YENI` anahtarları EN + TR `SKLfk.strings` ve `SKLfkMetin.enYedek`te;
     enYedek ≡ EN bayt.
  T2 ONAYLI DEFTER (onay 118, `DENETIM-TR-ONAY-118-IOS-469-LFK-2026-10-24.md`) —
     `tools/i18n/lfk-i5_onayli.txt` (tablo · anahtar · «onay 118» · sha12) her
     `YENI` TR satırını `SHA_TR` çivisiyle taşır. TERS KURAL: canlı TR baytı
     çividen saparsa, satır onaylıdan düşerse ya da «onay 118» atfı bozulursa,
     onaylıda çapasız satır varsa ya da bir satır onaysız deftere
     (`lfk-i5_onaysiz_tr.txt`, artık 0 satır) dönerse 🔴.
  V1 VAKUM — dosyalar ve Server fonksiyonları bulunur.

Kullanım: `python3 tools/numbers/lfk_forge_i5_guard.py [--ios-kok P] [--sunucu-kok P]`
(mutasyon gölgesi argümanla verir). Server kökü yoksa `tools/ortak/sunucu_kok`;
çözülemezse ÖLÇÜLEMEDİ (2).
"""
from __future__ import annotations

import hashlib
import re
import sys
from pathlib import Path

ARGS = sys.argv[1:]


def _arg(ad: str) -> Path | None:
    if ad in ARGS:
        i = ARGS.index(ad)
        return Path(ARGS[i + 1]).resolve() if i + 1 < len(ARGS) else None
    return None


KOK = _arg("--ios-kok") or Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
LFK = UYG / "SK" / "Lfk"
SERVIS = LFK / "SKLfkService.swift"
MODEL = LFK / "SKLfkModeller.swift"
VM = LFK / "SKLfkViewModel.swift"
SHEET = LFK / "SKLfkEsyaSheet.swift"
BLOK = LFK / "SKLfkDemirciBlogu.swift"
METIN = UYG / "SK" / "Bilesen" / "SKM4Metin.swift"
EN = UYG / "Localization" / "en.lproj" / "SKLfk.strings"
TR = UYG / "Localization" / "tr.lproj" / "SKLfk.strings"
DEFTER = KOK / "tools" / "i18n" / "lfk-i5_onaysiz_tr.txt"
ONAYLI = KOK / "tools" / "i18n" / "lfk-i5_onayli.txt"
ONAY = "onay 118"
TR_AD = "CryptoHighway/Localization/tr.lproj/SKLfk.strings"

# Blok 469'un yeni SKLfk anahtarları → TR baytının sha256[:12] çivisi (onay 118 ile onaylı; 30 ONAY / 0 DÜZELT).
SHA_TR: dict[str, str] = {
    "lfk.forge.reforge.value": "a3f1a57b7a8e",
    "lfk.forge.dice": "946fd43c2847",  # harf: onay 254 (X68, KARAR 121 c); onay 118 baytı 4756941a877e
    "lfk.forge.result.plusOk": "d57b66742c53",
    "lfk.forge.result.plusFailBody": "1fa8274a62c5",
    "lfk.forge.result.reforged": "7183c8e5eb45",
    "lfk.forge.result.reforgedBody": "a6960bebbde0",
    "lfk.error.noGold.plus": "e7f2cf3d498b",
    "lfk.error.noGold.reforge": "eb1981e32073",
    "lfk.error.attempt": "401292fbdaf9",
    "lfk.log.title": "a6dacfd2f018",
    "lfk.log.plusOk": "1eac91ac41f3",
    "lfk.log.plusFail": "ac177abce80c",
    "lfk.log.reforge": "9ed0f7d5aefd",
    "lfk.log.empty": "291f07a47e61",  # harf: onay 254 (X68, KARAR 121 c); onay 118 baytı 6d315fb892f7
    "lfk.sheet.reforges": "a861b11ee687",
}
YENI = tuple(SHA_TR)

SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)
YEDEK = re.compile(r'^\s*"((?:[^"\\]|\\.)*)":\s*"((?:[^"\\]|\\.)*)",?\s*$', re.M)
YASAK_BOOL = re.compile(r"\b(?:let|var)\s+(verified|valid|isValid|fair|isFair|matches|dogru)\s*:\s*Bool\b")
FIRLAT = re.compile(r"(?:istemciHatasi|new HttpError)\(\s*(\d{3})\s*,[^;]*?'([A-Z][A-Z_]+)'\s*\)", re.S)


def oku(p: Path) -> str:
    return p.read_text(encoding="utf-8") if p.is_file() else ""


def tablo(metin: str, desen: re.Pattern[str] = SATIR) -> dict[str, str]:
    return {m.group(1): m.group(2) for m in desen.finditer(metin)}


def blok(kaynak: str, imza: str) -> str:
    """`imza`dan sonraki ilk `{` ile açılan gövde (süslü parantez dengesiyle)."""
    i = kaynak.find(imza)
    if i < 0:
        return ""
    j = kaynak.find("{", i)
    if j < 0:
        return ""
    d = 0
    for k in range(j, len(kaynak)):
        if kaynak[k] == "{":
            d += 1
        elif kaynak[k] == "}":
            d -= 1
            if d == 0:
                return kaynak[i:k + 1]
    return ""


def kodsuz(swift: str) -> str:
    """Yorum satırlarını atar (yalnız `//` ile başlayan satırlar ve satır sonu yorumları)."""
    return "\n".join(re.sub(r"\s//.*$", "", s) for s in swift.splitlines() if not s.strip().startswith("//"))


def ts_govde(kaynak: str, imza: str) -> str:
    """TS fonksiyon gövdesi: imzanın parantezi kapandıktan sonra satır sonundaki ilk `{`."""
    i = kaynak.find(imza)
    if i < 0:
        return ""
    d, k = 0, i + len(imza) - 1
    for k in range(i + len(imza) - 1, len(kaynak)):
        d += {"(": 1, ")": -1}.get(kaynak[k], 0)
        if d == 0:
            break
    m = re.compile(r"\{[ \t]*\n").search(kaynak, k)
    if not m:
        return ""
    return kaynak[i:m.start()] + blok(kaynak[m.start():], "{")


def swift_alanlar(sw: str, ad: str) -> list[str] | None:
    g = blok(sw, f"struct {ad}")
    if not g:
        return None
    return re.findall(r"^\s*let (\w+)\s*:", g, re.M)


def ts_alanlar(ts: str, ad: str) -> list[str] | None:
    m = re.search(r"export interface " + ad + r"\s*\{(.*?)\n\}", ts, re.S)
    return re.findall(r"^\s*(\w+)\??:", m.group(1), re.M) if m else None


def donus(sinif: str, desen: str) -> re.Match[str] | None:
    """`case …<desen>…:` maddesinin (bir sonraki `case`/`default`a dek) döndürdüğü `.<case>`."""
    m = re.search(r"^\s*case[^\n]*" + desen, sinif, re.M)
    if not m:
        return None
    son = re.compile(r"\n\s*(?:case|default)\b").search(sinif, m.end())
    return re.compile(r"return\s+\.(\w+)").search(sinif, m.start(), son.start() if son else len(sinif))


def sunucu_koku() -> Path:
    p = _arg("--sunucu-kok")
    if p:
        return p
    sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
    from sunucu_kok import ortak_kok  # noqa: E402
    return Path(ortak_kok("ev"))


def main() -> int:
    sunucu = sunucu_koku()
    rota = oku(sunucu / "src/features/sk-lfk/lfk.route.ts")
    hizmet = oku(sunucu / "src/features/sk-lfk/lfk.service.ts")
    zar = oku(sunucu / "src/features/sk-zar/zar.service.ts")
    if not (rota and hizmet and zar):
        print(f"⚪ lfk_forge_i5_guard: ÖLÇÜLEMEDİ — Server dosyaları okunamadı ({sunucu})")
        return 2

    bulgu: list[str] = []
    servis, model, vm, sheet, blk, metin = (oku(p) for p in (SERVIS, MODEL, VM, SHEET, BLOK, METIN))
    for ad, m in (("SKLfkService", servis), ("SKLfkModeller", model), ("SKLfkViewModel", vm),
                  ("SKLfkEsyaSheet", sheet), ("SKLfkDemirciBlogu", blk), ("SKM4Metin", metin)):
        if not m:
            bulgu.append(f"V1 {ad}.swift yok")

    # U1 — uçlar
    for yontem, son, istemci in (("post", "plus", "gonder"), ("post", "reforge", "gonder"), ("get", "forge-log", "al")):
        if f"router.{yontem}('/items/:id/{son}'" not in rota:
            bulgu.append(f"U1 Server rotası router.{yontem}('/items/:id/{son}' yok — sözleşme değişti, ölç")
        if not re.search(r"SKM3Istemci\." + istemci + r"\(\s*\"/sk/lfk/items/\\\(\w+\)/" + re.escape(son) + r"\"",
                         kodsuz(servis)):
            bulgu.append(f"U1 SKLfkService {istemci}(\"/sk/lfk/items/\\(…)/{son}\") yok")

    # D1 — DTO
    s_alan = ts_alanlar(hizmet, "DemirciSonucu")
    i_alan = swift_alanlar(model, "SKLfkDemirciSonucuDTO")
    if s_alan is None:
        bulgu.append("V1 Server DemirciSonucu arayüzü bulunamadı")
    elif i_alan is None:
        bulgu.append("D1 SKLfkDemirciSonucuDTO yok")
    else:
        for a in s_alan:
            if a not in i_alan:
                bulgu.append(f"D1 SKLfkDemirciSonucuDTO.{a} yok (Server DemirciSonucu)")
        if not re.search(r"let rolls\s*:\s*\[SKOrsAtisDTO\]", blok(model, "struct SKLfkDemirciSonucuDTO")):
            bulgu.append("D1 SKLfkDemirciSonucuDTO.rolls [SKOrsAtisDTO] değil")
        tohum = re.search(r"seed:\s*\{\s*hash:\s*string;\s*rotated:\s*boolean\s*\}", hizmet)
        g = blok(model, "struct SKLfkDemirciSonucuDTO")
        if not tohum:
            bulgu.append("V1 Server DemirciSonucu.seed {hash, rotated} biçimi bulunamadı")
        elif not (re.search(r"let hash\s*:\s*String", g) and re.search(r"let rotated\s*:\s*Bool", g)):
            bulgu.append("D1 SKLfkDemirciSonucuDTO.seed {hash, rotated} yok")
    m = re.search(r"export function atisDTO\(.*?\n\)\s*:\s*\{([^}]*)\}", zar, re.S)
    atis = swift_alanlar(oku(UYG / "SK" / "Ors" / "SKOrsServisi.swift"), "SKOrsAtisDTO") or []
    if not m:
        bulgu.append("V1 Server atisDTO dönüş tipi bulunamadı")
    else:
        for a in re.findall(r"(\w+)\s*:", m.group(1)):
            if a not in atis:
                bulgu.append(f"D1 SKOrsAtisDTO.{a} yok (Server atisDTO)")
    esya = swift_alanlar(model, "SKLfkEsyaDTO") or []
    s_esya = ts_alanlar(hizmet, "LfkEsya") or []
    for a in ("serial", "season", "reforges"):
        if a not in s_esya:
            bulgu.append(f"V1 Server LfkEsya.{a} yok — sözleşme değişti, ölç")
        if a not in esya:
            bulgu.append(f"D1 SKLfkEsyaDTO.{a} yok (Server LfkEsya)")
    forge = swift_alanlar(model, "SKLfkForgeDTO") or []
    for a in ("seed", "clientSeed"):
        if a not in forge:
            bulgu.append(f"D1 SKLfkForgeDTO.{a} yok (Server /me.forge)")

    # H1 — kodlar (iki fırlatıcı)
    govde = ""
    for imza in ("export async function esyaDemirci(", "export async function esyaDemirciDefteri("):
        b = ts_govde(hizmet, imza)
        if not b:
            bulgu.append(f"V1 Server {imza} bulunamadı")
        govde += b
    yardimci = {"esyaYok()": re.search(r"const esyaYok = \(\) =>[^;]*;", hizmet),
                "hesapVarMi(": None, "tekrarDenemesi(": None}
    for ad in list(yardimci):
        if ad in govde:
            if ad == "esyaYok()":
                govde += yardimci[ad].group(0) if yardimci[ad] else ""
            else:
                govde += ts_govde(hizmet, "function " + ad)
    kodlar = sorted(set(FIRLAT.findall(govde)))
    if len(kodlar) < 7:
        bulgu.append(f"V1 Server demirci kodları {len(kodlar)} < 7 — okuyucu kör (istemciHatasi + HttpError)")
    sinif = kodsuz(blok(servis, "static func sinifla("))
    if not sinif:
        bulgu.append("V1 SKLfkHatasi.sinifla bulunamadı")
    for durum, kod in kodlar:
        mm = donus(sinif, r"\(\s*" + durum + r"\s*,\s*\"" + kod + r"\"\s*\)")
        if not mm:
            bulgu.append(f"H1 sinifla ({durum}, \"{kod}\") adıyla eşlenmiyor")
        elif mm.group(1) == "ulasilamadi":
            bulgu.append(f"H1 ({durum}, \"{kod}\") .ulasilamadi'ye dönüyor — kimlik kalır, sonsuz yeniden deneme")

    # H2 — 402 sırası ve rol cümlesi
    i_ng = sinif.find('(402, "NO_GOLD")')
    i_gn = sinif.find("(402, _)")
    if i_ng < 0:
        bulgu.append('H2 (402, "NO_GOLD") yok')
    else:
        if i_gn >= 0 and i_gn < i_ng:
            bulgu.append('H2 (402, _) satırı (402, "NO_GOLD")dan önce — demirci 402\'si odak seansının cümlesine düşer')
        mm = donus(sinif, r'\(402, "NO_GOLD"\)')
        case = mm.group(1) if mm else ""
        if case == "bakiyeYok":
            bulgu.append("H2 NO_GOLD .bakiyeYok'a dönüyor (LSA «stake» cümlesi)")
        anahtar = re.search(r"case \." + re.escape(case) + r"\b[^\n]*return\s+\"([^\"]+)\"",
                            kodsuz(blok(servis, "var metinAnahtari"))) if case else None
        if not anahtar:
            bulgu.append(f"H2 .{case or '?'} metin anahtarı bulunamadı")
        elif not anahtar.group(1).startswith("lfk."):
            bulgu.append(f"H2 NO_GOLD metni {anahtar.group(1)} — lfk. rolünde değil")

    # A1 / A2 — deneme kimliği ve çift dokunuş
    d = kodsuz(blok(vm, "func demirci("))
    if not d:
        bulgu.append("A1 SKLfkViewModel.demirci( yok")
    else:
        ilk = next((s.strip() for s in d.splitlines()[1:] if s.strip()), "")
        if not ilk.startswith("guard !forgeIsleniyor"):
            bulgu.append(f"A2 demirci( ilk satırı guard !forgeIsleniyor değil: {ilk[:60]}")
        if not re.search(r"bekleyenDeneme\?\.anahtar == anahtar \? bekleyenDeneme!\.attemptId : UUID\(\)", d):
            bulgu.append("A1 deneme kimliği bekleyen denemeden yeniden kullanılmıyor")
        if not re.search(r"deneme:\s*deneme\b", d):
            bulgu.append("A1 servise yeniden kullanılan kimlik (deneme: deneme) yollanmıyor")
        sifir = len(re.findall(r"bekleyenDeneme = nil", d))
        kosullu = re.search(r"if (\w+) != \.ulasilamadi, \1 != \.sinirli \{ bekleyenDeneme = nil \}", d)
        i_catch = d.find("} catch")
        i_basari = d.find("bekleyenDeneme = nil")
        if sifir != 2 or not kosullu:
            bulgu.append(f"A1 bekleyenDeneme = nil {sifir} yerde (2: başarı + `if h != .ulasilamadi, h != .sinirli`)")
        elif not (0 <= i_basari < i_catch < kosullu.start()):
            bulgu.append("A1 başarıdaki sıfırlama catch'ten önce değil")
    # K1 — «tazelendi» diyen her yol gerçekten tazeler, cümle tazelemeden sonra
    mk = kodsuz(blok(servis, "var metinAnahtari"))
    taze = kodsuz(blok(servis, "var esyaTazelenir"))
    tazeler = set()
    for m in re.finditer(r"case\s+([^:\n]+):\s*return\s+true", taze):
        tazeler |= set(re.findall(r"\.(\w+)", m.group(1)))
    bagli = set()
    for m in re.finditer(r"case\s+([^:\n]+):\s*return\s+\"lfk\.error\.attempt\"", mk):
        bagli |= set(re.findall(r"\.(\w+)", m.group(1)))
    if not bagli or not tazeler:
        bulgu.append(f"K1 vakum: lfk.error.attempt case {len(bagli)} · esyaTazelenir true {len(tazeler)}")
    for c in sorted(bagli - tazeler):
        bulgu.append(f"K1 .{c} «eşya tazelendi» cümlesine bağlı ama esyaTazelenir'de yok (yalan cümle)")
    if d:
        i_uyari = d.find("forgeUyari = h")
        i_yenile = d.find("if h.esyaTazelenir { await yenile() }")
        if i_uyari < 0 or i_yenile < 0:
            bulgu.append("K1 demirci catch'inde forgeUyari = h / if h.esyaTazelenir { await yenile() } yok")
        elif i_yenile > i_uyari:
            bulgu.append("K1 forgeUyari = h, yenile()'den ÖNCE atanıyor — «tazelendi» tazelemeden önce basılır")
    tuslar = re.findall(r"SKAksiyonTusu\((.*?)\)\s*\{\s*vm\.demirci\(", kodsuz(blk), re.S)
    if len(tuslar) < 2:
        bulgu.append(f"A2 vm.demirci( tuşu {len(tuslar)} < 2")
    for t in tuslar:
        if "forgeIsleniyor" not in t:
            bulgu.append("A2 demirci tuşunun acik: ifadesi forgeIsleniyor taşımıyor")

    # Z1 / Z2 — zar sunucunun, Verify telefonda
    for ad, m in (("SKLfkViewModel", vm), ("SKLfkDemirciBlogu", blk), ("SKLfkEsyaSheet", sheet)):
        k = kodsuz(m)
        if "SKZar." in k or "atisBps(" in k:
            bulgu.append(f"Z1 {ad} zarı yerelde hesaplıyor (SKZar./atisBps)")
        on = k
        for f in re.findall(r"func (onizleme\w*|artiSatiri)\(", k):
            on = on.replace(blok(k, f"func {f}("), "")
        for c in ("artiSansiBps(", "artiBedeliGold(", "yenidenDovmeBedeliGold("):
            if c in on:
                bulgu.append(f"Z1 {ad} {c} ön izleme fonksiyonu dışında")
    kb = kodsuz(blk)
    if not re.search(r"forgeSonucu", kb) or not re.search(r"\.success\b", kb) or not re.search(r"\.rolls\b", kb):
        bulgu.append("Z1 sonuç kartı forgeSonucu.success / rolls'tan çizilmiyor")
    if "SKAdaletDogrulama.denetle(" not in kb:
        bulgu.append("Z2 blok Verify'ı SKAdaletDogrulama.denetle( ile hesaplamıyor")
    for mm in YASAK_BOOL.finditer(kodsuz(model)):
        bulgu.append(f"Z2 LFK DTO'sunda sunucu kararı alanı: {mm.group(0)}")

    # G1 — yüzey kararları
    # Taahhüt sözü ya doğrudan ilk tuştan önce ya da onu taşıyan görünüm özelliği ilk tuştan önce çizilir.
    i_d = kb.find("vm.demirci(")
    i_t = kb.find("sk.ors.adalet.taahhut")
    for ozellik in re.findall(r"var (\w+): some View", kb):
        if "sk.ors.adalet.taahhut" in blok(kb, f"var {ozellik}: some View"):
            j = re.compile(r"^\s*" + ozellik + r"\s*$", re.M).search(kb)
            i_t = j.start() if j else -1
    if i_t < 0 or i_d < 0 or i_t > i_d:
        bulgu.append("G1 taahhüt satırı (sk.ors.adalet.taahhut) ilk tuştan önce değil (S1)")
    if not re.search(r"if vm\.forgeAcik \{", kb) or '"lfk.forge.closed"' not in kb:
        bulgu.append("G1 tuşlar vm.forgeAcik dalında değil ya da kapalı satırı yok (S3)")
    if ".prefix(5)" not in kb:
        bulgu.append("G1 forge-log son 5 değil (S2)")
    if '"lfk.sheet.reforges"' not in kodsuz(sheet):
        bulgu.append("G1 sheet «Reforge sayısı» satırı yok (S7)")
    if "SKLfkDemirciBlogu(" not in kodsuz(sheet):
        bulgu.append("G1 sheet SKLfkDemirciBlogu'nu çizmiyor")

    # T1 — tablolar
    en, tr, yd = tablo(oku(EN)), tablo(oku(TR)), tablo(blok(metin, "static let enYedek"), YEDEK)
    for a in YENI:
        if not en.get(a):
            bulgu.append(f"T1 EN {a} yok")
        if not tr.get(a):
            bulgu.append(f"T1 TR {a} yok")
        if yd.get(a) != en.get(a):
            bulgu.append(f"T1 enYedek {a} EN tablodan farklı")

    # T2 — onaylı defter (onay 118) + sha çivisi; onaysıza dönüş 🔴
    sha = lambda v: hashlib.sha256(v.encode("utf-8")).hexdigest()[:12]

    def defter_oku(yol: Path, ucuncu: str) -> dict[str, str]:
        d: dict[str, str] = {}
        for s in oku(yol).splitlines():
            if not s.strip() or s.startswith("#"):
                continue
            p = s.split("\t")
            if len(p) != 4 or p[0] != TR_AD or (ucuncu and p[2] != ucuncu):
                bulgu.append(f"T2 {yol.name} satırı biçimsiz: {s[:70]}")
                continue
            d[p[1]] = p[3]
        return d

    if not ONAYLI.is_file():
        bulgu.append(f"T2 ONAYLI DEFTER YOK: {ONAYLI.name}")
    defter = defter_oku(ONAYLI, ONAY)
    onaysiz = defter_oku(DEFTER, "")
    for a in YENI:
        v = tr.get(a)
        if v is not None and sha(v) != SHA_TR[a]:
            bulgu.append(f"T2 {a} TR sha {sha(v)} ≠ {ONAY} çivisi {SHA_TR[a]}")
        if defter.get(a) != SHA_TR[a]:
            bulgu.append(f"T2 ONAYLIDA YOK/BOZUK: {a} {defter.get(a)} ≠ «{ONAY} · {SHA_TR[a]}»")
        if a in onaysiz:
            bulgu.append(f"T2 ONAYSIZA DÖNDÜ: {a} {DEFTER.name}te — onaylı satır onaysız defterde olamaz")
    for a in sorted(set(defter) - set(YENI)):
        bulgu.append(f"T2 onaylı defterde çapasız satır {a}")

    ozet = f"kök {sunucu.name} · Server kod {len(kodlar)} · yeni anahtar {len(YENI)} · defter {len(defter)}"
    if bulgu:
        print(f"🔴 lfk_forge_i5_guard: {len(bulgu)} bulgu [{ozet}]")
        for b in bulgu:
            print("   ·", b)
        return 1
    print(f"✅ lfk_forge_i5_guard: 3 uç ≡ Server · DTO ≡ DemirciSonucu/atisDTO · {len(kodlar)} kod adıyla (hiçbiri "
          f"ulaşılamadı değil) · NO_GOLD 402'den önce, lfk rolünde · kimlik ağda kalır · «tazelendi» yolu tazeler (K1) · çift dokunuş kapalı · zar "
          f"sunucunun · Verify telefonda · S1–S3/S7 · {len(YENI)} anahtar EN/TR/enYedek · onaylı defter {len(defter)} «{ONAY}» sha çivili, onaysız 0 [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
