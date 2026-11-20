#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #432 karar A · P03 çağrı kartı: sayaç (`sonKararMs`) ≤ 0 olunca HEMEN GİR / BEKLE / GEÇ kapanır, yerlerinde
«pencere kapandı» satırı görünür.

Kök (isci-ios-4 ölçümü, sk-orkestra #432): kart sayacı sunucunun karar son anıdır (`sonKararMs`, Server
`kalip/cagri.ts` `kararVer`: `simdiMs >= dv.sonKararMs` → 409 WINDOW_CLOSED). Eski tasarım (530-d1) tuşları yerel
saatle kapatmıyordu: kart 0:00 derken tuşlar etkindi, oyuncu basana dek kapanış görünmüyordu.

  P1 BAYT — «pencere kapandı» sözü Server `train:hata.WINDOW_CLOSED`ın aynası (`sk.train.hata.WINDOW_CLOSED` EN + TR),
     `SKTrainHatasi.pencereKapali` bu anahtarı okur. iOS'ta söz uydurulmaz.
  P2 TEK KAPI — `SKKalipCagri.pencereKapandi(bitis:simdi:)`: `bitis` yoksa `false` (kapandı denmez), varsa
     `simdi >= bitis` (Server'la aynı karşılaştırma). D: swiftc ile kapının KENDİ gövdesi 7 vakada koşar.
  P3 BAĞ — `cagriSatirlari`: `bitis = Self.an(gorunur(t).sonKararMs)` (sayacın kaynağı) · `pencereKapali` = 409
     (`kapananTur`) ∨ `sayaciBitenTur` ∨ `Self.pencereKapandi(bitis: bitis, simdi: SKTrainZaman.simdi(Date()))` ·
     `if pencereKapali { «pencere kapandı» } else { üç tuş }` — üç `SKAksiyonTusu` yalnız `else` dalında.
  P4 UYANIŞ — `.task(id: tur|bitis)` → `pencereyiBekle`: kapı yine `pencereKapandi`, açılınca `sayaciBitenTur = tur`
     (sayaç 0'a indiği an gövde yeniden kurulur; saniyelik takvim yok). Sefer değişince `sayaciBitenTur = nil`.
  P5 409 — sunucunun 409'u aynı satırı açar (`if kararHatasi == .pencereKapali { kapananTur = t.id }`).
  P6 P16 (#433 rol kuralı) — `SKKalipItki` çağrı kartı aynı kapı (`SKKalipCagri.pencereKapandi`) + aynı bekleyici
     (`SKKalipCagri.pencereninKapanmasiniBekle`) → `sayaciBitenTur`; tuşlar yalnız `else`; kendi kapısı yok; 409 aynı satır.
  P7 P18 (#433 rol kuralı) — `SKKalipAkis` çağrı kartı aynı kapı + bekleyici → `sayaciBitenW`; sayaç `k.sonKararMs`.
  P8 ROZET (#435 rol kuralı · KARAR 10) — kart 0:00'da «pencere kapandı» derken rozet «karar bekleniyor» demez: P03 /
     P16 rozeti ve P18 `cagriKapandi` (rozet + defter satırı) tuş kapısıyla AYNI üç terimi okur (409 ∨ sayaç bitti ∨
     `pencereKapandi`, sayaç `sonKararMs`, saat `SKTrainZaman`); P03/P16 kapalıyken amber ● düşer (soluk WAITING), P18
     `rozetSozu` / `defterSozu` kapalı çağrıda «ÇAĞRI AÇIK» yerine soluk `sk.train.durum.bekliyor` (Server
     `train:durum.bekliyor`, EN «WAITING» · TR «BEKLİYOR» baytı).
  P9 YÖNERGE (#437 · karar A eşi) — pencere kapalıyken «Birini seç…» denmez: P16 `pencereKapali` = `canli` ∧ (409 ∨
     sayaç bitti ∨ `SKKalipCagri.pencereKapandi`) tek bağ, tuşlar ve `.talimat` alt sözü bu bağla gizlenir (öteki alt
     sözleri kalır); P18 `sk.train.p18.secTalimat` yalnız tuş kapısının `else` dalında; P03 çağrı kartında seçim yönergesi
     yok (`secTalimat` çizilmez — eklenirse kapıya bağlanmalı).
  V  VAKUM — okunamayan dosya = 🔴.

Koşum: python3 tools/numbers/x432_p03_pencere_guard.py · Mutasyon: `x432_p03_pencere_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X432_KOK") or Path(__file__).resolve().parents[2])
U = KOK / "CryptoHighway"
EN = U / "Localization/en.lproj/Localizable.strings"
TR = U / "Localization/tr.lproj/Localizable.strings"
KART = U / "SK/Train/Kalip/SKKalipCagri.swift"
SERVIS = U / "SK/Train/SKTrainServisi.swift"

# Server `src/content/sk/i18n/{en,tr}/train.json:67` `hata.WINDOW_CLOSED`.
# #433 rol kuralı: (ad, dosya, durum, tuş kapısı, tuş çağrısı, sayaç kaynağı, uyanış görevi, sıfırlama, 409 satırı)
KARDESLER = [
    ("P6", "SK/Train/Kalip/SKKalipItki.swift", "sayaciBitenTur: String?",
     "if pencereKapali {",
     "yolTuslari(t, canli: canli)", "let bitis = g.map { Date(timeIntervalSince1970: Double($0.sonKararMs) / 1000) }",
     "if canli, await SKKalipCagri.pencereninKapanmasiniBekle(bitis) { sayaciBitenTur = t.id }",
     "sayaciBitenTur = nil", "if kararHatasi == .pencereKapali { kapananTur = t.id }"),
    ("P7", "SK/Train/Kalip/SKKalipAkis.swift", "sayaciBitenW: Int?",
     "if kapananW == k.W || sayaciBitenW == k.W || SKKalipCagri.pencereKapandi(bitis: bitis, simdi: SKTrainZaman.simdi(Date())) {",
     "okumaTuslari(k)", "case .CAGRI: return k.sonKararMs.map { Date(timeIntervalSince1970: Double($0) / 1000) }",
     "if k.durum == .CAGRI, await SKKalipCagri.pencereninKapanmasiniBekle(bitis) { sayaciBitenW = k.W }",
     "sayaciBitenW = nil", "if kararHatasi == .pencereKapali { kapananW = k.W }"),
]
ANAHTAR = "sk.train.hata.WINDOW_CLOSED"
# #435 · Server `src/content/sk/i18n/{en,tr}/train.json:37` `durum.bekliyor`.
ROZET_ANAHTAR = "sk.train.durum.bekliyor"
ROZET_BAYT = ("WAITING", "BEKLİYOR")
P18_SUNUM = U / "SK/Train/SKP18Parcalari.swift"
# #437 · P16 tek bağ (tuşlar + yönerge).
P16_BAG = ("let pencereKapali = canli && (kapananTur == t.id || sayaciBitenTur == t.id\n"
           "                                      || SKKalipCagri.pencereKapandi(bitis: bitis, simdi: SKTrainZaman.simdi(Date())))\n")
# (ad, dosya, işlev imzası, işlevde şart olan parçalar) — tuş kapısının üç terimi rozette.
ROZETLER = [
    ("P8a P03", "SK/Train/Kalip/SKKalipCagri.swift", "private func rozet(_ t: SKTrainTurDTO?) -> SKRozet? {",
     ["let karar = SKP03Sunum.kararBekliyorMu(bekliyor: true, secim: gorunur(t).secim)\n            && !(kapananTur == t.id || sayaciBitenTur == t.id",
      "|| Self.pencereKapandi(bitis: Self.an(gorunur(t).sonKararMs), simdi: SKTrainZaman.simdi(Date())))", "nokta: karar)",
      "SKP03Sunum.bekliyorRolu(kararBekliyor: karar)"]),
    ("P8b P16", "SK/Train/Kalip/SKKalipItki.swift", "private func rozet(_ t: SKTrainTurDTO) -> SKRozet? {",
     ["let karar = g?.yol == nil\n            && !(kapananTur == t.id || sayaciBitenTur == t.id",
      "|| SKKalipCagri.pencereKapandi(bitis: g.map { Date(timeIntervalSince1970: Double($0.sonKararMs) / 1000) },",
      "simdi: SKTrainZaman.simdi(Date())))", "renk: karar ? .rdlAmber : .rdlSoluk, nokta: karar)"]),
    ("P8c P18", "SK/Train/Kalip/SKKalipAkis.swift", "private func cagriKapandi(_ k: SKTrainAkisEtkinKart) -> Bool {",
     ["k.durum == .CAGRI\n            && (kapananW == k.W || sayaciBitenW == k.W",
      "|| SKKalipCagri.pencereKapandi(bitis: k.sonKararMs.map { Date(timeIntervalSince1970: Double($0) / 1000) },",
      "simdi: SKTrainZaman.simdi(Date())))"]),
]
BAYT = ("The decision window has closed.", "Karar penceresi kapandı.")

KAPI_IMZA = "static func pencereKapandi(bitis: Date?, simdi: Date) -> Bool {"
BAG = "let pencereKapali = kapananTur == t.id || sayaciBitenTur == t.id\n            || Self.pencereKapandi(bitis: bitis, simdi: SKTrainZaman.simdi(Date()))\n"

# (bitis sn | None, simdi sn, beklenen kapalı)
VAKALAR = [(None, 1000.0, False), (None, 1e12, False), (1000.0, 999.999, False), (1000.0, 940.0, False),
           (1000.0, 1000.0, True), (1000.0, 1000.001, True), (1000.0, 1060.0, True)]


def strings(p: Path) -> dict[str, str]:
    return dict(re.findall(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', p.read_text(encoding="utf-8"), flags=re.M))


def govde(s: str, imza: str) -> str:
    i = s.find(imza)
    if i < 0:
        return ""
    j = s.find("{", i + len(imza) - 1)
    d = 0
    for k in range(j, len(s)):
        d += {"{": 1, "}": -1}.get(s[k], 0)
        if d == 0:
            return s[i:k + 1]
    return ""


def davranis(kapi: str, hata: list[str]) -> int:
    def d(x):
        return "nil" if x is None else f"Date(timeIntervalSince1970: {x!r})"
    satirlar = ",\n".join(f"    ({d(b)}, Date(timeIntervalSince1970: {s!r}), {'true' if e else 'false'})" for b, s, e in VAKALAR)
    ana = (f"import Foundation\nenum Kapi {{\n{kapi}\n}}\nlet vakalar: [(Date?, Date, Bool)] = [\n{satirlar}\n]\n"
           "var kotu = 0\nfor (i, v) in vakalar.enumerated() where Kapi.pencereKapandi(bitis: v.0, simdi: v.1) != v.2 {\n"
           "    print(\"vaka \\(i) beklenen \\(v.2)\"); kotu += 1\n}\nprint(\"KOTU \\(kotu)\")\nexit(kotu == 0 ? 0 : 1)\n")
    env = dict(os.environ, DEVELOPER_DIR=os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer"))
    with tempfile.TemporaryDirectory() as g:
        kaynak, ikili = Path(g) / "main.swift", Path(g) / "kapi"
        kaynak.write_text(ana, encoding="utf-8")
        try:
            c = subprocess.run(["xcrun", "swiftc", "-o", str(ikili), str(kaynak)], env=env,
                               capture_output=True, text=True, timeout=180)
            if c.returncode != 0:
                hata.append("D swiftc derlemedi: " + c.stderr.strip()[-300:])
                return 0
            k = subprocess.run([str(ikili)], capture_output=True, text=True, timeout=60)
            if k.returncode != 0:
                hata.append("D kapı yanlış karar verdi: " + k.stdout.strip().replace("\n", " · "))
                return 0
        except (OSError, subprocess.TimeoutExpired) as e:
            hata.append(f"D swiftc koşmadı: {e}")
            return 0
    return len(VAKALAR)


def main() -> int:
    hata: list[str] = []
    try:
        en, tr, k, sv = strings(EN), strings(TR), KART.read_text(encoding="utf-8"), SERVIS.read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 V okunamadı: {e}")
        return 1
    if len(en) < 1000 or len(tr) < 1000:
        hata.append(f"V strings az okundu (EN {len(en)} · TR {len(tr)})")

    # P1
    if en.get(ANAHTAR) != BAYT[0]:
        hata.append(f"P1 EN `{ANAHTAR}` = «{en.get(ANAHTAR)}» — Server baytı «{BAYT[0]}»")
    if tr.get(ANAHTAR) != BAYT[1]:
        hata.append(f"P1 TR `{ANAHTAR}` = «{tr.get(ANAHTAR)}» — Server baytı «{BAYT[1]}»")
    if f'case .pencereKapali: return ("{ANAHTAR}", "{BAYT[0]}")' not in sv:
        hata.append("P1 `SKTrainHatasi.pencereKapali` Server sözünün anahtarını okumuyor")

    # P2
    kapi = govde(k, KAPI_IMZA)
    vaka = 0
    if not kapi:
        hata.append("P2 tek kapı `pencereKapandi(bitis:simdi:)` yok")
    else:
        ic = kapi.split("{", 1)[1]
        if "guard let bitis else { return false }" not in ic or "return simdi >= bitis" not in ic:
            hata.append("P2 kapı Server kuralı değil (bitis yoksa false · simdi >= bitis)")
        if k.count("static func pencereKapandi(") != 1:
            hata.append("P2 kapı birden çok")
        vaka = davranis(kapi, hata)

    # P3
    cagri = govde(k, "private func cagriSatirlari(_ t: SKTrainTurDTO) -> some View {")
    if "let bitis = Self.an(gorunur(t).sonKararMs)\n" not in cagri:
        hata.append("P3 `bitis` sayacın kaynağı `sonKararMs`ten değil")
    if BAG not in cagri:
        hata.append("P3 `pencereKapali` 409 ∨ sayaç ∨ `pencereKapandi(…SKTrainZaman…)` değil")
    if "SKSayacTakvimi(CountdownSchedule(deadline: bitis))" not in cagri:
        hata.append("P3 sayaç `bitis`ten okumuyor")
    m = re.search(r"\n            if pencereKapali \{\s*SKYuzeyDurumu\(metin: SKTrainHatasi\.pencereKapali\.metin, renk: \.rdlSoluk\)\s*\} else \{", cagri)
    if not m:
        hata.append("P3 `if pencereKapali { «pencere kapandı» } else { tuşlar }` yok")
    else:
        once, sonra = cagri[:m.start()], cagri[m.end():]
        if "SKAksiyonTusu(" in once or sonra.count("SKAksiyonTusu(") != 3:
            hata.append("P3 üç tuş yalnız `else` dalında değil (tuş etkinliği sayaçtan bağımsız)")
    if k.count("SKTrainHatasi.pencereKapali.metin") != 1:
        hata.append("P3 «pencere kapandı» satırı tek yerde değil")

    # P4
    if '.task(id: "\\(t.id)|\\(bitis?.timeIntervalSince1970 ?? -1)") { await pencereyiBekle(t.id, bitis) }' not in cagri:
        hata.append("P4 sayaç anında uyanış (`.task` → `pencereyiBekle`) yok")
    bek = govde(k, "private func pencereyiBekle(_ tur: String, _ bitis: Date?) async {")
    if "if await Self.pencereninKapanmasiniBekle(bitis) { sayaciBitenTur = tur }" not in bek:
        hata.append("P4 `pencereyiBekle` ortak bekleyiciden `sayaciBitenTur` yazmıyor")
    # #433: ortak bekleyici (P03 · P16 · P18) kapıdan karar verir.
    ortak = govde(k, "static func pencereninKapanmasiniBekle(_ bitis: Date?) async -> Bool {")
    if "if pencereKapandi(bitis: bitis, simdi: simdi) { return true }" not in ortak \
            or "let simdi = SKTrainZaman.simdi(Date())" not in ortak or "Task.sleep" not in ortak \
            or "guard let bitis else { return false }" not in ortak:
        hata.append("P4 ortak bekleyici `pencereninKapanmasiniBekle` kapıdan (`pencereKapandi` · SKTrainZaman) karar vermiyor")
    if not re.search(r"\.onChange\(of: baglam\.sefer\.id\)\s*\{[^}]*sayaciBitenTur = nil", k):
        hata.append("P4 sefer değişince `sayaciBitenTur` düşmüyor")

    # P5
    if "if kararHatasi == .pencereKapali { kapananTur = t.id }" not in k:
        hata.append("P5 sunucunun 409'u satırı açmıyor")

    # P6 / P7 · #433 rol kuralı: P16 (`SKKalipItki`) ve P18 (`SKKalipAkis`) çağrı kartları aynı kapı + aynı bekleyici.
    for ad, yol, durum, kosul, tus, bitis_kaynak, gorev, sifirla, h409 in KARDESLER:
        try:
            s = (U / yol).read_text(encoding="utf-8")
        except OSError as e:
            hata.append(f"{ad} V okunamadı: {e}")
            continue
        if "func pencereKapandi" in s or "func pencereninKapanmasiniBekle" in s:
            hata.append(f"{ad} {yol} kendi kapısını/bekleyicisini tanımlıyor — tek kapı `SKKalipCagri`")
        if f"@State private var {durum}" not in s:
            hata.append(f"{ad} `{durum}` durumu yok")
        if bitis_kaynak not in s:
            hata.append(f"{ad} sayaç `sonKararMs`ten değil")
        i = s.find(kosul)
        if i < 0:
            hata.append(f"{ad} tuş kapısı 409 ∨ sayaç ∨ `SKKalipCagri.pencereKapandi(…SKTrainZaman…)` değil")
        else:
            j = s.find("} else {", i)
            t_ = s.find(tus, i)
            if "SKTrainHatasi.pencereKapali.metin" not in s[i:j] or j < 0 or t_ < j:
                hata.append(f"{ad} `if <kapı> {{ «pencere kapandı» }} else {{ {tus} }}` değil (tuşlar sayaçtan bağımsız)")
        if gorev not in s:
            hata.append(f"{ad} sayaç anında uyanış (ortak bekleyici → `{durum}`) yok")
        if not re.search(r"\.onChange\(of: baglam\.sefer\.id\)\s*\{[^}]*" + re.escape(sifirla), s):
            hata.append(f"{ad} sefer değişince `{durum}` düşmüyor")
        if h409 not in s:
            hata.append(f"{ad} sunucunun 409'u satırı açmıyor")

    # P8 · #435 rozet tuş kapısını izler.
    if en.get(ROZET_ANAHTAR) != ROZET_BAYT[0] or tr.get(ROZET_ANAHTAR) != ROZET_BAYT[1]:
        hata.append(f"P8 `{ROZET_ANAHTAR}` EN «{en.get(ROZET_ANAHTAR)}» · TR «{tr.get(ROZET_ANAHTAR)}» — Server baytı {ROZET_BAYT}")
    for ad, yol, imza, parcalar in ROZETLER:
        try:
            s = (U / yol).read_text(encoding="utf-8")
        except OSError as e:
            hata.append(f"{ad} V okunamadı: {e}")
            continue
        g_ = govde(s, imza)
        if not g_:
            hata.append(f"{ad} `{imza}` yok")
            continue
        for parca in parcalar:
            if parca not in g_:
                hata.append(f"{ad} rozet tuş kapısından bağımsız: «{parca.splitlines()[0][:70]}» yok")
    try:
        ak, ps = (U / ROZETLER[2][1]).read_text(encoding="utf-8"), P18_SUNUM.read_text(encoding="utf-8")
    except OSError as e:
        hata.append(f"P8 V okunamadı: {e}")
        ak = ps = ""
    if "rozet: rozet(k)," not in ak or "SKP18Sunum.rozetSozu(k.durum, cagriKapandi: cagriKapandi(k))" not in govde(ak, "private func rozet(_ k: SKTrainAkisEtkinKart) -> SKRozet? {"):
        hata.append("P8 P18 kart rozeti `cagriKapandi(k)` kapısından değil")
    if "SKP18Sunum.defterSozu(k, cagriKapandi: etkin.map { $0.W == k.W && cagriKapandi($0) } ?? false)" not in ak:
        hata.append("P8 P18 defter satırı etkin kartın `cagriKapandi` kapısından değil")
    rs = govde(ps, "static func rozetSozu(_ d: SKTrainAkisKartDurumu, cagriKapandi: Bool) -> (metin: String, rol: Rol, nokta: Bool)? {")
    if f'case .CAGRI where cagriKapandi: return (AppLocale.t("{ROZET_ANAHTAR}", value: "WAITING"), .soluk, false)' not in rs \
            or rs.find("case .CAGRI where cagriKapandi:") > rs.find("case .CAGRI: return"):
        hata.append("P8 P18 `rozetSozu` kapalı çağrıda hâlâ «ÇAĞRI AÇIK» / amber ● diyor")
    ds = govde(ps, "static func defterSozu(_ k: SKTrainAkisDefterSatiri, cagriKapandi: Bool) -> (metin: String, rol: Rol) {")
    if f'case .CAGRI where cagriKapandi: return (AppLocale.t("{ROZET_ANAHTAR}", value: "WAITING"), .soluk)' not in ds \
            or ds.find("case .CAGRI where cagriKapandi:") > ds.find("case .CAGRI: return"):
        hata.append("P8 P18 `defterSozu` kapalı çağrıda hâlâ «ÇAĞRI AÇIK» diyor")

    # P9 · #437 seçim yönergesi tuş kapısını izler.
    it = (U / KARDESLER[0][1]).read_text(encoding="utf-8") if (U / KARDESLER[0][1]).exists() else ""
    itg = govde(it, "private func cagriGovdesi(_ t: SKTrainTurDTO, canli: Bool) -> some View {")
    if P16_BAG not in itg:
        hata.append("P9 P16 `pencereKapali` bağı canli ∧ (409 ∨ sayaç ∨ `pencereKapandi`) değil")
    yi = itg.find("if !(pencereKapali && a == .talimat) {")
    if yi < 0 or not (0 <= yi < itg.find("Text(verbatim: SKP16Sunum.altSozu(a, m: m))")):
        hata.append("P9 P16 «Birini seç» (`.talimat`) yönergesi tuş kapısından bağımsız")
    akg = govde(ak, "private func cagriGovdesi(_ k: SKTrainAkisEtkinKart, bitis: Date?) -> some View {")
    gi = akg.find(KARDESLER[1][3])
    ei = akg.find("} else {", gi) if gi >= 0 else -1
    ti = akg.find('AppLocale.t("sk.train.p18.secTalimat"')
    ara = akg[ei + len("} else {"):ti] if 0 <= ei < ti else ""
    derinlik, en_az = 0, 0
    for ch in ara:  # `else {` açıldıktan sonra yönergeye dek dal hiç kapanmamalı
        derinlik += {"{": 1, "}": -1}.get(ch, 0)
        en_az = min(en_az, derinlik)
    if ak.count('"sk.train.p18.secTalimat"') != 1 or not ara or en_az < 0 or "okumaTuslari(k)" not in ara:
        hata.append("P9 P18 «Birini seç» (`p18.secTalimat`) tuş kapısının `else` dalında değil")
    if "secTalimat" in govde(k, "private func cagriSatirlari(_ t: SKTrainTurDTO) -> some View {"):
        hata.append("P9 P03 çağrı kartına seçim yönergesi girdi — tuş kapısına bağlanmalı (bu nöbeti güncelle)")

    if hata:
        print("🔴 x432_p03_pencere_guard")
        for h in hata:
            print("   " + h)
        return 1
    print(f"✅ x432_p03_pencere_guard — P1 2 bayt Server'la aynı · P2 tek kapı simdi >= sonKararMs · D swiftc {vaka} vaka · "
          f"P3 tuşlar yalnız pencere açıkken · P4 sayaç anında uyanış (ortak bekleyici) · P5 409 aynı satır · "
          f"P6/P7 {len(KARDESLER)} kardeş kalıp (P16 · P18) aynı kapı · P8 {len(ROZETLER)} rozet tuş kapısını izler (#435) · P9 seçim yönergesi kapıyla gizlenir (#437)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
