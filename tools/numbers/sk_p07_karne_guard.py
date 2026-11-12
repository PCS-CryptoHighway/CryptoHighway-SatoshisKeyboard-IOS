#!/usr/bin/env python3
"""P07 KARNE NÖBETİ — iOS I-P07b (P07-PLAN §3 · kare 3 tur defteri + kare 4 cümle/iz + karne; orkestra 938ef051)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 P07 tur defterinin her satırı saf sunum katmanında (`SKP07Karnesi.swift` › `SKP07KarneSunum`, P07-SAF:BAS…SON) ve
 cümle değerleri ortak biçimleyicide (`SKKarne.swift` › `SKCumleBicimi`, CUMLE-BICIM:BAS…SON; S-P07 yeni tür `carpan` +
 `sinir`) kurulur. Bu nöbet ikisini DAVRANIŞLA kanıtlar: bloklar defter sınavının çekirdek kümesiyle
 (`sk_defter_sunum_534_guard`: SKSayi · SKSanalDolar · SKDefterSunum + kesilen SKHamJSON) swiftc'de probe ile derlenir;
 girdi Server S-P07 kalıbının KENDİ çıktısıdır (`sk_p07_karne_fikstur.json`: gerçek Binance vektör defterleri →
 `defterYuru` · `turuPuanla` · `likiditeCumleleri` · `likiditeEki.karne`); beklenen PİLOTUN KENDİ EKRANI
 (`tests/sk/train/vektorler/p07.json` › `beklenen.ekran`, başsız Chrome) — 8 tur × 3 parite × 7 satır.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D  DAVRANIŞ (swiftc) — EN parite satırları pilotun ekranıyla birebir (pilot glifleri `×`/`−` → iOS KARAR 62 c `x` ·
     KARAR 52 d ASCII `-` · çarpan binlik gruplu, Server `carpanMetni`): SPREAD · GUESS → FILL · OFF BY · LEVELS EATEN · SLIP · FEE · TOTAL · GROSS → NET ·
     BREAK-EVEN MOVE · puan · ROUND SCORE · ORDER; TR elle yazılmış tablo; «defter bitti» paritesinde `≥` + BOOK OUT +
     başa baş «—»; parite sırası = turun gösterim sırası (`sembol`, grup sırası değil); cümle EN pilot cümlesiyle (sunucu
     şablonunun nokta/iki nokta farkı yazılı) · TR elle; `SKCumleBicimi` vektörleri (`carpan` «2.3x» · `sinir` «<0.001%»
     «>127x» «≥-0.84%» · bilinmeyen tür / sayı olmayan «—»); karne TOTAL SCORE; defter başlığı `BTC · QUICK · ATOM`.
  K  KABLO — `SKKalipKarnesi` `case "P07"` → `SKP07Karnesi` · `varMi` P07 · `SKKarne` `tur.kalip == .likidite` →
     `SKP07TurDefteri` (ders sabitleriyle) · `SKCumleSatiri.bicim` → `SKCumleBicimi` · Deger `sinir`i çözer · saf bloklar
     Foundation dışı tür taşımaz · defter başlığı `sembolMetni` · `SKP07TurDefteri` sırayı `tur.sembol`dan alır ·
     dosyada `rozetId`/ödül rozeti yok (§4 S6) · kaydırıcı (Dalga 3) yok.
  S  SÖZLÜK — dosyanın her `sk.train.*` / `sk.m3.*` anahtarı EN ve TR'de; yeni `sk.train.p07.karne.*` TR ≠ EN; «Locked» yok (T5).
  R  SUNUCU — `CUMLE_DEGER_TURLERI` `carpan` taşır · `CUMLE_SINIRLARI` = `< > ≥` · `ParitSonucu` / `LikiditeTurSonucu`
     okunan alanları · `likiditeEki.karne` `puanToplam` · `puanTavani` · `cumle` · `ac()` sembolü gösterim sırası ·
     p07.json `KILIT_SN` · `KAYMA_TABAN` · `MERDIVEN` · `TUR`.
  V1 VAKUM — kaynaklar okunur, bloklar bulunur, swiftc koşar, Server kökü çözülür; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_p07_karne_guard.py · Mutasyon: `sk_p07_karne_mutasyon.py`.
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
sys.path.insert(0, str(BURASI.parent / "ortak"))
sys.path.insert(0, str(BURASI))
from sunucu_kok import ortak_kok  # noqa: E402
import sk_defter_sunum_534_guard as DEFTER  # noqa: E402  (aynı `SK_TRAIN_KOK`; çekirdek kümesi + kesim)

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TRAIN = UYG / "SK/Train"
KARNE7 = TRAIN / "SKP07Karnesi.swift"
# W4: iz ekseni kare 2'nin biçimleyicisini (`SKP07Sunum.eksenEtiketi`, I-P07a saf bloğu) çağırır → o blok da derlenir.
PARCA7 = TRAIN / "SKP07Parcalari.swift"
KALIP_KARNE = TRAIN / "SKKalipKarnesi.swift"
KARNE = TRAIN / "SKKarne.swift"
MODEL = TRAIN / "SKTrainModelleri.swift"
PROBE = BURASI / "sk_p07_karne_probe.swift"
FIKSTUR = next(p for p in (KOK / "tools/numbers/sk_p07_karne_fikstur.json", BURASI / "sk_p07_karne_fikstur.json") if p.is_file())
STRINGS = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
STRINGSDICT = {d: UYG / f"Localization/{d}.lproj/Localizable.stringsdict" for d in ("en", "tr")}
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("D", "K", "S", "R", "V1")

# Pilot ekran satırı → saf katmanın satır sırası (kare 3 `ciz3` :438-445).
PILOT_SATIRLARI = ("GUESS → FILL", "OFF BY", "LEVELS EATEN", "SLIP · FEE · TOTAL", "GROSS → NET", "BREAK-EVEN MOVE")

# TR — pilot kuralından ELLE (ilk tur, `iki-kat-icinde-dogru-sira`; A1 defteri).
TR_TUR1 = {
    "ATOMUSDT": ["MAKAS %0,059", "95 PUAN", "-%0,1 → -%0,13", "1,3x fazla", "3", "$12,69 · $9,99 · $22,68",
                 "$9.987,31 → $9.977,32", "+%0,23 · +$0,0038765"],
    "BTCUSDT": ["MAKAS <%0,001", "100 PUAN", "-%0,001 → <%0,001", "1,0x fazla", "1", "$0,00 · $10,00 · $10,00",
                "$10.000,00 → $9.990,00", "+%0,10 · +$84,7718"],
}
TR_OZET1 = [["TUR PUANI", "281/300"], ["SIRA", "doğru"], ["SEFER", "281"]]
TR_CUMLE1 = ["Üçü de emir defterinin 2 katı içinde.", "ATOMUSDT 10.000 için -%0,13 verdi.", "Aynı para, >127x itiş.",
             "BTCUSDT neredeyse kıpırdamadı: %0,001 altı.", "Oradan çıkış yine de $10,00 tuttu.", "Bunun $10,00'ı ücret."]
# Cümle değer türü vektörleri: [tur, deger, ondalik, sinir, dil] → beklenen (Server `sonuc.cumlesi.ts` başlığı · pilot `CK.kx`/`kay`).
BICIM = [
    (["carpan", 2.345, 1, None, "en"], "2.3x"), (["carpan", 2.345, 1, None, "tr"], "2,3x"),
    (["carpan", 126.903, 0, ">", "en"], ">127x"), (["carpan", 12, 0, ">", "tr"], ">12x"),
    (["yuzde", 0.001, 3, "<", "en"], "<0.001%"), (["yuzde", 0.001, 3, "<", "tr"], "<%0,001"),
    (["yuzdeIsaretli", -0.84, 2, "≥", "en"], "≥-0.84%"), (["yuzdeIsaretli", -0.84, 2, "≥", "tr"], "≥-%0,84"),
    (["yuzdeIsaretli", -0.1269, 2, None, "en"], "-0.13%"),
    (["carpan", None, 1, None, "en"], "—"), (["carpan", "x", 1, None, "en"], "—"),
    (["bilinmeyen", 5, 0, None, "en"], "—"), (["bilinmeyen", 5, 0, ">", "en"], "—"),
    (["metin", "ATOMUSDT", 0, None, "en"], "ATOMUSDT"), (["plan", "now", 0, None, "en"], "ALL NOW"), (["plan", "x", 0, None, "en"], "—"),
    (["tutar", 2268, 2, None, "en"], "$22.68"), (["sayi", 3, 0, None, "tr"], "3"),
    # X63 (Server sk-x63 · orkestra 11-08): `etiket` = `train:` i18n anahtarı → ad (gerçek EN/TR katalog); `onEtiket` → «ad + boşluk +
    # [sınır] + değer». Çözülmeyen ad (değer ya da ön ad) ham anahtar basmaz, «—».
    (["etiket", "train:p18.okuma.A", 0, None, "en"], "ABSORPTION"), (["etiket", "train:p18.okuma.A", 0, None, "tr"], "EMİLİM"),
    (["etiket", "train:p16.yolKisa.DOGRUDAN", 0, None, "en"], "STRAIGHT ON"), (["etiket", "train:p16.yolKisa.DOGRUDAN", 0, None, "tr"], "DOĞRUDAN"),
    (["etiket", "train:p18.okuma.YOK", 0, None, "en"], "—"), (["etiket", "A", 0, None, "en"], "—"), (["etiket", 3, 0, None, "en"], "—"),
    (["metin", "1/2/3/0", 0, None, "en", "train:p18.okumaKisa"], "H/A/D/B 1/2/3/0"),
    (["metin", "1/2/3/0", 0, None, "tr", "train:p18.okumaKisa"], "U/E/A/D 1/2/3/0"),
    (["metin", "1/2/3/0", 0, None, "en", "train:p18.yokKisa"], "—"), (["metin", None, 0, None, "en", "train:p18.okumaKisa"], "—"),
    (["sayi", 3, 0, ">", "en", "train:p18.okumaKisa"], "H/A/D/B >3"),
]
DEFTER_BEKLENEN = ["BTC · QUICK · ATOM", "BTC · 1H", "BTC · 1SA"]  # X133-b: öteki ders kısa adla (`SKDefterSunum.etiket`)
# X133-b (564 canlı «BTCUSDT · –»): P18 yer tutucu aralık düşer · P17 aralıksız · TR aralık · boş aralık · boş sembol · tek «USDT» ad olarak kalır.
ETIKET_BEKLENEN = ["BTC", "BTC", "ETH · 15DK", "SOL", "∅", "USDT · 5M"]


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"{p.name} okunamadı: {e}")
        return ""


def yorumsuz(t: str) -> str:
    return "\n".join(re.sub(r"(^|\s)//.*$", "", s) for s in t.splitlines())


def dizesiz(t: str) -> str:
    return re.sub(r'"(?:[^"\\\n]|\\.)*"', '""', t)


def pilot(s: str) -> str:
    """Pilot glifleri → iOS kuralı: `×` → `x` (KARAR 62 c) · `−` → ASCII `-` (KARAR 52 d) · çarpan binlik gruplu
    (pilot `String(Math.round(k))` «10000x»; tek biçimleyici `SKSayi.carpan` = Server `carpanMetni` → `sayiMetni`
    «10,000x», KARAR 52 i)."""
    s = s.replace("×", "x").replace("−", "-")
    return re.sub(r"\d{4,}(?=x)", lambda m: f"{int(m.group(0)):,}", s)


def blok(k: str, ad: str) -> str | None:
    m = re.search(r"// " + ad + r":BAS\n(.*?)// " + ad + r":SON", k, re.S)
    return m.group(1) if m else None


def davranis(yasa: dict[str, list[str]], k7: str, ka: str) -> int:
    saf, bic, tanima = blok(k7, "P07-SAF"), blok(ka, "CUMLE-BICIM"), DEFTER.blok(oku(PARCA7, yasa), "enum SKP07Sunum")
    if tanima and re.search(r"\b(Color|View|SwiftUI|CGFloat|AppLocale)\b", yorumsuz(tanima)):
        yasa["K"].append("SKP07Sunum (kare 2 eksen biçimi) Foundation dışı tür taşıyor")
    if saf is None or bic is None or tanima is None:
        yasa["V1"].append("P07-SAF (SKP07Karnesi) · `enum SKP07Sunum` (SKP07Parcalari) ya da CUMLE-BICIM (SKKarne) yok")
        return 0
    for ad, b in (("P07-SAF", saf), ("CUMLE-BICIM", bic)):
        if re.search(r"\b(Color|View|SwiftUI|CGFloat|AppLocale)\b", yorumsuz(b)):
            yasa["K"].append(f"{ad} bloğu Foundation dışı tür taşıyor (Color/View/CGFloat/AppLocale)")
    kd: dict[str, list[str]] = {"V1": []}
    kesim = DEFTER.kesim_dosyasi(kd)
    if kesim is None:
        yasa["V1"] += kd["V1"]
        return 0
    with tempfile.TemporaryDirectory(prefix="sk-p07b-") as d:
        (Path(d) / "kesim.swift").write_text(kesim, encoding="utf-8")
        (Path(d) / "saf.swift").write_text("import Foundation\n" + saf + "\n" + bic + "\n" + tanima, encoding="utf-8")
        (Path(d) / "bicim.json").write_text(json.dumps([v for v, _ in BICIM]), encoding="utf-8")
        cikti = Path(d) / "p"
        kaynaklar = [Path(d) / "kesim.swift", DEFTER.SUNUM, *DEFTER.CEKIRDEK, Path(d) / "saf.swift", PROBE]
        try:
            r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", *map(str, kaynaklar), "-o", str(cikti)],
                               capture_output=True, text=True, env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR}, timeout=600)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşmadı: {e}")
            return 0
        if r.returncode != 0:
            hata = [l for l in r.stderr.splitlines() if "error:" in l] or [r.stderr[-400:]]
            yasa["D"].append("probe derlenmedi: " + " | ".join(h[-220:] for h in hata[:3]))
            return 0
        k = subprocess.run([str(cikti), str(FIKSTUR), str(Path(d) / "bicim.json"), str(STRINGS["en"]), str(STRINGS["tr"]), str(STRINGSDICT["en"]), str(STRINGSDICT["tr"])],
                           capture_output=True, text=True, timeout=60)
        if k.returncode != 0:
            yasa["D"].append("probe çöktü: " + k.stderr[-600:])
            return 0
        g = json.loads(k.stdout)
    if os.environ.get("SK_P07_KARNE_DOK"):
        print(json.dumps(g, ensure_ascii=False, indent=1)[:int(os.environ["SK_P07_KARNE_DOK"])])
    f = json.loads(FIKSTUR.read_text(encoding="utf-8"))
    vaka = 0

    def esit(ad: str, bek, ger) -> None:
        nonlocal vaka
        vaka += 1
        if bek != ger:
            yasa["D"].append(f"{ad}: beklenen {bek!r} · gerçek {ger!r}"[:500])

    for dil in ("en", "tr"):
        if len(g["turlar"][dil]) != len(f["turlar"]):
            yasa["D"].append(f"{dil}: {len(f['turlar'])} tur beklendi, {len(g['turlar'][dil])}")
            return vaka
    for i, (ft, en) in enumerate(zip(f["turlar"], g["turlar"]["en"])):
        if en is None:
            yasa["D"].append(f"tur {ft['ad']}: sunum nil")
            continue
        esit(f"{ft['ad']} parite sırası (gösterim = turun sembolü)", ft["sembol"].split(","), [p["sembol"] for p in en["pariteler"]])
        b = ft.get("beklenen")
        if not b:
            continue
        for p in en["pariteler"]:
            ekr = b["ekran"][p["sembol"]]
            esit(f"{ft['ad']} {p['sembol']} SPREAD", pilot(ekr["makas"]), p["makas"])
            # Pilot tekil ayırmaz («1 PTS», `puan-sifira-kirpilir` QUICK); iOS EN tekil/çoğul (`en_cogul` E8) → «1 PT».
            n_p = b["puanlar"][p["sembol"]]
            esit(f"{ft['ad']} {p['sembol']} PTS", f"{n_p} PT" if n_p == 1 else f"{n_p} PTS", p["puan"][0])
            # Pilot rozet sınıfı (:436): ≥ 85 `up` (veri) · ≥ 50 `vurgu` · altı `dn` (zarar).
            pp = b["puanlar"][p["sembol"]]
            esit(f"{ft['ad']} {p['sembol']} PTS rolü", "veri" if pp >= 85 else "vurgu" if pp >= 50 else "zarar", p["puan"][1])
            for etiket, s in zip(PILOT_SATIRLARI, p["satirlar"]):
                esit(f"{ft['ad']} {p['sembol']} {etiket} etiket", etiket, s["etiket"])
                esit(f"{ft['ad']} {p['sembol']} {etiket}", pilot(ekr[etiket]), s["metin"])
        esit(f"{ft['ad']} ROUND SCORE", b["puanMetni"], en["ozet"][0]["metin"])
        esit(f"{ft['ad']} ORDER", "right" if b["sira"] else "wrong", en["ozet"][1]["metin"])
        # Sunucu şablonu (p07.json, TR onaylı) pilot cümlesini satırlara böler: «: » → «. » · «, fee included.» → «. Fee included.»
        pc = pilot(b["cumle"]).replace(", fee included.", ". Fee included.").replace(" more: ", " more. ").replace(": $", ". $")
        esit(f"{ft['ad']} cümle EN", pc, " ".join(x or "∅" for x in en["cumle"]))
    tr1 = g["turlar"]["tr"][0]
    for p in tr1["pariteler"]:
        if p["sembol"] in TR_TUR1:
            esit(f"TR tur1 {p['sembol']}", TR_TUR1[p["sembol"]], [p["makas"], p["puan"][0]] + [s["metin"] for s in p["satirlar"]])
    esit("TR tur1 özet", TR_OZET1, [[s["etiket"], s["metin"]] for s in tr1["ozet"]])
    esit("TR tur1 cümle", TR_CUMLE1, tr1["cumle"])
    esit("TR tur1 başlık/dolum/kilit/tamam", ["Tur 1 · dolum", "DOLUM 23:01:09", "Tahmin 23:01:04 · dolum 3 sn sonraki emir defterinden", "TUR 1/3 TAMAM"],
         [tr1["baslik"], tr1["dolum"], tr1["kilit"], tr1["tamam"]])
    en1 = g["turlar"]["en"][0]
    esit("EN tur1 başlık/dolum/kilit/tamam", ["Round 1 · fill", "FILLED 23:01:09", "Guesses 23:01:04 · fill from the book 3 s later", "ROUND 1/3 DONE"],
         [en1["baslik"], en1["dolum"], en1["kilit"], en1["tamam"]])
    # W4: kare 2 merdiven ekseniyle tek biçim (pilot `mini()` :333) — EN `.01 · .1 · 1%`, TR `%0,01 · %0,1 · %1`.
    esit("EN iz ölçeği (kare 2 ekseni · log 0.001–10)", [[".01", 0.25], [".1", 0.5], ["1%", 0.75]],
         [[o[0], round(o[1], 6)] for o in en1["olcek"]])
    esit("TR iz ölçeği (kare 2 ekseni)", ["%0,01", "%0,1", "%1"], [o[0] for o in tr1["olcek"]])
    btc = next(p for p in en1["pariteler"] if p["sembol"] == "BTCUSDT")
    esit("EN tur1 BTC izi (tahmin 0.001 → 0 · gerçek taban altı → 0)", [0.0, 0.0], [round(x, 6) for x in btc["iz"]])
    esit("EN tur1 parite rolleri (tahmin vurgu · gerçek zarar · net veri)",
         [["vurgu", "metin", "zarar"], ["metin", "veri"]], [btc["satirlar"][0]["roller"], btc["satirlar"][4]["roller"]])
    # «Defter bitti»: son vaka (gerçek A1 defteri, yalnız TUTAR büyük) — ATOM ve QUICK defteri tükendi.
    son = f["turlar"][-1]
    out = {x["sym"] for x in son["sonuc"]["semboller"] if x["out"]}
    esit("defter-bitti vakası iki paritede `out`", {"ATOMUSDT", "QUICKUSDT"}, out)
    for dil in ("en", "tr"):
        for p in g["turlar"][dil][-1]["pariteler"]:
            if p["sembol"] in out:
                gf, lv, be = p["satirlar"][0]["metin"], p["satirlar"][2]["metin"], p["satirlar"][5]["metin"]
                esit(f"{dil} defter bitti {p['sembol']} gerçek «≥-…»", True, bool(re.search(r"→ ≥-", gf)))
                esit(f"{dil} defter bitti {p['sembol']} BOOK OUT", True, lv.endswith(" · BOOK OUT" if dil == "en" else " · EMİR DEFTERİ BİTTİ"))
                esit(f"{dil} defter bitti {p['sembol']} başa baş «—»", "—", be)
                esit(f"{dil} defter bitti {p['sembol']} LEVELS rolü zarar", ["zarar"], p["satirlar"][2]["roller"])
    # Pilot `u3` (:302): $100 ve üstü kuruşsuz (pilot vektörlerinde ≥ $100 yok; defter-bitti vakasının ATOM'u).
    atom = next(p for p in g["turlar"]["en"][-1]["pariteler"] if p["sembol"] == "ATOMUSDT")
    esit("EN defter bitti ATOM SLIP · FEE · TOTAL (≥ $100 kuruşsuz)", "$109,634 · $427 · $110,061", atom["satirlar"][3]["metin"])
    for (v, bek), ger in zip(BICIM, g["bicim"]):
        esit(f"SKCumleBicimi {v}", bek, ger)
    esit("karne EN TOTAL SCORE", [["TOTAL SCORE", "506/900"]], [[s["etiket"], s["metin"]] for s in g["karne_en"]])
    esit("karne TR TOPLAM PUAN", [["TOPLAM PUAN", "506/900"]], [[s["etiket"], s["metin"]] for s in g["karne_tr"]])
    esit("karne cümlesi = son kapanan tur (3.) cümlesi", g["turlar"]["en"][2]["cumle"], g["karneCumle_en"])
    esit("defter başlığı (likidite kısa adlar · öteki ders kısa ad + aralık)", DEFTER_BEKLENEN, g["defter"])
    esit("X133-b tur etiketi (kısa ad · yer tutucu aralık düşer · P17 aralıksız)", ETIKET_BEKLENEN, g.get("etiket"))
    return vaka


def cagri(k: str, bas: str) -> str:
    i = k.find(bas)
    if i < 0:
        return ""
    j, d = i + len(bas), 1
    while j < len(k) and d:
        d += {"(": 1, ")": -1}.get(k[j], 0)
        j += 1
    return k[i:j]


def kablo(yasa: dict[str, list[str]], k7: str, kk: str, ka: str, md: str, ds: str) -> None:
    kkk, kak = yorumsuz(kk), yorumsuz(ka)
    if not re.search(r'case "P07":\s*SKP07Karnesi\(karne: karne\)', kkk):
        yasa["K"].append('SKKalipKarnesi `case "P07"` → SKP07Karnesi(karne:) yok')
    if not re.search(r'static func varMi\(_ dersId: String\) -> Bool \{ \[[^\]]*"P07"[^\]]*\]\.contains\(dersId\) \}', kkk):
        yasa["K"].append("SKKalipKarnesi.varMi P07 taşımıyor (karne bölümü çizilmez)")
    if not re.search(r"if tur\.kalip == \.likidite \{\s*SKP07TurDefteri\(tur: tur, sefer: sefer, sabitler: ders\?\.sabitler \?\? \[:\]\)", kak):
        yasa["K"].append("SKKarne tur bölümünde `tur.kalip == .likidite` → SKP07TurDefteri yok")
    bicim = re.search(r"static func bicim\(_ d: Deger, dil: SKParaDili\) -> String \{(.*?)\n    \}", kak, re.S)
    if not bicim or "SKCumleBicimi.metin(tur: d.tur, deger: d.deger, ondalik: d.ondalik, sinir: d.sinir, onEtiket: d.onEtiket, dil: dil" not in bicim.group(1):
        yasa["K"].append("SKCumleSatiri.bicim SKCumleBicimi'ye (sinir · onEtiket dahil) gitmiyor")
    # X63: uygulama `etiket`/`onEtiket` adını gerçek katalogdan çözer (`train:` → `sk.train.*`); çözülmeyen ad «—», ham anahtar basılmaz.
    ea = re.search(r"static func etiketAdi\(_ anahtar: String\) -> String\? \{(.*?)\n    \}", kak, re.S)
    if not bicim or "etiketAdi: etiketAdi)" not in bicim.group(1) or not ea \
            or 'guard anahtar.hasPrefix(katalogOneki) else { return nil }' not in ea.group(1) \
            or 'let k = "sk.train." + anahtar.dropFirst(katalogOneki.count)' not in ea.group(1) \
            or "return m == k || m.isEmpty ? nil : m" not in ea.group(1):
        yasa["K"].append("X63: `etiket`/`onEtiket` adı uygulama kataloğundan (`train:` → `sk.train.*`, yoksa nil → «—») çözülmüyor")
    sm = oku(MODEL, yasa)
    if 'if case .metin(let e)? = n["onEtiket"] { onEtiket = e }' not in sm:
        yasa["K"].append("X63: `SKCumleSatiri` Server `onEtiket`ini okumuyor (dağılım harf dizisi düşer)")
    if "m.replacingOccurrences(of: \"{{\" + ad + \"}}\", with: Self.bicim(d, dil: dil))" not in kak:
        yasa["K"].append("SKCumleSatiri.metin şablonu Self.bicim ile doldurmuyor (probe döngüsüyle aynı yol değil)")
    bb = yorumsuz(blok(ka, "CUMLE-BICIM") or "")
    if 'case "carpan": return SKSayi.carpan(n, dil: dil, hane: h...h)' not in bb:
        yasa["K"].append("SKCumleBicimi `carpan` → SKSayi.carpan (KARAR 62 c) yok")
    if "return (sinir ?? \"\") + govde" not in bb or "default:      return nil" not in bb:
        yasa["K"].append("SKCumleBicimi: sinir öneki ya da bilinmeyen tür → «—» yok")
    mdk = yorumsuz(md)
    if 'var sinir: String? = nil' not in mdk or 'if case .metin(let s)? = n["sinir"] { sinir = s }' not in mdk:
        yasa["K"].append("SKCumleSatiri.Deger `sinir`i çözmüyor")
    k7k = yorumsuz(k7)
    gor = k7k[k7k.find("struct SKP07TurDefteri"):]
    if "sembol: tur.sembol" not in cagri(gor, "SKP07KarneSunum.tur("):
        yasa["K"].append("SKP07TurDefteri parite sırasını turun `sembol`ünden (gösterim sırası) vermiyor")
    for alan in ('sabitler["KAYMA_TABAN"]', 'sabitler["KILIT_SN"]', 'sabitler["MERDIVEN"]', "sefer.hedefTur"):
        if alan not in gor:
            yasa["K"].append(f"SKP07TurDefteri `{alan}` okumuyor (ders sabiti yerine sabit literal)")
    if "SKP07Sunum.eksenEtiketi(d, son: d == izBasamaklari.last, dil: dil)" not in k7k:
        yasa["K"].append("kare 4 iz ekseni kare 2'nin biçimleyicisinden (SKP07Sunum.eksenEtiketi) değil (W4)")
    if re.search(r"rozetId|MOVE THE EXIT|kaydirici", dizesiz(k7k)) or "rozetId" in k7k:
        yasa["K"].append("SKP07Karnesi ödül rozeti / kaydırıcı taşıyor (§4 S4/S6)")
    if "static func sembolMetni(_ g: SKDefterTurGirdisi, dil: SKParaDili) -> String" not in ds \
            or "SKDefterParca(metin: sembolMetni(g, dil: soz.dil), rol: .etiket)" not in ds:
        yasa["K"].append("SKDefterSunum başlığı sembolMetni'ye gitmiyor (P07 birleşik sembol)")
    # X133-b: şerit sayacının etiketi defter başlığıyla TEK kaynak; P18 turu coin sözü (onaylı `sk.train.p16.ucCoin`), ham sembol yok.
    td = oku(UYG / "SK/Train/SKTurDurumu.swift", yasa)
    if "etiket(kalip: g.kalip, sembol: g.sembol, aralik: g.aralik, dil: dil) ?? \"\"" not in ds:
        yasa["K"].append("X133-b: defter başlığı `SKDefterSunum.etiket`ten değil")
    if "return SKDefterSunum.etiket(kalip: kalip, sembol: tur.sembol, aralik: grafikAraligi ?? tur.aralik, dil: AppLocale.paraDili)" not in td \
            or 'return coinSayisi == 3 ? AppLocale.t("sk.train.p16.ucCoin", value: "3 COINS") : nil' not in td \
            or "tur.sembol + \" · \"" in td:
        yasa["K"].append("X133-b: şerit sayacı etiketi ham sembol yazıyor ya da P18 coin sözü yok (`SKTurDurumu.turEtiketi`)")


def strings(p: Path) -> dict[str, str]:
    return dict(re.findall(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', p.read_text(encoding="utf-8"), re.M))


def sozluk(yasa: dict[str, list[str]], k7: str) -> int:
    en, tr = strings(STRINGS["en"]), strings(STRINGS["tr"])
    anahtarlar = set(re.findall(r'"((?:sk\.train|sk\.m3)\.[A-Za-z0-9.]+)"', k7))
    import plistlib
    sd = {d: plistlib.loads(STRINGSDICT[d].read_bytes()) for d in ("en", "tr")}
    for a in sorted(anahtarlar):
        if a in sd["en"] and a in sd["tr"] and a not in en and a not in tr:
            n_en, n_tr = sd["en"][a].get("n", {}), sd["tr"][a].get("n", {})
            if a.startswith("sk.train.p07.karne.") and (n_en.get("one") == n_en.get("other") or n_tr.get("one") != n_tr.get("other")):
                yasa["S"].append(f"{a} stringsdict: EN one = other ya da TR one ≠ other (en_cogul E2)")
            continue
        if a not in en or a not in tr:
            yasa["S"].append(f"{a} EN/TR'de yok")
        elif a.startswith("sk.train.p07.karne.") and en[a] == tr[a]:
            yasa["S"].append(f"{a} TR = EN («{en[a]}»)")
    for a, v in en.items():
        if a.startswith("sk.train.p07.karne.") and re.search(r"\bLocked\b|\bLOCKED\b", v):
            yasa["S"].append(f"{a} «Locked» (T5 · KARAR 61)")
    return len(anahtarlar)


def sunucu(yasa: dict[str, list[str]]) -> None:
    kok = ortak_kok()
    if kok is None:
        yasa["V1"].append("Server kökü çözülmedi")
        return
    lk = oku(kok / "src/features/sk-train/kalip/likidite.ts", yasa)
    kay = oku(kok / "src/features/sk-train/kalip.kayit.ts", yasa)
    cum = oku(kok / "src/features/sk-train/sonuc.cumlesi.ts", yasa)
    p07 = oku(kok / "src/content/sk/train/dersler/p07.json", yasa)
    if not (lk and kay and cum and p07):
        return
    tl = re.search(r"export const CUMLE_DEGER_TURLERI = \[([^\]]*)\] as const", cum)
    if not tl or "'carpan'" not in tl.group(1):
        yasa["R"].append("CUMLE_DEGER_TURLERI `carpan` taşımıyor")
    # X63: Server'ın değer türü kümesi = `SKCumleBicimi`nin bildiği küme (yeni tür gelirse iOS onu «—» basar → burada kırmızı).
    IOS_TURLER = {"sayi", "para", "tutar", "fiyat", "yuzde", "yuzdeIsaretli", "kat", "r", "sure", "metin", "plan", "carpan", "etiket"}
    if tl and {x.strip().strip("'") for x in tl.group(1).split(",") if x.strip()} != IOS_TURLER:
        yasa["R"].append(f"CUMLE_DEGER_TURLERI ≠ iOS `SKCumleBicimi` kümesi: {tl.group(1)}")
    if "onEtiket?: string;" not in cum:
        yasa["R"].append("Server `CumleDegeri.onEtiket` yok (X63)")
    sn = re.search(r"export const CUMLE_SINIRLARI = \[([^\]]*)\] as const", cum)
    if not sn or [x.strip().strip("'") for x in sn.group(1).split(",")] != ["<", ">", "≥"]:
        yasa["R"].append("CUMLE_SINIRLARI ≠ ['<', '>', '≥']")

    def arayuz(ad: str) -> str:
        m = re.search(r"export interface " + ad + r" \{(.*?)\n\}", lk, re.S)
        return m.group(1) if m else ""
    ps, ts = arayuz("ParitSonucu"), arayuz("LikiditeTurSonucu")
    for a in ("sym", "g", "slip", "out", "kat", "p", "spread", "lv", "got", "net", "basabas", "kaymaP1x", "ucretP1x", "toplamP1x"):
        if not re.search(r"\b" + a + r"\??\s*:", ps):
            yasa["R"].append(f"ParitSonucu.{a} yok")
    if not re.search(r"basabas: \{ p: number; d: number \} \| null", ps):
        yasa["R"].append("ParitSonucu.basabas {p, d} | null değil")
    for a in ("semboller", "puan", "puanTavani", "sira", "kilitMs", "dolumMs"):
        if not re.search(r"\b" + a + r"\s*:", ts):
            yasa["R"].append(f"LikiditeTurSonucu.{a} yok")
    ek = re.search(r"const likiditeEki: KalipEki = \{(.*?)\n\};", kay, re.S)
    if not ek or not re.search(r"tur: t\.length, puanToplam: puan, puanTavani: tavan, netP1x: .*?cumle: likiditeKarneCumlesi\(s, g\.turlar\)", ek.group(1), re.S):
        yasa["R"].append("likiditeEki.karne {tur · puanToplam · puanTavani · netP1x · puan · cumle} yok")
    if "sembol: karar.sira.join(',')" not in lk:
        yasa["R"].append("likidite ac() sembolü gösterim sırası (karar.sira) değil")
    try:
        sab = json.loads(p07)["sabitler"]
        for a in ("KILIT_SN", "KAYMA_TABAN", "MERDIVEN", "TUR"):
            if a not in sab:
                yasa["R"].append(f"p07.json sabiti {a} yok")
    except (ValueError, KeyError) as e:
        yasa["R"].append(f"p07.json okunamadı: {e}")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    k7, kk, ka, md, ds = (oku(p, yasa) for p in (KARNE7, KALIP_KARNE, KARNE, MODEL, DEFTER.SUNUM))
    vaka = davranis(yasa, k7, ka) if k7 and ka else 0
    kablo(yasa, k7, kk, ka, md, ds)
    n = sozluk(yasa, k7)
    sunucu(yasa)
    if yasa["V1"]:
        print("⚪ sk_p07_karne ÖLÇÜLEMEDİ:\n  " + "\n  ".join(yasa["V1"]))
        return 2
    kirmizi = [f"{y}: {m}" for y in YASALAR for m in yasa[y]]
    if kirmizi:
        print("🔴 sk_p07_karne:\n  " + "\n  ".join(kirmizi[:40]) + (f"\n  … +{len(kirmizi) - 40}" if len(kirmizi) > 40 else ""))
        return 1
    print(f"✅ sk_p07_karne: D swiftc {vaka} vaka (pilot ekranı EN · TR elle · ≥ defter bitti · carpan/sinir) · K kablo · S {n} anahtar · R Server S-P07")
    return 0


if __name__ == "__main__":
    sys.exit(main())
