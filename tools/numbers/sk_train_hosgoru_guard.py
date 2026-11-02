#!/usr/bin/env python3
"""TRAIN HOŞGÖRÜ NÖBETİ — Server'ın yeni ham değeri DTO'yu düşürmez (I-P09c · P09 EXPIRE taslağı Z2).

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Ağdan çözülen Train sayımları düz `String, Codable` idi: Server bu build'in tanımadığı bir değer (P09 `SURESI_DOLDU`,
 S-P09-5 `BIRAKILDI`, yeni kalıp, yeni neden) gönderince o alanı taşıyan BÜTÜN DTO çözülemiyordu — sefer, ilerleme
 ekranının tamamı, ders listesi. Depodaki T7/T9 «aynı saat» nöbetleri depoyu korur, kurulu build'i korumaz. Kural:
 iOS önce iner (hoşgörülü), Server yeni değeri sonra ve bayrakla üretir.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  H1 YAPI — `CryptoHighway/SK/Train` altındaki her `enum X: String, … Codable|Decodable` `SKHosgoruluSayim`ı benimser,
     `case bilinmeyen` taşır; `CaseIterable` olan `allCases`ı `.bilinmeyen`sız yazar. Protokolün `init(from:)`u tanınmayan
     ham değeri `.bilinmeyen`a düşürür (throw yok).
  H2 DAVRANIŞ (swiftc) — modeller + kesilen `SKHamJSON` + üretilen sınav derlenir ve koşar: her sayım tanınmayan ham
     değerde `.bilinmeyen`, bilinen her ham değerde kendisi; `allCases` `.bilinmeyen` içermez. Gerçek Server sefer yanıtı
     (`sk_543_t9_sefer_fikstur.json`) `durum` = `SURESI_DOLDU` → `.suresiDoldu`, `BIRAKILDI` → `.bilinmeyen`, P03 `hal` =
     yeni değer → `.bilinmeyen` ile ÇÖZÜLÜR (DTO düşmez).
  H3 ÇİZİM — `.suresiDoldu` sözü anahtarla (`sk.train.durum.suresiDoldu`, Server'da doğar; aynada yokken varsayılan «—»),
     `.bilinmeyen` «—» soluk; kalıp kaydında `.bilinmeyen` → `SKKalipIskeleti` (oynanamaz, dürüst kapalı satır).
  V1 VAKUM — kaynaklar okunur, ≥ 10 sayım bulunur, swiftc koşar; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_train_hosgoru_guard.py · Mutasyon: `sk_train_hosgoru_mutasyon.py`.
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TRAIN = UYG / "SK/Train"
MODELLER = TRAIN / "SKTrainModelleri.swift"
HAM_JSON = UYG / "SK/Ekranlar/SKM3KokYoklamasi.swift"
TUR_DURUMU = TRAIN / "SKTurDurumu.swift"
KALIP_SW = TRAIN / "SKKalipGorunumu.swift"
SEFER_FIKSTUR = next(p for p in (KOK / "tools/numbers/sk_543_t9_sefer_fikstur.json",
                                 Path(__file__).resolve().parent / "sk_543_t9_sefer_fikstur.json") if p.is_file())
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("H1", "H2", "H3", "V1")
YABANCI = "·yeni-sunucu-degeri·"
# Ağdan gelmeyen Codable sayımlar (saf sunum katmanının kendi rolleri; sınav çıktısı için Codable). Şart: model dosyası
# (`SKTrainModelleri.swift`, Server DTO'ları) onları hiç anmaz — anarsa istisna düşer, H1 kuralı işler.
YEREL = {"SKDefterRol": "SKDefterSunum rol tablosu", "Bicim": "SKDefterSunum.Hucre biçimi"}


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"{p.name} okunamadı: {e}")
        return ""


def yorumsuz(t: str) -> str:
    return "\n".join(re.sub(r"(^|\s)//.*$", "", s) for s in t.splitlines())


def dengeli(t: str, i: int) -> str:
    d = 0
    for j in range(i, len(t)):
        d += {"{": 1, "}": -1}.get(t[j], 0)
        if d == 0:
            return t[i:j + 1]
    return t[i:]


def sayimlar(yasa: dict[str, list[str]]) -> list[dict]:
    """Train'de ağdan çözülen her String sayımı: ad, başlık, vakalar (ad, ham)."""
    out = []
    for p in sorted(TRAIN.rglob("*.swift")):
        k = yorumsuz(oku(p, yasa))
        for m in re.finditer(r"^\s*enum\s+(\w+)\s*:\s*String\s*,([^{]*)\{", k, re.M):
            baslik = m.group(2)
            if not re.search(r"\b(Codable|Decodable)\b", baslik):
                continue
            govde = dengeli(k, m.end() - 1)
            vakalar = []
            for satir in re.findall(r"^\s*case\s+([^\n]+)$", govde, re.M):
                for parca in satir.split(","):
                    mm = re.match(r"\s*(\w+)(?:\s*=\s*\"([^\"]*)\")?\s*$", parca)
                    if mm:
                        vakalar.append((mm.group(1), mm.group(2) if mm.group(2) is not None else mm.group(1)))
            out.append({"ad": m.group(1), "dosya": p.relative_to(KOK), "baslik": baslik, "govde": govde, "vakalar": vakalar})
    return out


def yapi(yasa: dict[str, list[str]], ss: list[dict], modeller: str) -> None:
    if len(ss) < 10:
        yasa["V1"].append(f"yalnız {len(ss)} ağ sayımı bulundu (≥ 10)")
    mk = yorumsuz(modeller)
    if not re.search(r"protocol SKHosgoruluSayim: RawRepresentable, Decodable, Hashable where RawValue == String \{", mk):
        yasa["H1"].append("`SKHosgoruluSayim` protokolü yok ya da imzası değişti")
    ini = re.search(r"extension SKHosgoruluSayim \{\s*init\(from decoder: Decoder\) throws \{(.*?)\n    \}\n\}", mk, re.S)
    if not ini or "self = Self(rawValue: ham) ?? Self.bilinmeyen" not in ini.group(1):
        yasa["H1"].append("`SKHosgoruluSayim.init(from:)` tanınmayan ham değeri `.bilinmeyen`a düşürmüyor")
    for s in ss:
        if s["ad"] in YEREL:
            if re.search(r"\b" + s["ad"] + r"\b", mk):
                yasa["H1"].append(f"`{s['ad']}` yerel sayım istisnası ama model dosyası (Server DTO) onu anıyor")
            continue
        if "SKHosgoruluSayim" not in s["baslik"]:
            yasa["H1"].append(f"{s['dosya']} `{s['ad']}` ağdan çözülüyor ama `SKHosgoruluSayim` değil (bilinmeyen değer DTO'yu düşürür)")
        if not any(v == "bilinmeyen" for v, _ in s["vakalar"]):
            yasa["H1"].append(f"{s['dosya']} `{s['ad']}` `case bilinmeyen` taşımıyor")
        if "CaseIterable" in s["baslik"]:
            al = re.search(r"static var allCases: \[" + s["ad"] + r"\] \{ \[(.*?)\] \}", s["govde"])
            if not al or ".bilinmeyen" in al.group(1):
                yasa["H1"].append(f"`{s['ad']}.allCases` `.bilinmeyen`sız yazılmamış (T7/döngüler Server değeri sanır)")
            # d1 Z4: elle yazılan liste vaka listesinin ta kendisi (sıra dahil) — vaka eklenip liste unutulamaz.
            elif [x.strip().lstrip(".") for x in al.group(1).split(",")] != [v for v, _ in s["vakalar"] if v != "bilinmeyen"]:
                yasa["H1"].append(f"`{s['ad']}.allCases` vaka listesiyle (− bilinmeyen, sıra dahil) aynı değil")


PROBE_BAS = '''import Foundation
var iddia = 0, dusen = 0
func dogrula(_ kosul: Bool, _ ad: String) { iddia += 1; if !kosul { dusen += 1; print("✕ " + ad) } }
func coz<T: Decodable>(_ t: T.Type, _ ham: String) -> T? {
    try? JSONDecoder().decode([T].self, from: Data(("[\\"" + ham + "\\"]").utf8)).first
}
@main
struct Sinav {
    static func main() throws {
'''


def davranis(yasa: dict[str, list[str]], ss: list[dict], modeller: str) -> int:
    ham = re.search(r"\nenum SKHamJSON: Decodable \{.*?\n\}\n", oku(HAM_JSON, yasa) or "", flags=re.S)
    if not ham or not MODELLER.is_file():
        yasa["V1"].append("`enum SKHamJSON` ya da modeller yok")
        return 0
    sat = []
    yalniz_modeller = [s for s in ss if s["dosya"].name == MODELLER.name]
    for s in yalniz_modeller:
        a = s["ad"]
        sat.append(f'        dogrula(coz({a}.self, "{YABANCI}") == .bilinmeyen, "{a}: tanınmayan ham değer → .bilinmeyen")')
        for v, h in s["vakalar"]:
            if v != "bilinmeyen":
                sat.append(f'        dogrula(coz({a}.self, "{h}") == .{v}, "{a}: «{h}» → .{v}")')
        if "CaseIterable" in s["baslik"]:
            sat.append(f'        dogrula(!{a}.allCases.contains(.bilinmeyen), "{a}.allCases .bilinmeyen içermez")')
    # d1 Z3: tip hatası düşürür (doğru), opsiyonel null → nil, zorunlu null → düşer.
    sat.append('        struct Ops: Decodable { let k: SKTrainKapatan? }')
    sat.append('        struct Zor: Decodable { let k: SKTrainKapatan }')
    sat.append('        dogrula((try? JSONDecoder().decode(Ops.self, from: Data("{\\"k\\":7}".utf8))) == nil, "sayı ham değer → tip hatası, DTO düşer")')
    sat.append('        dogrula((try? JSONDecoder().decode(Ops.self, from: Data("{\\"k\\":true}".utf8))) == nil, "mantık ham değer → tip hatası, DTO düşer")')
    sat.append('        dogrula((try? JSONDecoder().decode(Ops.self, from: Data("{\\"k\\":null}".utf8)))?.k == nil && (try? JSONDecoder().decode(Ops.self, from: Data("{\\"k\\":null}".utf8))) != nil, "opsiyonel null → nil, DTO kalır")')
    sat.append('        dogrula((try? JSONDecoder().decode(Zor.self, from: Data("{\\"k\\":null}".utf8))) == nil, "zorunlu null → DTO düşer")')
    sat.append('        dogrula((try? JSONDecoder().decode(Zor.self, from: Data("{\\"k\\":\\"' + YABANCI + '\\"}".utf8)))?.k == .bilinmeyen, "zorunlu alanda tanınmayan → .bilinmeyen, DTO kalır")')
    # Gerçek Server sefer yanıtı: durum ve P03 hal yeni değerle — DTO düşmez.
    f = json.loads(SEFER_FIKSTUR.read_text(encoding="utf-8"))
    ornek = next((o for o in f.get("ornekler", []) if any(x.get("hal") for x in (o["yanit"].get("p03Izleme") or []))), None)
    if ornek is None:
        yasa["V1"].append("sefer fikstüründe P03 `hal` taşıyan örnek yok")
        return 0
    for durum, bek in (("SURESI_DOLDU", ".suresiDoldu"), ("BIRAKILDI", ".bilinmeyen")):
        y = json.loads(json.dumps(ornek["yanit"]))
        y["durum"] = durum
        y["p03Izleme"][0]["hal"] = YABANCI
        veri = json.dumps(y, ensure_ascii=False).replace("\\", "\\\\").replace('"', '\\"')
        sat.append(f'        do {{ let d = try JSONDecoder().decode(SKTrainSeferDTO.self, from: Data("{veri}".utf8))')
        sat.append(f'             dogrula(d.durum == {bek}, "sefer yanıtı durum {durum} → {bek}")')
        sat.append(f'             dogrula(d.p03Izleme?.first?.hal == .bilinmeyen, "sefer yanıtı P03 hal yeni değer → .bilinmeyen") }}')
        sat.append(f'        catch {{ dogrula(false, "sefer yanıtı durum {durum}: DTO DÜŞTÜ \\(error)") }}')
    kaynak = PROBE_BAS + "\n".join(sat) + '\n        print("IDDIA \\(iddia) DUSEN \\(dusen)")\n    }\n}\n'
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-hosgoru-") as d:
        (Path(d) / "kesit.swift").write_text("import Foundation\n" + ham.group(0), encoding="utf-8")
        (Path(d) / "sinav.swift").write_text(kaynak, encoding="utf-8")
        cikti = Path(d) / "sinav"
        try:
            r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(MODELLER), str(Path(d) / "kesit.swift"),
                                str(Path(d) / "sinav.swift"), "-o", str(cikti)], capture_output=True, text=True, env=env, timeout=300)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşmadı: {e}")
            return 0
        if r.returncode != 0:
            hata = [l for l in r.stderr.splitlines() if "error:" in l] or [r.stderr[-300:]]
            yasa["H2"].append("sınav derlenmedi: " + " | ".join(h[-200:] for h in hata[:3]))
            return 0
        k = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60)
    m = re.search(r"IDDIA (\d+) DUSEN (\d+)", k.stdout)
    if not m:
        yasa["H2"].append("sınav koşmadı: " + (k.stdout + k.stderr)[-300:])
        return 0
    for l in k.stdout.splitlines():
        if l.startswith("✕"):
            yasa["H2"].append(l[2:])
    if int(m.group(1)) < 50:
        yasa["V1"].append(f"yalnız {m.group(1)} iddia (≥ 50)")
    return int(m.group(1))


def cizim(yasa: dict[str, list[str]]) -> None:
    td = yorumsuz(oku(TUR_DURUMU, yasa))
    if 'static let suresiDoldu = "sk.train.durum.suresiDoldu"' not in td:
        yasa["H3"].append("`SKTrainDurumSozu.suresiDoldu` anahtarı `sk.train.durum.suresiDoldu` değil")
    if "case .suresiDoldu:      return (\"sk.train.durum.suresiDoldu\", \"—\")" not in td or 'case .bilinmeyen:       return ("", "—")' not in td:
        yasa["H3"].append("tur durumu `.suresiDoldu` anahtara bağlı «—» varsayılanıyla / `.bilinmeyen` «—» çizilmiyor")
    if "case .suresiDoldu: return AppLocale.t(SKTrainDurumSozu.suresiDoldu, value: \"—\")" not in td or 'case .bilinmeyen: return "—"' not in td:
        yasa["H3"].append("sefer durumu `.suresiDoldu` / `.bilinmeyen` sözü anahtara bağlı «—» değil")
    if "case .bitti, .void, .suresiDoldu, .bilinmeyen: return .rdlSoluk" not in td:
        yasa["H3"].append("sefer `.suresiDoldu` / `.bilinmeyen` rengi soluk değil")
    ks = yorumsuz(oku(KALIP_SW, yasa))
    if 'case .bilinmeyen:   SKYuzeyDurumu(metin: "—", renk: .rdlSoluk)' not in ks:
        yasa["H3"].append("kalıp kaydı `.bilinmeyen` açık seferde soluk «—» değil (iskeletin «oynanabilir ders yok» cümlesi yanlış)")
    # d1 D1: tanınmayan kalıpta START rolündeki her tuş kapalı (sunucuda oynanamaz sefer açılmaz).
    mk = yorumsuz(oku(MODELLER, yasa))
    if "var oynanirMi: Bool { self != .bilinmeyen }" not in mk:
        yasa["H3"].append("`SKTrainKalip.oynanirMi` yok")
    oy = yorumsuz(oku(TRAIN / "SKDersOynatici.swift", yasa))
    kart = yorumsuz(oku(TRAIN / "SKDersKarti.swift", yasa))
    kok = yorumsuz(oku(TRAIN / "SKTrainKoku.swift", yasa))
    # d2 (Onay 217): dört yerde söz «uygulamayı güncelle» (`SKTrainDurumSozu.guncelle`), tuş KAPALI.
    for ad, kosul in (
        ("oynatıcı START", "let oynanir = ders.kart.kalip.oynanirMi" in oy and "acik: oynanir && !kilitli && ertesiGun == nil," in oy
            and 'metin: oynanir ? AppLocale.t("sk.train.eylem.basla", value: "START") : SKTrainDurumSozu.guncelle,' in oy),
        ("oynatıcı yeni sefer", "acik: ertesiGun == nil && ders.kart.kalip.oynanirMi," in oy
            and "metin: !ders.kart.kalip.oynanirMi ? SKTrainDurumSozu.guncelle" in oy),
        ("ders kartı START", "if kart.kalip.oynanirMi {" in kart and "SKAksiyonTusu(etiket: SKTrainDurumSozu.guncelle, bicim: .birincil," in kart
            and "acik: false, basildi: ac)" in kart),
        ("Train kökü ders tuşu", "d.kalip.oynanirMi ? Self.tusMetni(d.oyuncuDurumu) : SKTrainDurumSozu.guncelle" in kok
            and "acik: d.kalip.oynanirMi) {" in kok),
    ):
        if not kosul:
            yasa["H3"].append(f"D1/d2 {ad}: tanınmayan kalıpta tuş kapalı + «güncelle» sözü değil")
    if 'static let guncelleAnahtari = "sk.train.kart.guncelle"' not in td or 'return m.isEmpty || m == guncelleAnahtari ? "—" : m' not in td:
        yasa["H3"].append("d2 «güncelle» sözü `sk.train.kart.guncelle` anahtarına bağlı değil ya da aynada yokken «—» değil")
    # d2: rozetli kartta tuş kendi satırında (rozet ile START aynı HStack'te değil).
    if not re.search(r"if let durum = durumRozeti \{\s*HStack\(spacing: normalizeWidth\(8\)\) \{\s*durum\s*Spacer\(minLength: 0\)\s*\}\s*\}", kart):
        yasa["H3"].append("d2 ders kartı rozeti tuşla aynı satırda (mini/393'te taşar)")
    # d1 D2: Train yön sayımları (SKTrainSinyalYonu · SKTrainDolumYonu) ikili okunmaz — üç hâl (tanınmayan «—», eylem kapalı).
    yon_dosyalar = [TRAIN / "SKDefter.swift", TRAIN / "Kalip/SKKalipSinyal.swift", TRAIN / "Kalip/SKKalipTpSlTur.swift",
                    UYG / "SK/Kabuk/SKSinyalSeridi.swift"]
    for d in yon_dosyalar:
        k = yorumsuz(oku(d, yasa))
        for m in re.finditer(r"\b(?:yon|y)\s*==\s*\.(?:long|alis)\s*\?", k):
            yasa["H3"].append(f"D2 {d.name}: ikili yön üçlüsü `{k[m.start():m.end() + 30].strip()}` — tanınmayan yön karşı tarafa düşer")
    sin = yorumsuz(oku(TRAIN / "Kalip/SKKalipSinyal.swift", yasa))
    if "acik: yon != .bilinmeyen && secili != nil" not in sin or 'case .bilinmeyen: return "—"' not in sin or "case .bilinmeyen: return nil" not in sin:
        yasa["H3"].append("D2 P02 giriş tuşu tanınmayan yönde «—» + KAPALI değil")
    tp = yorumsuz(oku(TRAIN / "Kalip/SKKalipTpSlTur.swift", yasa))
    if "g.flatMap { $0.yon == .bilinmeyen ? nil : $0.yon == .long }" not in tp or "guard let g, let iz = g.iz, g.yon != .bilinmeyen else { return nil }" not in tp:
        yasa["H3"].append("D2 P05 tanınmayan yönü «long» sayıyor")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    modeller = oku(MODELLER, yasa)
    ss = sayimlar(yasa)
    yapi(yasa, ss, modeller)
    n = davranis(yasa, ss, modeller) if modeller else 0
    cizim(yasa)
    if yasa["V1"]:
        print("⚪ sk_train_hosgoru ÖLÇÜLEMEDİ:\n  " + "\n  ".join(yasa["V1"]))
        return 2
    kirmizi = [f"{y}: {m}" for y in YASALAR for m in yasa[y]]
    if kirmizi:
        print("🔴 sk_train_hosgoru:\n  " + "\n  ".join(kirmizi[:40]))
        return 1
    print(f"✅ sk_train_hosgoru: H1 {len([x for x in ss if x['ad'] not in YEREL])} ağ sayımı hoşgörülü (yerel {len(YEREL)}) · H2 swiftc {n} iddia (tanınmayan → .bilinmeyen, sefer yanıtı düşmez) · H3 çizim")
    return 0


if __name__ == "__main__":
    sys.exit(main())
