#!/usr/bin/env python3
"""DEFTER SUNUM NÖBETİ — iOS Blok 534-d6 (S · T · K; orkestra f8fb8079)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Train defterinin satırları (tur başlığı + rozet · P01 · P05 enter/pass/missed · P02) üç iniş denetiminde
 (534-d3 → d5) alt dize nöbetiyle korunmaya çalışıldı; her turda yeni bir sınıf kaçtı (9/12 · 9/16 · 8/17):
 metin taraması anlamı kanıtlayamaz. Bu nöbet DAVRANIŞLA kanıtlar: saf sunum katmanı
 (`SKDefterSunum.swift`, SwiftUI'siz) swiftc'de derlenir, Server biçimli fikstür çözülür, çıktı pilot
 baytı + rol kuralıyla ELLE yazılmış beklenen tabloyla birebir karşılaştırılır (emsal `cuzdan_dto_455_guard` ·
 `klasik_pnl_455_guard`).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D1 ÇÖZME — probe derlenir ve fikstürün her turu (durum · kalıp · `karar` · `sonuc` ham JSON) çözülür.
  D2 ÇIKTI — her tur için `SKDefterSunum.tur` çıktısı beklenen parça tablosuyla birebir: metin, rol
     (govde/etiket/veri/zarar/vurgu/soluk/amber), rozet biçimi, sayısal kasa, satır sırası. Takas / yanlış
     kaynak / yanlış hane / yanlış rol / yanlış dal → kırmızı.
  F1 FİKSTÜR — Server anahtarlarına çivili: her `sonuc` anahtarı o dersin Server `sonuc` metninde VAR
     (P05 `p05Kaydi` + enter/pass/missed blokları · P01 kapanış · P02 `sinyal-seferi`); `reason`/`mode`/`res`
     kümeleri Server'ın; `durum`/`kalip` Swift enum ham değerleri. Kapsam: ders × mod × dil tablosu (aşağıda)
     eksiksiz — bir hücre düşerse kırmızı (davranış testi daralamaz).
  K  KAPI — `SKDefter.swift` yalnız çizer: `struct`/`extension` kümesi tabloyla birebir; `sonuc`/`karar`/
     `netP1x`/`durum`/`kalip`/`sira`/`sembol`/`aralik` okuyan tek yer `SKDefterTurGirdisi(tur)` + P08 funding
     (`fundingSatirlari`, KARAR 41) + dolum (`SKTrainDolumDTO`); `SKSayi` · `SKSanalDolar` · `SKM3Bicim` ·
     `AppLocale.t(` · `Color.rdl*` · `?:` renk seçimi yalnız izin listesindeki yerlerde; iki defter dosyasında
     `String(format:` 0 ve `"\\(` yalnız `\\(sira)` DEĞİL — hiç yok (sayı metni yalnız `SKSayi`/`SKSanalDolar`/
     `SKM3Bicim`); `SKDefterSunum.swift` `import Foundation` dışında import taşımaz, `Color`/`View` geçmez.
     (g) GÖVDE ÇAPASI (Blok 534-d7 K1, d5 `gerek`/480 emsali): çizen View'lar (`SKDefter` · `SKDefterTuru` ·
     `SKDefterSatirGorunumu` · `SKDefterParcaGorunumu`) + `extension SKDefterSozlugu` · `SKDefterTurGirdisi` ·
     `SKDefterRol`ün yorumsuz, boşluğu düzlenmiş gövdesi aşağıdaki KANON metniyle BÜTÜNÜYLE eşit. Saf çıktıyı
     kesen/süzen/değiştiren, saf dışı satır ekleyen, ikinci sözlük kuran her View değişikliği kırmızı; bilerek
     değişiklik KANON'u da günceller (tablo + kod birlikte = NOT sınıfı). (b) model alanı listesi `SKTrainTurDTO`nun
     BÜTÜN alanları (DTO'dan türetilir). (h) N3: `SKTrainTurDurumu.renk` = `SKDefterSunum.durumRolu(self).renk`
     (tek tablo; ikinci renk kopyası yok).
  V1 VAKUM — kaynaklar okunur, fikstür ≥ 20 tur, her kesilen yapı bulunur, Server kökü çözülür; yoksa
     ÖLÇÜLEMEDİ (2).
Server kökü `tools/ortak/sunucu_kok` (tek kapı). Koşum: python3 tools/numbers/sk_defter_sunum_534_guard.py
Mutasyon: `sk_defter_sunum_534_mutasyon.py` (nöbet değildir).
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

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

# `SK_TRAIN_KOK`: mutasyon sınavının geçici kopyası (yalnız `*_mutasyon.py`).
KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TRAIN = UYG / "SK" / "Train"
SUNUM = TRAIN / "SKDefterSunum.swift"
DEFTER = TRAIN / "SKDefter.swift"
BURASI = Path(__file__).resolve().parent
PROBE = BURASI / "sk_defter_sunum_534_probe.swift"
# Fikstür: mutasyon kopyasında (`SK_TRAIN_KOK/tools/numbers/…`) varsa o, yoksa buradaki (B14 türü tablo+kod mutantı için).
FIKSTUR = next(p for p in (KOK / "tools/numbers/sk_defter_sunum_534_fikstur.json", BURASI / "sk_defter_sunum_534_fikstur.json") if p.is_file())
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
# Tam derlenen çekirdek (sk_sayi_vektor_guard ile aynı küme + BuyukHarf).
CEKIRDEK = [UYG / "SK/Cekirdek/SKSayi.swift", UYG / "SK/Cekirdek/SKSanalDolar.swift", UYG / "SK/Cekirdek/SKKlavyeMerdiveni.swift",
            UYG / "SK/Uyanis/SKStrikeBicim.swift", UYG / "Extensions&Enums/SymbolFormatting.swift", UYG / "Utils/BuyukHarf.swift"]
# Dosyadan KESİLEN yapılar (dosya SwiftUI/Firebase taşır; yapı kendisi Foundation): (dosya, imza).
KESIM = [(UYG / "SK/Ekranlar/SKM3KokYoklamasi.swift", "enum SKHamJSON: Decodable"),
         (TRAIN / "SKKarne.swift", "extension SKHamJSON"),
         (UYG / "SK/Servis/SKM3Istemci.swift", "enum SKM3Bicim"),
         (TRAIN / "SKTrainModelleri.swift", "enum SKTrainTurDurumu"),
         (TRAIN / "SKTrainModelleri.swift", "enum SKTrainKalip")]
STRINGS = {d: (UYG / f"Localization/{d}.lproj/Localizable.strings", UYG / f"Localization/{d}.lproj/Localizable.stringsdict") for d in ("en", "tr")}
SRV_TPSL = "src/features/sk-train/kalip/tp-sl-tur.ts"
SRV_SINYAL = "src/features/sk-train/kalip/sinyal-seferi.ts"
YASALAR = ("D1", "D2", "F1", "K", "V1")

# F1 kapsam tablosu: (ders, mod/durum) → gereken diller. Fikstür adı `<ders>-<...>-<dil>`.
KAPSAM = {
    ("P05", "enter", "yesil"): {"en", "tr"}, ("P05", "enter", "kirmizi"): {"en", "tr"}, ("P05", "pass", ""): {"en", "tr"},
    ("P05", "missed", "back"): {"en", "tr"}, ("P05", "missed", "expired"): {"en", "tr"}, ("P05", "acik", ""): {"tr"},
    ("P01", "TP", ""): {"en", "tr"}, ("P01", "SL", ""): {"en"}, ("P01", "SURE", ""): {"tr"}, ("P01", "acik", ""): {"en", "tr"},
    ("P02", "KAPANDI", ""): {"en", "tr"}, ("P02", "KACIRILDI", ""): {"en"},
}
# K: SKDefter.swift'in yapı tablosu (ad → gerekçe).
DEFTER_YAPILAR = {
    "struct SKDefter": "kart + LazyVStack, turları `SKDefterTuru`ye verir",
    "extension SKDefterSozlugu": "uygulama sözlüğü (AppLocale + buyukHarf(.dil))",
    "extension SKDefterTurGirdisi": "DTO → girdi (tek okuma yeri)",
    "extension SKDefterRol": "rol → renk · yazı rolü tablosu",
    "private struct SKDefterTuru": "saf satırları + dolum + funding çizer",
    "private struct SKDefterSatirGorunumu": "satır: sütunlar / kotasyon",
    "private struct SKDefterParcaGorunumu": "parça: rozet / yazı",
    "private struct SKDolumSatiri": "dolum satırı (SKTrainDolumDTO; S kapsamı dışı, KARAR 41 öncesi)",
    "extension SKTrainDolumDTO": "adet metni (Blok 534-f)",
    "struct SKFundingSatiri": "P08 funding satırı (KARAR 41; S kapsamı dışı)",
}


# K (g) GÖVDE ÇAPASI — kanonik metin (yorumsuz; karşılaştırmada boşluk düzlenir). Bilerek değişiklik = burası da değişir.
KANON = {
    "struct SKDefter: View": r"""
struct SKDefter: View {
    let turlar: [SKTrainTurDTO]
    var turSuresiMs: Double? = nil
    var kararSuresiMs: Double? = nil
    var body: some View {
        SKYuzeyKarti(baslik: "LEDGER", dilAnahtari: "sk.train.etiket.defter", bilgi: "train.lesson") {
            if turlar.isEmpty {
                SKYuzeyDurumu(metin: SKM3KokDurumu.bos.metin)
            } else {
                let sirali = turlar.sorted { $0.sira > $1.sira }
                LazyVStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    ForEach(sirali) { tur in
                        SKDefterTuru(tur: tur, turSuresiMs: turSuresiMs, kararSuresiMs: kararSuresiMs)
                        if tur.id != sirali.last?.id {
                            Rectangle().fill(Color.rdlCizgi).frame(height: 1)
                        }
                    }
                }
            }
        }
    }
}""",
    "extension SKDefterSozlugu": r"""
extension SKDefterSozlugu {
    static var uygulama: SKDefterSozlugu {
        SKDefterSozlugu(dil: AppLocale.paraDili,
                        t: { AppLocale.t($0, value: $1) },
                        cogul: { AppLocale.plural($0, $1, $2) },
                        buyukHarf: { $0.buyukHarf(.dil) })
    }
}""",
    "extension SKDefterTurGirdisi": r"""
extension SKDefterTurGirdisi {
    init(_ tur: SKTrainTurDTO) {
        self.init(sira: tur.sira, sembol: tur.sembol, aralik: tur.aralik, durum: tur.durum, kalip: tur.kalip,
                  netP1x: tur.netP1x, karar: tur.karar, sonuc: tur.sonuc)
    }
}""",
    "extension SKDefterRol": r"""
extension SKDefterRol {
    var renk: Color {
        switch self {
        case .govde: return .rdlMetin
        case .etiket, .soluk: return .rdlSoluk
        case .veri: return .rdlVeri
        case .zarar: return .rdlZarar
        case .vurgu: return .rdlVurgu
        case .amber: return .rdlAmber
        }
    }
    var yaziRolu: RDLYaziRolu { self == .etiket ? .etiket : .satirMetni }
}""",
    "private struct SKDefterTuru": r"""
private struct SKDefterTuru: View {
    let tur: SKTrainTurDTO
    let turSuresiMs: Double?
    let kararSuresiMs: Double?
    var body: some View {
        let satirlar = SKDefterSunum.tur(SKDefterTurGirdisi(tur), turSuresiMs: turSuresiMs, kararSuresiMs: kararSuresiMs,
                                         sozluk: .uygulama)
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            ForEach(Array(satirlar.enumerated()), id: \.offset) { _, satir in
                SKDefterSatirGorunumu(satir: satir)
            }
            ForEach(Array(tur.dolumlar.enumerated()), id: \.offset) { _, d in
                SKDolumSatiri(dolum: d)
            }
            ForEach(Array(fundingSatirlari.enumerated()), id: \.offset) { _, f in
                SKFundingSatiri(satir: f)
            }
        }
    }
    private var fundingSatirlari: [[String: SKHamJSON]] {
        (tur.sonuc?["funding"]?["satirlar"].dizi ?? []).compactMap(\.nesneDegeri)
    }
}""",
    "private struct SKDefterSatirGorunumu": r"""
private struct SKDefterSatirGorunumu: View {
    let satir: SKDefterSatiri
    var body: some View {
        switch satir {
        case .sutunlar(let sol, let sag):
            HStack(spacing: normalizeWidth(8)) {
                ForEach(Array(sol.enumerated()), id: \.offset) { _, p in SKDefterParcaGorunumu(parca: p) }
                Spacer(minLength: 0)
                ForEach(Array(sag.enumerated()), id: \.offset) { _, p in SKDefterParcaGorunumu(parca: p) }
            }
        case .kotasyon(let etiket, let deger, let rol):
            SKKotasyonSatiri(etiket: etiket, deger: deger, degerRengi: rol.renk)
        }
    }
}""",
    "private struct SKDefterParcaGorunumu": r"""
private struct SKDefterParcaGorunumu: View {
    let parca: SKDefterParca
    var body: some View {
        if parca.bicim == .rozet {
            SKRozet(metin: parca.metin, renk: parca.rol.renk, bicim: .cerceve)
        } else {
            let yazi = Text(verbatim: parca.metin)
            (parca.sayisal ? yazi.monospacedDigit() : yazi)
                .rdlYazi(parca.rol.yaziRolu)
                .foregroundStyle(parca.rol.renk)
                .skTekSatir()
        }
    }
}""",
}
# K (b) DTO alanı okuma: izinli satırlar (tablo). Alan listesi `SKTrainTurDTO`dan türer; burada olmayan alan HİÇ okunamaz.
IZINLI_SATIR = {
    "id": {"if tur.id != sirali.last?.id {"},
    "sonuc": {'netP1x: tur.netP1x, karar: tur.karar, sonuc: tur.sonuc)', '(tur.sonuc?["funding"]?["satirlar"].dizi ?? []).compactMap(\\.nesneDegeri)'},
    "karar": {'netP1x: tur.netP1x, karar: tur.karar, sonuc: tur.sonuc)'},
    "netP1x": {'netP1x: tur.netP1x, karar: tur.karar, sonuc: tur.sonuc)'},
    "durum": {'self.init(sira: tur.sira, sembol: tur.sembol, aralik: tur.aralik, durum: tur.durum, kalip: tur.kalip,'},
    "kalip": {'self.init(sira: tur.sira, sembol: tur.sembol, aralik: tur.aralik, durum: tur.durum, kalip: tur.kalip,'},
    "sembol": {'self.init(sira: tur.sira, sembol: tur.sembol, aralik: tur.aralik, durum: tur.durum, kalip: tur.kalip,'},
    "aralik": {'self.init(sira: tur.sira, sembol: tur.sembol, aralik: tur.aralik, durum: tur.durum, kalip: tur.kalip,'},
    "sira": {'self.init(sira: tur.sira, sembol: tur.sembol, aralik: tur.aralik, durum: tur.durum, kalip: tur.kalip,',
             "let sirali = turlar.sorted { $0.sira > $1.sira }"},
    "dolumlar": {"ForEach(Array(tur.dolumlar.enumerated()), id: \\.offset) { _, d in"},
    # Dolum satırı `SKTrainDolumDTO.ucretP1x` okur (aynı ad, başka DTO; S kapsamı dışı, KARAR 41).
    "ucretP1x": {'Text(verbatim: AppLocale.t("sk.train.etiket.ucret", value: "FEE · %@").replacingOccurrences(of: "%@", with: SKTrainPara.metin(dolum.ucretP1x)))'},
}


def duz(t: str) -> str:
    return re.sub(r"\s+", " ", yorumsuz(t)).strip()


def dto_alanlari() -> list[str] | None:
    k = (TRAIN / "SKTrainModelleri.swift").read_text(encoding="utf-8") if (TRAIN / "SKTrainModelleri.swift").is_file() else ""
    b = blok(yorumsuz(k), "struct SKTrainTurDTO:")
    return re.findall(r"^\s*(?:let|var) (\w+)\s*:", b, re.M) if b else None


def dengeli(t: str, i: int, ac: str = "{", kapa: str = "}") -> str:
    d = 0
    for k in range(i, len(t)):
        if t[k] == ac:
            d += 1
        elif t[k] == kapa:
            d -= 1
            if d == 0:
                return t[i:k + 1]
    return t[i:]


def blok(kaynak: str, imza: str) -> str | None:
    i = kaynak.find(imza)
    if i < 0:
        return None
    j = kaynak.index("{", i)
    return kaynak[i:j] + dengeli(kaynak, j)


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return "\n".join(re.sub(r"//.*$", "", l) for l in t.splitlines())


def kesim_dosyasi(yasa: dict[str, list[str]]) -> str | None:
    parcalar = ["import Foundation\n"]
    for yol, imza in KESIM:
        k = yol.read_text(encoding="utf-8") if yol.is_file() else ""
        b = blok(k, imza)
        if not b:
            yasa["V1"].append(f"kesim yok: `{imza}` ({yol.name})")
            return None
        parcalar.append(b)
    td = (TRAIN / "SKTurDurumu.swift").read_text(encoding="utf-8")
    ma = blok(td, "    var metinAnahtari")
    coin = [l for l in (UYG / "SK/Coin/SKCoinModel.swift").read_text(encoding="utf-8").splitlines() if "static let p1xDolar" in l]
    if not ma or not coin:
        yasa["V1"].append("kesim yok: `metinAnahtari` / `p1xDolar`")
        return None
    parcalar.append("extension SKTrainTurDurumu {\n" + ma + "\n}")
    parcalar.append("enum SKTrainZaman {}")
    parcalar.append("enum SKCoinPara {\n" + coin[0] + "\n}")
    return "\n\n".join(parcalar) + "\n"


def probe(yasa: dict[str, list[str]]) -> None:
    kesim = kesim_dosyasi(yasa)
    if kesim is None:
        return
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    kaynaklar = [SUNUM, *CEKIRDEK, PROBE]
    eksik = [str(k) for k in kaynaklar + [FIKSTUR] if not k.is_file()]
    if eksik:
        yasa["V1"].append(f"kaynak yok: {eksik}")
        return
    ozet = hashlib.sha256(kesim.encode())
    for k in kaynaklar:
        ozet.update(k.read_bytes())
    onbellek = Path(tempfile.gettempdir()) / f"sk-defter-sunum-534-{ozet.hexdigest()[:16]}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory(prefix="sk-defter-534-") as d:
            kes = Path(d) / "kesim.swift"
            kes.write_text(kesim, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(kes), *map(str, kaynaklar), "-o", str(cikti)],
                                       capture_output=True, text=True, env=env, timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return
            if derle.returncode != 0:
                hata = [l for l in derle.stderr.splitlines() if "error:" in l] or derle.stderr.strip().splitlines() or ["?"]
                yasa["D1"].append(f"probe derlenmedi: {hata[0][-220:]}")
                return
            cikti.replace(onbellek)
    args = [str(onbellek), str(FIKSTUR), str(STRINGS["en"][0]), str(STRINGS["tr"][0]), str(STRINGS["en"][1]), str(STRINGS["tr"][1])]
    kos = subprocess.run(args, capture_output=True, text=True, timeout=120)
    for l in kos.stdout.splitlines():
        mm = re.match(r"\s*(D\d) (.*)", l)
        if mm and mm.group(1) in yasa:
            yasa[mm.group(1)].append(mm.group(2))
    if kos.returncode != 0 and not (yasa["D1"] or yasa["D2"]):
        yasa["D1"].append(f"probe çöktü (çıkış {kos.returncode}): {kos.stderr.strip()[-200:]}")
    elif kos.returncode == 0 and "PROBE ✅" not in kos.stdout:
        yasa["V1"].append("probe hüküm satırı yok")


def anahtarlar(h, out: set[str]) -> None:
    if isinstance(h, dict):
        for k, v in h.items():
            out.add(k)
            anahtarlar(v, out)


def fikstur(yasa: dict[str, list[str]], sunucu: Path) -> None:
    try:
        f = json.loads(FIKSTUR.read_text(encoding="utf-8"))
        turlar = f["turlar"]
    except (OSError, ValueError, KeyError) as e:
        yasa["V1"].append(f"fikstür okunamadı: {e}")
        return
    if len(turlar) < 20:
        yasa["V1"].append(f"fikstür {len(turlar)} tur (< 20)")
    tpsl = yorumsuz((sunucu / SRV_TPSL).read_text(encoding="utf-8"))
    sinyal = yorumsuz((sunucu / SRV_SINYAL).read_text(encoding="utf-8"))
    p05k = (blok(tpsl, "function p05Kaydi(") or "") + "\n" + (blok(tpsl, "function basaBas(") or "")
    srv = {"P05": p05k + "\n".join(dengeli(tpsl, m.end() - 1) for m in re.finditer(r"\bsonuc:\s*\{", tpsl) if "ders: 'P05'" in dengeli(tpsl, m.end() - 1)),
           "P01": "\n".join(dengeli(tpsl, m.end() - 1) for m in re.finditer(r"\bsonuc:\s*\{", tpsl) if "ders: 'P01'" in dengeli(tpsl, m.end() - 1)),
           "P02": "\n".join(dengeli(sinyal, m.end() - 1) for m in re.finditer(r"\bsonuc:\s*\{", sinyal) if "riskYuzde: g.riskYuzde" in dengeli(sinyal, m.end() - 1))}
    for d, k in srv.items():
        if len(k) < 200:
            yasa["V1"].append(f"Server {d} sonuc bloğu bulunamadı")
    reasons = set(re.findall(r"kacirildi\('(\w+)'", tpsl)) | set(re.findall(r"'(target|stop|time)'", tpsl))
    durumlar = {"BEKLIYOR", "ACIK", "KAPANDI", "KACIRILDI_GECERLI", "KACIRILDI_HATA", "VOID"}
    kaliplar = {"tp-sl-tur", "sinyal-seferi", "cagri", "bolge", "zamana-yayma", "likidite", "tasfiye"}
    kapsam: dict[tuple, set[str]] = {k: set() for k in KAPSAM}
    for t in turlar:
        ad, dil, tur = t.get("ad", "?"), t.get("dil"), t.get("tur", {})
        if dil not in ("en", "tr") or not t.get("pilot") or not t.get("beklenen"):
            yasa["F1"].append(f"{ad}: dil/pilot/beklenen eksik")
        if tur.get("durum") not in durumlar or tur.get("kalip") not in kaliplar:
            yasa["F1"].append(f"{ad}: durum/kalıp Swift ham değeri değil")
        s = tur.get("sonuc")
        ders = (s or {}).get("ders") or ("P02" if tur.get("kalip") == "sinyal-seferi" else tur.get("karar", {}).get("ders"))
        if s:
            k: set[str] = set()
            anahtarlar(s, k)
            yok = sorted(a for a in k if not re.search(r"\b" + re.escape(a) + r"\b", srv.get(ders, "")))
            if ders not in srv or yok:
                yasa["F1"].append(f"{ad}: `sonuc` anahtarları Server {ders} sonuc'unda yok: {yok or ders}")
            if "reason" in s and s["reason"] not in reasons:
                yasa["F1"].append(f"{ad}: reason {s['reason']!r} Server kümesinde değil {sorted(reasons)}")
            if "mode" in s and s["mode"] not in {"enter", "pass", "missed"}:
                yasa["F1"].append(f"{ad}: mode {s['mode']!r}")
            if "res" in s and s["res"] not in {"TP", "SL", "SURE"}:
                yasa["F1"].append(f"{ad}: res {s['res']!r} (Server CikisNedeni)")
        # kapsam hücresi
        if ders == "P05" and s and s.get("mode") == "enter":
            hucre = ("P05", "enter", "yesil" if (tur.get("netP1x") or 0) >= 0 else "kirmizi")
        elif ders == "P05" and s and s.get("mode") == "pass":
            hucre = ("P05", "pass", "")
        elif ders == "P05" and s and s.get("mode") == "missed":
            hucre = ("P05", "missed", s.get("reason"))
        elif ders == "P05" and tur.get("durum") == "ACIK":
            hucre = ("P05", "acik", "")
        elif ders == "P01" and s:
            hucre = ("P01", s.get("res"), "")
        elif ders == "P01" and tur.get("durum") == "ACIK":
            hucre = ("P01", "acik", "")
        elif ders == "P02":
            hucre = ("P02", "KAPANDI" if tur.get("durum") == "KAPANDI" else "KACIRILDI", "")
        else:
            hucre = None
        if hucre in kapsam:
            kapsam[hucre].add(dil)
    for h, gerek in KAPSAM.items():
        if not gerek <= kapsam[h]:
            yasa["F1"].append(f"kapsam hücresi eksik: {h} diller {sorted(gerek - kapsam[h])}")


def kapi(yasa: dict[str, list[str]]) -> None:
    defter = DEFTER.read_text(encoding="utf-8")
    sunum = SUNUM.read_text(encoding="utf-8")
    dk, sk = yorumsuz(defter), yorumsuz(sunum)
    # (a) yapı kümesi birebir
    yapilar = set(re.findall(r"^((?:private )?(?:struct|extension|enum|class|final class) \w+)", dk, re.M))
    if yapilar != set(DEFTER_YAPILAR):
        yasa["K"].append(f"SKDefter.swift yapıları ≠ tablo: fazla {sorted(yapilar - set(DEFTER_YAPILAR))} eksik {sorted(set(DEFTER_YAPILAR) - yapilar)}")
    # (b) model okuma yerleri — `SKTrainTurDTO`nun BÜTÜN alanları (Blok 534-d7 K1; d6'da 8 alandı). Etiket (`ad:`) sayılmaz.
    alanlar = dto_alanlari()
    if not alanlar or len(alanlar) < 20:
        yasa["V1"].append(f"SKTrainTurDTO alanları okunamadı ({alanlar})")
        alanlar = alanlar or []
    for alan in alanlar:
        izin = IZINLI_SATIR.get(alan, set())
        for l in dk.splitlines():
            if re.search(r"\b" + alan + r"\b(?!\s*:)", l) and l.strip() not in izin:
                yasa["K"].append(f"SKDefter.swift `{alan}` okuyor (izin dışı): {l.strip()[:100]}")
    # (c) biçimleyici / sözlük / renk yalnız izinli yerlerde
    tur_k = blok(dk, "private struct SKDefterTuru") or ""
    satir_k = blok(dk, "private struct SKDefterSatirGorunumu") or ""
    parca_k = blok(dk, "private struct SKDefterParcaGorunumu") or ""
    for ad, k in (("SKDefterTuru", tur_k), ("SKDefterSatirGorunumu", satir_k), ("SKDefterParcaGorunumu", parca_k)):
        if not k:
            yasa["K"].append(f"`{ad}` yok")
            continue
        for yasak in ("SKSayi.", "SKSanalDolar.", "SKM3Bicim.", "AppLocale.", "Color.rdl", "String(format:", ' ? Color', 'buyukHarf', "SKTrainPara."):
            if yasak in k:
                yasa["K"].append(f"`{ad}` kendi hesabını yapıyor: `{yasak}`")
    if "SKDefterSunum.tur(SKDefterTurGirdisi(tur), turSuresiMs: turSuresiMs, kararSuresiMs: kararSuresiMs," not in tur_k:
        yasa["K"].append("`SKDefterTuru` saf katmanı (`SKDefterSunum.tur`) çağırmıyor")
    if not re.search(r"ForEach\(Array\(satirlar\.enumerated\(\)\), id: \\\.offset\) \{ _, satir in\s*SKDefterSatirGorunumu\(satir: satir\)", tur_k):
        yasa["K"].append("`SKDefterTuru` saf satırları `SKDefterSatirGorunumu` ile çizmiyor")
    if not re.search(r"case \.sutunlar\(let sol, let sag\):\s*HStack\(spacing: normalizeWidth\(8\)\) \{\s*ForEach\(Array\(sol\.enumerated\(\)\)[^\n]*\n\s*Spacer\(minLength: 0\)\s*ForEach\(Array\(sag\.enumerated\(\)\)", satir_k):
        yasa["K"].append("`SKDefterSatirGorunumu.sutunlar` sol · Spacer · sağ değil")
    if "SKKotasyonSatiri(etiket: etiket, deger: deger, degerRengi: rol.renk)" not in satir_k:
        yasa["K"].append("`SKDefterSatirGorunumu.kotasyon` rolün rengini çizmiyor")
    if not re.search(r"if parca\.bicim == \.rozet \{\s*SKRozet\(metin: parca\.metin, renk: parca\.rol\.renk, bicim: \.cerceve\)", parca_k) \
            or not re.search(r"\(parca\.sayisal \? yazi\.monospacedDigit\(\) : yazi\)\s*\.rdlYazi\(parca\.rol\.yaziRolu\)\s*\.foregroundStyle\(parca\.rol\.renk\)\s*\.skTekSatir\(\)", parca_k):
        yasa["K"].append("`SKDefterParcaGorunumu` rozet / yazı çizimi rolden değil")
    rol_k = blok(dk, "extension SKDefterRol") or ""
    ROL = {"govde": ".rdlMetin", "etiket, .soluk": ".rdlSoluk", "veri": ".rdlVeri", "zarar": ".rdlZarar", "vurgu": ".rdlVurgu", "amber": ".rdlAmber"}
    if not all(f"case .{r}: return {c}" in rol_k for r, c in ROL.items()) or rol_k.count("case .") != len(ROL) \
            or "var yaziRolu: RDLYaziRolu { self == .etiket ? .etiket : .satirMetni }" not in rol_k:
        yasa["K"].append("`SKDefterRol` renk/yazı rolü tablosu ≠ plan §0.3 (govde metin · etiket/soluk soluk · veri · zarar · vurgu · amber)")
    # (d) biçim yasağı: iki defter dosyasında String(format:) 0, dize içi `\(` 0; sunum yalnız Foundation
    for ad, k in (("SKDefter.swift", dk), ("SKDefterSunum.swift", sk)):
        if "String(format:" in k:
            yasa["K"].append(f"{ad}: `String(format:` yasak (sayı metni yalnız SKSayi/SKSanalDolar/SKM3Bicim)")
        if re.search(r'"[^"\n]*\\\(', k):
            yasa["K"].append(f"{ad}: dize içi `\\(` yasak")
    if re.findall(r"^import (?!Foundation$)\w+", sk, re.M) or re.search(r"\b(Color|View|Text|SwiftUI)\b", sk):
        yasa["K"].append("SKDefterSunum.swift Foundation dışına çıkıyor (SwiftUI/Color/View)")
    # (e) sözlük: uygulama sözlüğü AppLocale'e, büyük harf `.dil` kipine bağlı
    soz_k = blok(dk, "extension SKDefterSozlugu") or ""
    if not re.search(r"SKDefterSozlugu\(dil: AppLocale\.paraDili,\s*t: \{ AppLocale\.t\(\$0, value: \$1\) \},\s*cogul: \{ AppLocale\.plural\(\$0, \$1, \$2\) \},\s*buyukHarf: \{ \$0\.buyukHarf\(\.dil\) \}\)", soz_k):
        yasa["K"].append("uygulama sözlüğü AppLocale.t(value:) · plural · buyukHarf(.dil) değil")
    # (f) sunum: her `s.t("K", "V")` anahtarı iki `.strings`te var (uydurma anahtar yok)
    kullanilan = set(re.findall(r'\bsoz\.t\("([\w.]+)"', sk)) | set(re.findall(r'\bsoz\.cogul\("([\w.]+)"', sk))
    for d, (strs, sd) in STRINGS.items():
        m = strs.read_text(encoding="utf-8") if strs.is_file() else ""
        c = sd.read_text(encoding="utf-8") if sd.is_file() else ""
        yok = sorted(a for a in kullanilan if f'"{a}" =' not in m and f"<key>{a}</key>" not in c)
        if yok:
            yasa["K"].append(f"{d} Localizable: sunumun anahtarı yok: {yok}")
    if len(kullanilan) < 20:
        yasa["V1"].append(f"sunum anahtar sayısı {len(kullanilan)} (< 20)")
    # (g) gövde çapası — kanonik metinle bütünüyle eşit (Blok 534-d7 K1)
    for imza, kanon in KANON.items():
        b = blok(dk, imza)
        if b is None:
            yasa["K"].append(f"gövde çapası: `{imza}` yok")
            continue
        g, c = duz(b), duz(kanon)
        if g != c:
            n = next((i for i, (x, y) in enumerate(zip(g, c)) if x != y), min(len(g), len(c)))
            yasa["K"].append(f"gövde çapası: `{imza}` kanonik metinden ayrıldı @{n}: «…{g[max(0, n - 30):n + 50]}…»")
    # (h) N3 — durum rozeti rengi tek tablo: `SKTrainTurDurumu.renk` saf `durumRolu`ndan türer
    tdk = yorumsuz((TRAIN / "SKTurDurumu.swift").read_text(encoding="utf-8")) if (TRAIN / "SKTurDurumu.swift").is_file() else ""
    td_b = blok(tdk, "extension SKTrainTurDurumu") or ""
    if not td_b:
        yasa["V1"].append("SKTurDurumu.swift `extension SKTrainTurDurumu` yok")
    elif "var renk: Color { SKDefterSunum.durumRolu(self).renk }" not in duz(td_b) or ".rdl" in td_b:
        yasa["K"].append("N3: `SKTrainTurDurumu.renk` saf `SKDefterSunum.durumRolu(self).renk` değil (ikinci renk tablosu)")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    try:
        sunucu = ortak_kok("ev")
        for y in (SRV_TPSL, SRV_SINYAL):
            (sunucu / y).read_text(encoding="utf-8")
    except (OSError, SystemExit) as e:
        print(f"🔴 ÖLÇÜLEMEDİ: Server kökü/dosyası okunamadı: {e}")
        return 2
    if not SUNUM.is_file() or not DEFTER.is_file():
        print("🔴 ÖLÇÜLEMEDİ: SKDefterSunum.swift / SKDefter.swift yok")
        return 2
    fikstur(yasa, sunucu)
    kapi(yasa)
    probe(yasa)
    kirmizi = sum(len(v) for v in yasa.values())
    if kirmizi:
        print(f"🔴 sk_defter_sunum_534: {kirmizi} bulgu")
        for y in YASALAR:
            for b in yasa[y]:
                print(f"  {y} {b}")
        return 1
    n = len(json.loads(FIKSTUR.read_text(encoding="utf-8"))["turlar"])
    print(f"✅ sk_defter_sunum_534: {len(YASALAR)} yasa yeşil · {n} fikstür turu birebir (Server {sunucu.name})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
