#!/usr/bin/env python3
"""X300 KABUK + TRAIN ONARIMLARI (2026-11-15, TF 2017 son doğrulamanın kusurları) · mutasyon: x300_kabuk_train_mutasyon.py

Kaynak: `TF-2017-kanit/son-dogrulama-9497a97e/RAPOR.md` + brif `BRIF-ONARIM-TUR2-2017-2026-11-15.md` › «Ajan A».
Her kalem kendi harfiyle:

  Z  ZİL İLE ÇEKMECE AYNI SAYI (X300 · B62 yeniden açıldı) — okunmamış bildirim sayısını taşıyan HER rozet tek
     biçimleyiciden (`RozetSayisi.metin`) TEK tavanla (`RozetSayisi.bildirimTavani` = 9) yazar: üst çubuk zili
     (`SKUstBar.zilRozeti`), çekmecenin Pro › BİLDİRİMLER işareti (`PulseMark`, köprü `unreadNotices`), Classic
     avatar rozeti (`Avatar.badgeView`) ve profil satırı (`ProfileItem.badgeCount`). Kök 1: X261 zile 99, işarete 9
     tavanı verdi → 59 okunmamışta zil «59», çekmece «9+». Kök 2: sayı açılışta okunmuyordu (`SKUstBarKoprusu`
     açılış tazelemesi $ · gold · seri · H2O okuyor, zili okumuyordu) → taze açılışta rozet yok (`tr/59b` 21:39,
     `tr/34` 21:28). Kök 3: «tümünü oku» / «tümünü sil» sıfırı köprüye gitmiyordu → iki rozet ayrışıyordu; köprü artık
     `unreadNotificationCount.didSet`te, kodda başka `setUnreadNotices(` çağrısı yok. Aynı rol: hiçbir yerde
     `PulseMark(count: min(` (59'a «9» der) yok.
  L  LİSANS ETİKETİ BÖLÜNMEZ (X301 · B35 kalanı, `tr/39`) — lisans sayfasında sürüm / lisans / tür etiketleri
     (`.s`, `.t`) `white-space:nowrap`: WebKit «Apache-2.0»yı tirede kırıyordu («Apache-» / «2.0 SPM»). Etiket bütün
     olarak alt satıra iner; uzun ad (`.ad`) kelime sınırından kırılır (`word-break:break-word` aynen). Üreteç
     (`tools/lisans/uret.py`) ve gemideki `lisanslar.html` aynı kuralı taşır; her satırın (`<summary>`) etiketleri
     yalnız bu üç sınıftan (sınıfsız etiket yok — bütün satırlar aynı kural).
  P  TRAIN P07 TUR AÇILIŞI BAĞLANIYOR, ÇEVRİMDIŞI DEĞİL (X302, `tr/69` k-05 k-06) — kök: `SKKalipLikidite` önizlemenin
     ilk cevabından önce `onizleme == nil` ile «defter yok»u ayırmıyordu → üç sütun (`SKDefterMerdiveni`) ve kilit
     sebebi ilk ≈ 1–2 sn «ÇEVRİMDIŞI». Şimdi: tahmin aşamasında `onizleme == nil && defterDurumu == nil` = bağlanıyor
     → sütunlar ve sebep `sk.rozet.baglaniyor` (PİYASALAR rozetinin onaylı sözü, soluk; yeni söz yok); ilk cevap
     PİYASALAR'ın bağlanma sınırı `SKTerminalTazelik.baglanmaMs` içinde gelmezse ya da istek atılamıyorsa
     `defterDurumu = .cevrimdisi` → OFFLINE (dürüst). Cevap defter vermezse / hata → OFFLINE aynen (KARAR 97).
     Saf kural `SKP07Saf.bekleme(…, baglaniyor:)` swiftc ile 6 vakada koşar. Aynı rol: defter sütunu yalnız P07'de.
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, çıpalar bulunur; değilse ⚪ (çıkış 2).

Kök: `SK_X300_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X300_KOK") or Path(__file__).resolve().parents[2])
CH = KOK / "CryptoHighway"
PULSE = "CryptoHighway/NewComponents/Common/PulseMark.swift"
UST = "CryptoHighway/SK/Kabuk/SKUstBar.swift"
UVM = "CryptoHighway/ViewModel/UserViewModel.swift"
AVA = "CryptoHighway/Components/Common/Avatar.swift"
PIT = "CryptoHighway/Components/Profile/ProfileItem.swift"
CIC = "CryptoHighway/SK/Kabuk/SKCekmeceIcerigi.swift"
KAL = "CryptoHighway/SK/Train/Kalip/SKKalipLikidite.swift"
PAR = "CryptoHighway/SK/Train/SKP07Parcalari.swift"
ENS = "CryptoHighway/Localization/en.lproj/Localizable.strings"
TRS = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
URET = "tools/lisans/uret.py"
HTML = "CryptoHighway/Resources/Lisanslar/lisanslar.html"

YASALAR = ["Z", "L", "P", "V1"]
TAVAN = "tavan: RozetSayisi.bildirimTavani"


def oku(yasa: dict, yol: str) -> str:
    p = KOK / yol
    try:
        return p.read_text(encoding="utf-8")
    except OSError:
        yasa["V1"].append(f"{yol} okunamadı")
        return ""


def govde(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i + len(imza) - 1)
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j:k + 1]
    return None


def zil(yasa: dict) -> None:
    z = yasa["Z"]
    pm = oku(yasa, PULSE)
    if pm:
        if not re.search(r"static let bildirimTavani = 9\b", pm):
            z.append("`RozetSayisi.bildirimTavani` 9 değil (B62: 9'dan büyükse «9+»)")
        if f"Text(verbatim: RozetSayisi.metin(count, {TAVAN}))" not in pm:
            z.append("PulseMark (çekmece işareti) sayıyı `bildirimTavani` ile yazmıyor")
    ub = oku(yasa, UST)
    if ub:
        rz = govde(ub, "private var zilRozeti: some View {")
        if rz is None:
            yasa["V1"].append("SKUstBar.zilRozeti bulunamadı")
        elif f"Text(verbatim: RozetSayisi.metin(depo.ozet.okunmamis, {TAVAN}))" not in rz:
            z.append("zil sayısı çekmeceyle aynı tavanla (`bildirimTavani`) yazılmıyor — 59'da «59» ile «9+» ayrışır")
        ac = govde(ub, "if SKUstBarDeposu.ortak.acilistaTazelenir() {")
        if ac is None:
            yasa["V1"].append("SKUstBarKoprusu açılış tazelemesi bulunamadı")
        elif "userVM.getUnreadNotificationCount()" not in ac:
            z.append("açılış tazelemesi okunmamış sayısını okumuyor — taze açılışta zil rozetsiz (`tr/59b`)")
    uv = oku(yasa, UVM)
    if uv:
        if not re.search(r"@Published var unreadNotificationCount: Int = 0 \{\s*didSet \{ PulseLedger\.shared\."
                         r"setUnreadNotices\(unreadNotificationCount\) \}", uv):
            z.append("köprü `unreadNotificationCount.didSet`te değil — sıfırlama çekmeceye gitmez")
    toplam = 0
    for p in sorted(CH.rglob("*.swift")):
        t = p.read_text(encoding="utf-8", errors="ignore")
        toplam += t.count("setUnreadNotices(")
        for n, s in enumerate(t.splitlines(), 1):
            if re.search(r"PulseMark\(count:\s*min\(", s):
                z.append(f"{p.relative_to(KOK)}:{n} PulseMark'a kırpılmış sayı (59'a «9» der)")
            if re.search(r'Text\("\\\((userVM\.)?unreadNotificationCount\)"\)|Text\("\\\(badgeCount\)"\)', s):
                z.append(f"{p.relative_to(KOK)}:{n} bildirim rozeti tavansız ham sayı (aynı rol)")
    if toplam != 2:   # tanım (PulseLedger) + didSet
        z.append(f"`setUnreadNotices(` {toplam} yerde (beklenen 2: tanım + didSet) — köprü tek yerden değil")
    for yol, cagri in ((AVA, "RozetSayisi.metin(userVM.unreadNotificationCount, " + TAVAN + ")"),
                       (PIT, "RozetSayisi.metin(badgeCount, " + TAVAN + ")")):
        t = oku(yasa, yol)
        if t and cagri not in t:
            z.append(f"{yol}: bildirim rozeti `bildirimTavani` ile yazılmıyor (aynı rol)")
    ci = oku(yasa, CIC)
    if ci and "case .yol(.notifications):  return .anahtar(.unreadNotices)" not in ci:
        z.append("çekmecenin BİLDİRİMLER satırı okunmamış köprüsünü okumuyor")


def lisans(yasa: dict) -> None:
    l = yasa["L"]
    kural = ".s,.t{color:var(--soluk);margin-left:6px;font-size:12px;white-space:nowrap}"
    for yol in (URET, HTML):
        t = oku(yasa, yol)
        if t and kural not in t:
            l.append(f"{yol}: `.s,.t` etiketleri bölünebilir (`white-space:nowrap` yok) — «Apache-» / «2.0» kırılır")
    t = oku(yasa, HTML)
    if t:
        if ".ad{font-weight:600;word-break:break-word}" not in t:
            l.append("uzun ad kelime sınırından kırılmıyor (`.ad` `word-break:break-word`)")
        ozet = re.findall(r"<summary>(.*?)</summary>", t)
        if not ozet:
            yasa["V1"].append("lisanslar.html'de satır (<summary>) yok")
        yabanci = sorted({c for s in ozet for c in re.findall(r'<span(?: class="([^"]*)")?>', s)} - {"ad", "s", "t"})
        if yabanci:
            l.append(f"lisans satırında bu kuralın dışında etiket: {yabanci}")


PROBE = """
func bak(_ ad: String, _ ok: Bool) { print(ok ? "OK \\(ad)" : "FAIL \\(ad)") }
let S = ["A", "B", "C"]; let M = [0.01, 0.1]; let tam = ["A": 0.01, "B": 0.1, "C": 0.01]
bak("baglaniyor defter yok", SKP07Saf.bekleme(sira: S, tahminler: [:], defterVar: [], merdiven: M, baglaniyor: true) == .baglaniyor)
bak("baglaniyor bir defter eksik", SKP07Saf.bekleme(sira: S, tahminler: tam, defterVar: ["A", "B"], merdiven: M, baglaniyor: true) == .baglaniyor)
bak("sure doldu defter yok OFFLINE", SKP07Saf.bekleme(sira: S, tahminler: [:], defterVar: [], merdiven: M, baglaniyor: false) == .cevrimdisi)
bak("varsayilan OFFLINE", SKP07Saf.bekleme(sira: S, tahminler: [:], defterVar: [], merdiven: M) == .cevrimdisi)
bak("baglaniyor ama defterler var eksik tahmin", SKP07Saf.bekleme(sira: S, tahminler: [:], defterVar: Set(S), merdiven: M, baglaniyor: true) == .eksikTahmin)
bak("bos sira OFFLINE", SKP07Saf.bekleme(sira: [], tahminler: [:], defterVar: [], merdiven: M, baglaniyor: true) == .cevrimdisi)
"""


def p07(yasa: dict) -> None:
    p = yasa["P"]
    par, kal = oku(yasa, PAR), oku(yasa, KAL)
    if not par or not kal:
        return
    m = re.search(r"// P07-SAF:BAS\n(.*?)// P07-SAF:SON", par, re.S)
    if not m:
        yasa["V1"].append("P07-SAF kesiti bulunamadı")
    else:
        with tempfile.TemporaryDirectory(prefix="x300-p07-") as t:
            src = Path(t) / "main.swift"
            src.write_text("import Foundation\n" + m.group(1) + PROBE, encoding="utf-8")
            env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
            try:
                d = subprocess.run(["xcrun", "swiftc", str(src), "-o", str(Path(t) / "p")], env=env,
                                   capture_output=True, text=True, timeout=300)
                if d.returncode != 0:
                    yasa["V1"].append("P07-SAF swiftc derlenmedi: " + d.stderr.strip().splitlines()[-1][:200]
                                      if d.stderr.strip() else "P07-SAF swiftc derlenmedi")
                else:
                    k = subprocess.run([str(Path(t) / "p")], capture_output=True, text=True, timeout=60)
                    satir = k.stdout.splitlines()
                    if len([x for x in satir if x.startswith("OK ")]) != 6:
                        p.extend(f"saf kural: {x}" for x in satir if not x.startswith("OK ")) or p.append("saf kural koşmadı")
            except (FileNotFoundError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşulamadı: {e}")
    if "        case baglaniyor\n" not in par:
        p.append("`SKP07Saf.Bekleme.baglaniyor` yok")
    if ("        if baglaniyor && !sira.isEmpty && sira.contains(where: { !defterVar.contains($0) }) { return .baglaniyor }\n"
            "        if sira.isEmpty || sira.contains(where: { !defterVar.contains($0) }) { return .cevrimdisi }") not in par:
        p.append("bekleme: bağlanıyor kuralı OFFLINE kuralının hemen önünde değil")
    if ("if noktalar == nil && baglaniyor {\n                    Text(verbatim: AppLocale.t(\"sk.rozet.baglaniyor\", value: \"CONNECTING\"))\n"
            "                        .rdlYazi(.rozet).foregroundStyle(Color.rdlSoluk)") not in par:
        p.append("merdiven bağlanırken BAĞLANIYOR (soluk, `sk.rozet.baglaniyor`) demiyor")
    if "} : nil, baglaniyor: baglaniyor)" not in par:
        p.append("tahmin sütunu bağlanma hâlini merdivene geçirmiyor")
    if "let baglaniyor = tahminAsamasi && onizleme == nil && defterDurumu == nil\n" not in kal:
        p.append("kalıp bağlanma hâlini ilk önizleme cevabından türetmiyor")
    if "merdiven: g.merdiven,\n                                       baglaniyor: baglaniyor)" not in kal:
        p.append("kilit kapısı bağlanma hâlini almıyor")
    if "acik: tahminAsamasi && !mesgul, baglaniyor: baglaniyor) { b in" not in kal:
        p.append("sütunlar bağlanma hâlini almıyor")
    if ': bekleme == .baglaniyor ? AppLocale.t("sk.rozet.baglaniyor", value: "CONNECTING") : nil,' not in kal:
        p.append("kilit sebebi bağlanırken BAĞLANIYOR demiyor")
    if not re.search(r"let baglanmaSiniri = Task \{ @MainActor in\s*try\? await Task\.sleep\(for: \.milliseconds\("
                     r"SKTerminalTazelik\.baglanmaMs\)\)\s*if !Task\.isCancelled, defterDurumu == nil \{ defterDurumu = "
                     r"\.cevrimdisi \}\s*\}\s*defer \{ baglanmaSiniri\.cancel\(\) \}", kal):
        p.append("bağlanma sınırı yok — ilk cevap hiç gelmezse BAĞLANIYOR'da asılı kalır")
    if not re.search(r"guard baglam\.sefer\.durum == \.acik, SKTrainServisi\.istenebilir else \{\s*"
                     r"if defterDurumu == nil \{ defterDurumu = \.cevrimdisi \}\s*return\s*\}", kal):
        p.append("istek atılamıyorken defter OFFLINE'a düşmüyor")
    for yol in (ENS, TRS):
        t = oku(yasa, yol)
        if t and not re.search(r'^"sk\.rozet\.baglaniyor" = "[^"]+";', t, re.M):
            p.append(f"{yol}: `sk.rozet.baglaniyor` yok (onaylı söz)")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    zil(yasa)
    lisans(yasa)
    p07(yasa)

    print("X300 KABUK + TRAIN ONARIMLARI")
    for k in YASALAR:
        print(f"  {'✅' if not yasa[k] else ('⚪' if k == 'V1' else '🔴')} {k}")
        for b in yasa[k]:
            print(f"      · {b}")
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ — yeşil sayılmaz")
        return 2
    if any(yasa[k] for k in YASALAR):
        print("🔴 KIRMIZI")
        return 1
    print("✅ yeşil · zil ile çekmece aynı sayı, 9'dan büyükse «9+»; sayı açılışta okunur, köprü tek yerden · lisans etiketi bölünmez · P07 tur açılışı BAĞLANIYOR, süre dolarsa ÇEVRİMDIŞI")
    return 0


if __name__ == "__main__":
    sys.exit(main())
