#!/usr/bin/env python3
"""SİNYAL ŞERİDİ NÖBETİ — R3 I8 · Brif 550 (orkestra 938ef051, 2026-10-31) · DERSLER KARAR 144

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Açık P02 teklifi varken SK kabuğunun her dünyasında şerit (amber «SIGNAL · LONG/SHORT» + `m:ss left`, kalan
 yukarı yuvarlanır, dokun → P02 oynatıcısı; ses yok). Ölçüm (R3-PLAN (e) adım 1): `HomeDto.nabiz.acikSinyal`
 yalnız SAYI — yön ve kalan `GET /sinyaller`den; o uç teklifi "görüldü" damgalar (kaçırma → HATA), bu yüzden
 sorulma kapısı davranışın parçasıdır. Bu nöbet DAVRANIŞLA kanıtlar (alt dize değil): saf katman
 `SKSinyalSeridiSunum` swiftc'de derlenir, Server biçimli fikstür çözülür, çıktı elle yazılmış beklenenle
 birebir (emsal `sk_son_sefer_537_guard`).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D1 ÇÖZME — probe derlenir; fikstür + EN/TR `Localizable.strings` okunur.
  D2 ÇIKTI — `secilen` (ilk biten · eşitlikte sunucu sırası · biten atlanır) · `kalan` (yukarı yuvarlama, ≤ 0 → yok)
     · `gorunur` (teklif · pencere · o dersin oynatıcısı önde değil) · `metin` EN+TR · `sorulur` (nabız 0 → sorulmaz)
     · dokunma hedefi ≥ 44 pt — beklenenle birebir.
  F1 FİKSTÜR/SERVER — Server'a çivili: `SinyalDtoSemasi` `dersId` + `yon` LONG/SHORT · `AcikSinyalDtoSemasi.kalanMs` ·
     `HomeDto.nabiz.acikSinyal` · `acikSinyaller` görüldü damgası (kapının sebebi); fikstürün `sinyaller` anahtarları
     Server'ınki; kapsam: dört küme dolu, metinde EN+TR × LONG+SHORT + biten.
  K  KAPI — (a) saf blok SwiftUI/UIKit/saat okumaz · (b) `SKSinyalSeridi(` uygulamada TEK çağrı: `SKKabuk.swift` ›
     `SKCamCubuk`, `SKRaySatiri`nın ALTINDA (üst bar altı; kök `SKKokKabuk` 0 — kökte ilk ek görünüm 550 ölçümünde
     güncellenmedi) · (c) dokunuş `ac(_:)` tam satır çapalı (Train dünyası → tepede aynı oynatıcı yoksa
     `pushSkTrainDers`) · (d) TEK DEPO + TEK UÇUŞ: `SKSinyalSeridiDeposu` tek örnek (`ortak`), şerit onu gözler,
     `oku()` süren uçuşa katılır; `birOkuma` çapalı (aktif değilse okumaz → kapı → `/sinyaller` → teklif →
     pencere sonu tek görev); `/home` · `/sinyaller` · uyku birer kez, döngü/zamanlayıcı yok, ses/haptik yok ·
     (e) kap HER ZAMAN var (`Color.clear.frame(height: 0)`; boş `Group`ta `.task` koşmaz — 550 ölçümü) ·
     (d1) K2 şerit kart değil rozet satırı (`SKYuzeyKarti` 0, `cardStyle`); d2 K9 dokunma alanı şeridin kendi bölgesi (üst = alt `dikeyPay`, görünen + 2·pay ≥ 44), komşuya taşmaz ·
     K7 `teklif`/`okundu` yalnız `yaz` eşitlik kapısında atanır · K8 pencere sonu okuması düşerse bir kez yeniden.
     D2'ye d1/d2 ekleri: `dikeyPay` (görünen + 2·pay ≥ 44, en az 4) · `ayni` (ders + yön, bitiş farkı < 1 sn).
  V1 VAKUM — kaynaklar okunur, kesimler bulunur, Server kökü çözülür; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_sinyal_seridi_550_guard.py · Mutasyon: `sk_sinyal_seridi_550_mutasyon.py` (nöbet değildir).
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

BURASI = Path(__file__).resolve().parent
sys.path.insert(0, str(BURASI.parent / "ortak"))
sys.path.insert(0, str(BURASI))
from sunucu_kok import ortak_kok  # noqa: E402
from sk_defter_sunum_534_guard import blok, maske  # noqa: E402  (dize/yorum duyarlı Swift kesici)

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
KABUK = UYG / "SK" / "Kabuk"
SERIT = KABUK / "SKSinyalSeridi.swift"
KOKU = KABUK / "SKKokKabuk.swift"
CUBUK = KABUK / "SKKabuk.swift"
MODEL = UYG / "SK" / "Train" / "SKTrainModelleri.swift"
ISTEMCI = UYG / "SK/Servis/SKM3Istemci.swift"
STRINGS = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
PROBE = BURASI / "sk_sinyal_seridi_550_probe.swift"
FIKSTUR = next(p for p in (KOK / "tools/numbers/sk_sinyal_seridi_550_fikstur.json", BURASI / "sk_sinyal_seridi_550_fikstur.json") if p.is_file())
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
KESIM = [(SERIT, "enum SKSinyalSeridiSunum"),
         # I-P09c: ağ sayımları `SKHosgoruluSayim`ı benimser — protokol ve çözücüsü kesimle gelir.
         (MODEL, "protocol SKHosgoruluSayim"), (MODEL, "extension SKHosgoruluSayim"), (MODEL, "enum SKTrainSinyalYonu")]
SRV_SEMA = "src/features/sk-train/train.schema.ts"
SRV_SINYAL = "src/features/sk-train/sinyal.service.ts"
YASALAR = ("D1", "D2", "F1", "K", "V1")
ANAHTARLAR = ("sk.train.p02.serit.rozet", "sk.train.p02.serit.kalan", "sk.terminal.long", "sk.terminal.short")

# K (c): şeridin dokunuş yolu — tam satır (strip) çapaları, sırayla. Düğmenin his kararı ayrı (DUGME_SATIRLARI).
DUGME_SATIRLARI = [
    "return Button {",
    "if dunya == .train { hapticFeedback(style: .light) }",
    "ac(t.dersId)",
]
GIT_SATIRLARI = [
    "private func ac(_ dersId: String) {",
    "if dunya != .train { sekmeSec(.train) }",
    "if case .skTrainDers(let id)? = router.streakPath.last, id == dersId { return }",
    "router.pushSkTrainDers(id: dersId)",
]
# K (d): tek uçuş + bir okuma — tam satır çapaları, sırayla.
UCUS_SATIRLARI = [
    "func oku() async -> Bool {",
    "if let u = ucus {",
    "return await u.value",
    "let u = Task { await birOkuma() }",
    "ucus = u",
    "let sonuc = await u.value",
    "ucus = nil",
    "return sonuc",
]
OKU_SATIRLARI = [
    "guard UIApplication.shared.applicationState == .active else { return true }",
    "guard FeatureGate.trainSurfaceEnabled, SKTrainServisi.istenebilir else {",
    "guard let home = try? await SKTrainServisi.ortak.home() else { return false }",
    "guard SKSinyalSeridiSunum.sorulur(acikSinyal: home.nabiz.acikSinyal) else {",
    "guard let liste = try? await SKTrainServisi.ortak.sinyaller() else { return false }",
    "let secilen = SKSinyalSeridiSunum.secilen(liste.map {",
    "yaz(secilen, an: an)",
    "pencereSonu?.cancel()",
    "guard let s = secilen else { return true }",
    "pencereSonu = Task { [weak self] in",
    "try? await Task.sleep(for: .milliseconds(s.kalanMs + 500))",
    "if await self.oku() { return }",
    "try? await Task.sleep(for: Self.yenidenDeneme)",
    "await self.oku()",
]
# K7: yeniden atama kapısı — `teklif`/`okundu` yalnız burada yazılır.
YAZ_SATIRLARI = [
    "private func yaz(_ yeni: SKSinyalSeridiSunum.Teklif?, an: Date) {",
    "guard !SKSinyalSeridiSunum.ayni(teklif, okundu: okundu, yeni, okundu: an) else { return }",
    "okundu = an",
    "teklif = yeni",
]
# K2 + K9 (d2): görünür ince satır; dokunma alanı şeridin KENDİ bölgesi (görünen + üst/alt eşit pay), komşuya taşmaz.
INCE_SATIRLAR = [
    "let pay = SKSinyalSeridiSunum.dikeyPay(gorunur: gorunurBoy)",
    ".cardStyle(accent: .rdlVurgu)",
    ".onGeometryChange(for: Double.self) { Double($0.size.height) } action: { gorunurBoy = $0 }",
    ".padding(.vertical, pay)",
    ".contentShape(Rectangle())",
]


def oku(p: Path) -> str:
    return p.read_text(encoding="utf-8") if p.is_file() else ""


def sirali_satirlar(govde: str, beklenen: list[str]) -> str | None:
    kod = [s.strip() for s in govde.splitlines()]
    mk = [s.strip() for s in maske(govde).splitlines()]
    i = 0
    for b in beklenen:
        while i < len(kod) and not (kod[i] == b and mk[i]):
            i += 1
        if i == len(kod):
            return b
        i += 1
    return None


def kesim_dosyasi(yasa: dict[str, list[str]]) -> str | None:
    parcalar = ["import Foundation\n"]
    for yol, imza in KESIM:
        b = blok(oku(yol), imza)
        if not b:
            yasa["V1"].append(f"kesim yok: `{imza}` ({yol.name})")
            return None
        parcalar.append(b)
    # `SKM3Bicim.sure` — Train'in gerçek geri sayım biçimi; enum'un ötekileri `SKParaDili`/`SKSayi` ister, yalnız bu işlev kesilir.
    sure = blok(oku(ISTEMCI), "    static func sure(")
    if not sure:
        yasa["V1"].append("kesim yok: `SKM3Bicim.sure` (SKM3Istemci.swift)")
        return None
    parcalar.append("enum SKM3Bicim {\n" + sure + "\n}")
    return "\n\n".join(parcalar) + "\n"


def probe(yasa: dict[str, list[str]]) -> None:
    kesim = kesim_dosyasi(yasa)
    if kesim is None:
        return
    if not PROBE.is_file():
        yasa["V1"].append(f"kaynak yok: {PROBE}")
        return
    ozet = hashlib.sha256(kesim.encode())
    ozet.update(PROBE.read_bytes())
    onbellek = Path(tempfile.gettempdir()) / f"sk-sinyal-seridi-550-{ozet.hexdigest()[:16]}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory(prefix="sk-sinyal-seridi-550-") as d:
            kes = Path(d) / "kesim.swift"
            kes.write_text(kesim, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(kes), str(PROBE), "-o", str(cikti)],
                                       capture_output=True, text=True, env=dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR), timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return
            if derle.returncode != 0:
                hata = [l for l in derle.stderr.splitlines() if "error:" in l] or derle.stderr.strip().splitlines() or ["?"]
                yasa["D1"].append(f"probe derlenmedi: {hata[0][-220:]}")
                return
            cikti.replace(onbellek)
    kos = subprocess.run([str(onbellek), str(FIKSTUR), str(STRINGS["en"]), str(STRINGS["tr"])], capture_output=True, text=True, timeout=120)
    for l in kos.stdout.splitlines():
        mm = re.match(r"\s*(D\d) (.*)", l)
        if mm and mm.group(1) in yasa:
            yasa[mm.group(1)].append(mm.group(2))
    if kos.returncode != 0 and not (yasa["D1"] or yasa["D2"]):
        yasa["D1"].append(f"probe çöktü (çıkış {kos.returncode}): {kos.stderr.strip()[-200:]}")
    elif kos.returncode == 0 and "PROBE ✅" not in kos.stdout:
        yasa["V1"].append("probe hüküm satırı yok")


def fikstur(yasa: dict[str, list[str]], sunucu: Path) -> None:
    sema, sinyal = oku(sunucu / SRV_SEMA), oku(sunucu / SRV_SINYAL)
    if not (sema and sinyal):
        yasa["V1"].append(f"Server kaynağı okunamadı ({sunucu})")
        return
    m = re.search(r"export const SinyalDtoSemasi = z\s*\.object\(\{(.*?)\}\)", sema, re.S)
    a = re.search(r"export const AcikSinyalDtoSemasi = z\s*\.object\(\{(.*?)\n  \}\)", sinyal, re.S)
    if not m or not a:
        yasa["V1"].append("Server `SinyalDtoSemasi` / `AcikSinyalDtoSemasi` bulunamadı")
        return
    sinyal_anahtar = set(re.findall(r"^\s*(\w+):", m.group(1), re.M))
    acik_anahtar = set(re.findall(r"^\s*(\w+):", a.group(1), re.M))
    if not {"dersId", "yon"} <= sinyal_anahtar or "yon: z.enum(['LONG', 'SHORT'])" not in m.group(1):
        yasa["F1"].append("Server `SinyalDtoSemasi` `dersId`/`yon` LONG·SHORT değişti — şerit yeniden eşlenmeli")
    if "kalanMs: z.number().int().min(0)" not in a.group(1):
        yasa["F1"].append("Server `AcikSinyalDtoSemasi.kalanMs` değişti — şeridin kalan süresi sunucu sayısı olmalı")
    if not re.search(r"nabiz: z\.object\(\{ bekleyenKarne: z\.number\(\)\.int\(\)\.min\(0\), acikSinyal: z\.number\(\)\.int\(\)\.min\(0\) \}\)", sema):
        yasa["F1"].append("Server `HomeDto.nabiz.acikSinyal` değişti — şeridin sorulma kapısı")
    if "jsonb_set(\"kararJson\", '{gorulduMs}'" not in sinyal:
        yasa["F1"].append("Server `acikSinyaller` görüldü damgası değişti — kapının sebebi yeniden ölçülmeli")
    try:
        f = json.loads(FIKSTUR.read_text(encoding="utf-8"))
    except (OSError, ValueError) as e:
        yasa["V1"].append(f"fikstür okunamadı: {e}")
        return
    for o in f.get("secim", []):
        for s in o["sinyaller"]:
            if not set(s) <= acik_anahtar:
                yasa["F1"].append(f"secim {o['ad']}: anahtar {sorted(set(s) - acik_anahtar)} Server `AcikSinyalDtoSemasi`nda yok")
            if not set(s["sinyal"]) <= sinyal_anahtar:
                yasa["F1"].append(f"secim {o['ad']}: sinyal anahtarı {sorted(set(s['sinyal']) - sinyal_anahtar)} Server'da yok")
            if s["sinyal"].get("yon") not in ("LONG", "SHORT"):
                yasa["F1"].append(f"secim {o['ad']}: yon {s['sinyal'].get('yon')} (LONG/SHORT değil)")
    for k, en_az in (("secim", 5), ("kalan", 8), ("gorunur", 5), ("metin", 4), ("sorulur", 2), ("pay", 4), ("ayni", 6)):
        if len(f.get(k, [])) < en_az:
            yasa["F1"].append(f"kapsam: `{k}` {len(f.get(k, []))} örnek (< {en_az})")
    metin = f.get("metin", [])
    for dil in ("en", "tr"):
        for yon in ("LONG", "SHORT"):
            if not any(o["dil"] == dil and o["teklif"]["yon"] == yon and o["rozet"] for o in metin):
                yasa["F1"].append(f"kapsam: metin {dil} × {yon} yok")
    if not any(o["rozet"] is None for o in metin):
        yasa["F1"].append("kapsam: biten pencere metni (yok) örneği yok")
    if not any(o["ondekiDers"] and o["teklif"] and o["ondekiDers"] == o["teklif"]["dersId"] for o in f.get("gorunur", [])):
        yasa["F1"].append("kapsam: oynatıcı önde (pilot kare 3) örneği yok")
    if not any(o["beklenen"] is None and o["saniye"] <= 0 for o in f.get("kalan", [])):
        yasa["F1"].append("kapsam: kalan ≤ 0 örneği yok")


def kapi(yasa: dict[str, list[str]]) -> None:
    serit, koku, cubuk = oku(SERIT), oku(KOKU), oku(CUBUK)
    if not (serit and koku and cubuk):
        yasa["V1"].append("SKSinyalSeridi / SKKokKabuk / SKKabuk okunamadı")
        return
    ms = maske(serit)
    # (a) saf blok
    saf = blok(serit, "enum SKSinyalSeridiSunum") or ""
    for yasak in ("Color", "View", "AppLocale", "normalize", "UIApplication", "Date()", "SKTrainServisi", "Font"):
        if re.search(r"(?<![\w.])" + re.escape(yasak) + (r"(?!\w)" if yasak[-1].isalnum() else ""), maske(saf)):
            yasa["K"].append(f"saf blok `{yasak}` okuyor (yalnız Foundation; saat/servis/arayüz yok)")
    # (b) tek bağlama: SKCamCubuk, ray altında; kökte yok
    cagri = [p.name for p in sorted(UYG.rglob("*.swift")) if p != SERIT for _ in range(maske(oku(p)).count("SKSinyalSeridi("))]
    if cagri != ["SKKabuk.swift"]:
        yasa["K"].append(f"`SKSinyalSeridi(` çağrıları {cagri} (yalnız SKKabuk.swift › SKCamCubuk'ta bir kez)")
    cam = blok(cubuk, "struct SKCamCubuk: View") or ""
    if sirali_satirlar(cam, ["SKUstBar(dunya: dunya).zIndex(1)", "SKRaySatiri(dunya: dunya, etkinCip: etkinCip)", "SKSinyalSeridi()"]):
        yasa["K"].append("SKCamCubuk: şerit `SKUstBar` + `SKRaySatiri`nın altında değil (üst bar altı)")
    if "SKSinyalSeridi" in maske(koku):
        yasa["K"].append("SKKokKabuk: şerit kökte (kökte ilk ek görünüm güncellenmedi — 550 ölçümü)")
    # (c) dokunuş yolu
    dugme = blok(serit, "    private func serit(") or ""
    eksik = sirali_satirlar(dugme, DUGME_SATIRLARI)
    if eksik:
        yasa["K"].append(f"şerit düğmesi tek his kararı yok ya da sırası bozuk: `{eksik}`")
    git = blok(serit, "    private func ac(")
    eksik = sirali_satirlar(git or "", GIT_SATIRLARI) if git else GIT_SATIRLARI[0]
    if eksik:
        yasa["K"].append(f"`ac(_:)` çapası yok ya da sırası bozuk: `{eksik}`")
    # (d) tek depo + tek uçuş
    if len(re.findall(r"SKSinyalSeridiDeposu\(\)", ms)) != 1 or "static let ortak = SKSinyalSeridiDeposu()" not in ms:
        yasa["K"].append("depo tek örnek değil (`static let ortak = SKSinyalSeridiDeposu()` tek kurulum)")
    if "@ObservedObject private var depo = SKSinyalSeridiDeposu.ortak" not in ms or len(re.findall(r"@State private var teklif", ms)):
        yasa["K"].append("şerit teklifi depodan okumuyor (düğüm `@State`i yok, `depo = SKSinyalSeridiDeposu.ortak`)")
    for ad, imza, satirlar in (("oku", "    func oku() async", UCUS_SATIRLARI), ("birOkuma", "    private func birOkuma() async", OKU_SATIRLARI),
                               ("yaz", "    private func yaz(", YAZ_SATIRLARI), ("serit", "    private func serit(", INCE_SATIRLAR)):
        g = blok(serit, imza)
        eksik = sirali_satirlar(g or "", satirlar) if g else satirlar[0]
        if eksik:
            yasa["K"].append(f"`{ad}()` çapası yok ya da sırası bozuk: `{eksik}`")
    for desen, sayi, ad in ((r"\.sinyaller\(\)", 1, "`/sinyaller` çağrısı"), (r"\.home\(\)", 1, "`/home` çağrısı"),
                            (r"\.task\(id: tetik\) \{ await depo\.oku\(\) \}", 1, "`.task(id: tetik) { await depo.oku() }`"),
                            (r"Task\.sleep\(", 2, "uyku (pencere sonu + bir yeniden deneme)"),
                            (r"(?<![\w.])(?<!var )(teklif|okundu) = ", 2, "`teklif`/`okundu` ataması (yalnız `yaz` kapısında)"),
                            (r"SKYuzeyKarti\(", 0, "yüzey kartı (şerit kart değil, rozet satırı — denetim K2)"),
                            (r"\.contentShape\(", 1, "dokunma şekli (tek; şeridin kendi bölgesi — K9)"),
                            (r"\.padding\(\.(top|bottom), ", 0, "tek yanlı dikey pay (üst = alt `dikeyPay` — K9)"),
                            (r"\bTimer\b|\bwhile\b|\brepeat\b|\.publish\(every", 0, "döngü/zamanlayıcı"),
                            (r"\bSFX\b|playEnhanced|AudioServices|sensoryFeedback", 0, "ses"),
                            (r"hapticFeedback\(|UIImpactFeedbackGenerator", 1, "haptik (tek: Train içi dokunuş `.light`)"),
                            (r"SKSinyalSeridiSunum\.gorunur\(", 1, "`gorunur(` kararı"), (r"SKSinyalSeridiSunum\.metin\(", 1, "`metin(`"),
                            (r"CountdownSchedule\(deadline:", 1, "geri sayım takvimi")):
        n = len(re.findall(desen, ms))
        if n != sayi:
            yasa["K"].append(f"SKSinyalSeridi: {ad} {n} kez ({sayi} olmalı)")
    # (e) kap her zaman var
    govde = blok(serit, "    var body: some View") or ""
    if sirali_satirlar(govde, ["VStack(spacing: 0) {", "Color.clear.frame(height: 0)", "if let t = depo.teklif, let b = depo.bitis {"]):
        yasa["K"].append("şeridin kabı her zaman var değil (`VStack` + `Color.clear.frame(height: 0)` → `.task` koşmaz)")
    # katalog
    for d, p in STRINGS.items():
        s = oku(p)
        for k in ANAHTARLAR:
            if not re.search(r'^"' + re.escape(k) + r'" = ".+";$', s, re.M):
                yasa["K"].append(f"{d}: `{k}` katalogda yok")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    try:
        sunucu = ortak_kok("ev")
    except SystemExit:
        print("⚪ ÖLÇÜLEMEDİ — Server kökü çözülemedi")
        return 2
    probe(yasa)
    fikstur(yasa, sunucu)
    kapi(yasa)
    if yasa["V1"]:
        for s in yasa["V1"]:
            print(f"⚪ V1 {s}")
        print("⚪ ÖLÇÜLEMEDİ — sk_sinyal_seridi_550_guard")
        return 2
    kirmizi = [(y, s) for y in YASALAR for s in yasa[y]]
    if kirmizi:
        for y, s in kirmizi:
            print(f"🔴 {y} {s}")
        print(f"🔴 sk_sinyal_seridi_550_guard — {len(kirmizi)} ihlal")
        return 1
    f = json.loads(FIKSTUR.read_text(encoding="utf-8"))
    n = sum(len(f[k]) for k in ("secim", "kalan", "gorunur", "metin", "sorulur", "pay", "ayni"))
    print(f"✅ sk_sinyal_seridi_550_guard — {n} örnek · EN+TR · {len(DUGME_SATIRLARI) + len(GIT_SATIRLARI) + len(UCUS_SATIRLARI) + len(OKU_SATIRLARI) + len(YAZ_SATIRLARI) + len(INCE_SATIRLAR)} çapa (D1 D2 F1 K V1)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
