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
     "if canli && (kapananTur == t.id || sayaciBitenTur == t.id\n                         || SKKalipCagri.pencereKapandi(bitis: bitis, simdi: SKTrainZaman.simdi(Date()))) {",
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

    if hata:
        print("🔴 x432_p03_pencere_guard")
        for h in hata:
            print("   " + h)
        return 1
    print(f"✅ x432_p03_pencere_guard — P1 2 bayt Server'la aynı · P2 tek kapı simdi >= sonKararMs · D swiftc {vaka} vaka · "
          f"P3 tuşlar yalnız pencere açıkken · P4 sayaç anında uyanış (ortak bekleyici) · P5 409 aynı satır · "
          f"P6/P7 {len(KARDESLER)} kardeş kalıp (P16 · P18) aynı kapı")
    return 0


if __name__ == "__main__":
    sys.exit(main())
