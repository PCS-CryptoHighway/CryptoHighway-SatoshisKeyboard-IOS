#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE WITNESS (vitrine seyirci) nöbetinin MUTASYON SINAVI (2026-09-10).

Her mutasyon KENDİ yasasını kırar; iki KONTROL örneği yeşil KALMAK zorundadır.
Bir mutasyon kırmızı yanar ama BEKLENEN yasa çıktıda yoksa sınav BAŞARISIZ
sayılır (yanlış yasayı kırmak kanıt değildir).

⚠ YEDEK ÖNCE DİSKE: `finally` öldürülen süreçte KOŞMAZ. Yedekler mutasyondan
  ÖNCE `karne/vitrin-seyirci/yedek/` altına yazılır ve her adım sonunda oradan
  geri yüklenir; süreç ortada ölse bile ağaç yedekten elle onarılabilir.
⚠ SONUÇ ARTIMLI YAZILIR: rapor her adımdan sonra diske eklenir, sonda değil.
⚠ YALNIZ BU HATTIN DOSYALARI MUTASYONA UĞRAR: nöbet · JSON · WitnessSheet ·
  WitnessShowcase. Localizable.strings ve tahta/arkadaş dosyaları başka
  hatlarla paylaşılır — onlara DOKUNULMAZ (geri yükleme başkasının değişikliğini
  ezerdi). Onların yasaları (Y7 canlı tablo, Y9/Y10 kapılar) JSON ve model
  üzerinden sınanır.
"""
import hashlib
import json
import shutil
import subprocess
import sys
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/vitrin_seyirci_guard.py"
ICERIK = KOK / "ContentPacks/vitrin-seyirci/vitrin-seyirci-icerik.json"
SHEET = KOK / "CryptoHighway/Components/Showcase/Witness/WitnessSheet.swift"
MODEL = KOK / "CryptoHighway/Model/WitnessShowcase.swift"

KARNE = KOK / "karne/vitrin-seyirci"
YEDEK = KARNE / "yedek"
RAPOR = KARNE / f"mutasyon-{date.today().isoformat()}.txt"

HEDEFLER = [NOBET, ICERIK, SHEET, MODEL]


def sha(yol: Path) -> str:
    return hashlib.sha256(yol.read_bytes()).hexdigest()[:16]


def yedekle():
    YEDEK.mkdir(parents=True, exist_ok=True)
    for h in HEDEFLER:
        shutil.copy2(h, YEDEK / h.name)


def geri_yukle():
    for h in HEDEFLER:
        shutil.copy2(YEDEK / h.name, h)


def nobet_kos():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK))
    return p.returncode, p.stdout + p.stderr


def yaz(satir):
    with RAPOR.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")
    print(satir)


def json_oku():
    return json.loads(ICERIK.read_text(encoding="utf-8"))


def json_yaz(v):
    ICERIK.write_text(json.dumps(v, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def degistir(yol: Path, eski: str, yeni: str):
    m = yol.read_text(encoding="utf-8")
    if eski not in m:
        raise RuntimeError(f"mutasyon çapası bulunamadı: {yol.name} :: {eski[:60]!r}")
    yol.write_text(m.replace(eski, yeni, 1), encoding="utf-8")


# ── mutasyonlar ─────────────────────────────────────────────────────────────

def mv1():
    """Y1 — yüzey metninden `kanal` silinir."""
    v = json_oku()
    v["yuzey_metinleri"][0].pop("kanal", None)
    json_yaz(v)


def mv2():
    """Y3 — JSON EN metni sunucu kaynağından sapar."""
    v = json_oku()
    v["yuzey_metinleri"][1]["EN"] = "Witnessed — this showcase stands on a board."
    json_yaz(v)


def mv3():
    """Y4 — oyuncu bloğuna `email` alanı eklenir (beyaz liste dışı + yasak)."""
    degistir(MODEL, "    let avatarUrl: String\n}", "    let avatarUrl: String\n    let email: String?\n}")


def mv4():
    """Y5 — nötr ton da altın olur: kazanılan ile satın alınan aynı dili konuşur."""
    degistir(SHEET, 'ton == "brandGold" ? Color.brandGold : Color.brandMuted',
             'ton == "brandGold" ? Color.brandGold : Color.brandGold')


def mv5():
    """Y6 — oyuncuya görünen metne sahte aciliyet girer."""
    v = json_oku()
    v["ux"]["bos_durumlar"][0]["not_EN"] += " Last chance — hurry."
    json_yaz(v)


def mv6():
    """Y7 — JSON istemci dizesi canlı tablodan sapar (ayna ≠ Localizable)."""
    v = json_oku()
    v["istemci_dizeleri"]["kalemler"][7]["TR"] = "TAHTAYA ÇIK"
    json_yaz(v)


def mv7():
    """Y8 — yaprağa doğrudan withAnimation( eklenir (taban kırmızı, kapı atlanır)."""
    degistir(SHEET, "            if vm.zarf == nil { vm.oku(username: username) }\n",
             "            if vm.zarf == nil { vm.oku(username: username) }\n            withAnimation(.easeInOut(duration: 0.3)) { }\n")


def mv8():
    """Y9 — WitnessTarget ham `userId` taşır."""
    degistir(MODEL, '    let username: String\n    var id: String { "witness-',
             '    let username: String\n    let userId: String\n    var id: String { "witness-')


def mv9():
    """Y10 — kapat düğmesi 44×44'ün altına iner."""
    degistir(SHEET, ".frame(minWidth: 44, minHeight: 44)", ".frame(minWidth: 30, minHeight: 30)")


def mv10():
    """Y11 — yaprağa jest eklenir (Button yerine onTapGesture)."""
    degistir(SHEET, "        .presentationDragIndicator(.visible)\n",
             "        .presentationDragIndicator(.visible)\n        .onTapGesture { }\n")


def mv11():
    """Y12 — kutlama host'u yaprağa girer."""
    degistir(SHEET, "import SwiftUI\n", 'import SwiftUI\nprivate let kutlamaYuvasi = "PnLCelebrationOverlay"\n')


def mv12():
    """Y13 — bir metin sabit puntoya döner."""
    # çapa 2026-10-02: başlık 15 → 14 punto
    degistir(SHEET, ".font(WitnessTip.inter(14, weight: .bold))", ".font(.inter(normalize(14), weight: .bold))")


def mv13():
    """Y0 — dedektör körleştirilir: bölüm listesi boşaltılır (VAKUM sınavı)."""
    degistir(NOBET, 'KALEM_BOLUMLERI = ["mantralar", "yuzey_metinleri", "muhurler", "serit_etiketleri"]',
             "KALEM_BOLUMLERI = []")


def mk1():
    """KONTROL — JSON'a meşru `not` alanı eklenir, sıra değişmez. Yeşil KALMALI."""
    v = json_oku()
    v["yuzey_metinleri"][2]["not"] = "meşru düzenleme notu — kural değil, açıklama"
    json_yaz(v)


def mk2():
    """KONTROL — Swift YORUMUNA yasak jetonlar konur. Yeşil KALMALI.

    Yorum kodu TAKLİT eder: kusuru anlatan yorum kusurun metnini alıntılar.
    Nöbet önce yorumu ayıklıyor mu, bu örnek onu sınar.
    """
    degistir(SHEET, "import SwiftUI\n",
             "// ⚠ Bu yaprakta doğrudan withAnimation( ve .onTapGesture KULLANILMAZ; "
             "PnLCelebrationOverlay buraya bağlanmaz; brandGold tek yerde.\nimport SwiftUI\n")


ADIMLAR = [
    ("MV1", "yüzey metninden `kanal` silinir", "Y1", mv1, "KIRMIZI"),
    ("MV2", "JSON EN metni sunucudan sapar", "Y3", mv2, "KIRMIZI"),
    ("MV3", "modele `email` alanı eklenir", "Y4", mv3, "KIRMIZI"),
    ("MV4", "nötr ton da altın olur", "Y5", mv4, "KIRMIZI"),
    ("MV5", "oyuncu metnine 'Last chance — hurry'", "Y6", mv5, "KIRMIZI"),
    ("MV6", "JSON istemci dizesi canlı tablodan sapar", "Y7", mv6, "KIRMIZI"),
    ("MV7", "yaprağa doğrudan withAnimation(", "Y8", mv7, "KIRMIZI"),
    ("MV8", "WitnessTarget `userId` taşır", "Y9", mv8, "KIRMIZI"),
    ("MV9", "kapat düğmesi 30×30", "Y10", mv9, "KIRMIZI"),
    ("MV10", "yaprağa .onTapGesture eklenir", "Y11", mv10, "KIRMIZI"),
    ("MV11", "yaprağa PnLCelebrationOverlay girer", "Y12", mv11, "KIRMIZI"),
    ("MV12", "bir metne sabit punto döner", "Y13", mv12, "KIRMIZI"),
    ("MV13", "dedektör körleştirilir (VAKUM)", "Y0", mv13, "KIRMIZI"),
    ("MK1", "JSON'a meşru `not` alanı", "—", mk1, "YESIL"),
    ("MK2", "Swift YORUMUNA yasak jetonlar", "—", mk2, "YESIL"),
]


def kirilan_yasalar(cikti: str):
    yasalar = []
    for s in cikti.splitlines():
        if s.startswith("🔴 Y"):
            ad = s[2:].split(" ·")[0].strip()
            if ad not in yasalar:
                yasalar.append(ad)
    return yasalar


def main():
    KARNE.mkdir(parents=True, exist_ok=True)
    if RAPOR.exists():
        RAPOR.unlink()
    yedekle()
    once = {h.name: sha(h) for h in HEDEFLER}
    yaz(f"THE WITNESS (vitrine seyirci) — iOS nöbeti mutasyon sınavı · {date.today().isoformat()}")
    yaz(f"yedek: {YEDEK.relative_to(KOK)}")   # depo-göreli: karne kişisel yol taşımaz
    yaz("kaynak sha256 (ÖNCE): " + " · ".join(f"{k}={v}" for k, v in once.items()))
    yaz("=" * 74)

    kod, cikti = nobet_kos()
    yaz(f"M0   taban                                        → exit {kod}  {'🟢' if kod == 0 else '🔴'}")
    for s in cikti.strip().splitlines():
        yaz(f"      | {s}")
    if kod != 0:
        yaz("🔴 TABAN KIRMIZI — mutasyon sınavı ANLAMSIZ, durduruldu.")
        geri_yukle()
        return 1

    basarisiz = 0
    for ad, aciklama, yasa, fn, beklenen in ADIMLAR:
        geri_yukle()
        try:
            fn()
        except RuntimeError as e:
            basarisiz += 1
            yaz(f"{ad:<5}{aciklama:<44} ❌ MUTASYON UYGULANAMADI: {e}")
            continue
        kod, cikti = nobet_kos()
        gercek = "YESIL" if kod == 0 else "KIRMIZI"
        kirilan = kirilan_yasalar(cikti)
        tuttu = (gercek == beklenen)
        if tuttu and beklenen == "KIRMIZI" and yasa not in kirilan:
            tuttu = False
        if not tuttu:
            basarisiz += 1
        isaret = "✅" if tuttu else "❌"
        yaz(f"{ad:<5}{aciklama:<44} bekle={beklenen:<8} gerçek={gercek:<8} {isaret}  kırılan={kirilan or '—'}")
        if yasa != "—":
            ilgili = [s for s in cikti.splitlines() if s.startswith(f"🔴 {yasa} ·")]
            for s in ilgili[:2]:
                yaz(f"      | {s}")
            if gercek == "KIRMIZI" and yasa not in kirilan:
                yaz(f"      | ⚠ KIRMIZI ama {yasa} DEĞİL — mutasyon YANLIŞ yasayı kırdı")
        elif gercek == "KIRMIZI":
            for s in cikti.splitlines():
                if s.startswith("🔴"):
                    yaz(f"      | {s}")

    geri_yukle()
    kod, _ = nobet_kos()
    sonra = {h.name: sha(h) for h in HEDEFLER}
    yaz("=" * 74)
    yaz(f"GERİ YÜKLEME sonrası taban → exit {kod}  {'🟢' if kod == 0 else '🔴'}")
    yaz("kaynak sha256 (SONRA): " + " · ".join(f"{k}={v}" for k, v in sonra.items()))
    yaz(f"ağaç: {'TEMİZ (yedekle birebir)' if once == sonra else '🔴 AYRIŞTI — yedekten elle onar'}")
    yaz(f"SONUÇ: {len(ADIMLAR) - basarisiz}/{len(ADIMLAR)} adım beklendiği gibi.")
    return 0 if (basarisiz == 0 and kod == 0 and once == sonra) else 1


# ═══ ⚠ GİRİŞ NOKTASI KASTEN KOŞUCU DESENİNDE DEĞİL ══════════════════════════
#
# `tools/nobetler.sh` nöbetleri DİSKTEN, tek satırlık bir çıkış desenine
# bakarak keşfeder ve PARALEL koşar. Bu dosya o deseni taşısaydı her süpürmede
# kendiliğinden koşup dört kaynak dosyayı mutasyona uğratır, komşu bir nöbet
# de o mutasyonlu ağacı okuyup sebepsiz kırmızı yanardı (anteroom dersi,
# 2026-09-10). Bu yüzden giriş noktası farklı yazılır; dosya YARDIMCI
# kovasında sayılır, koşulmaz. Elle: python3 tools/numbers/vitrin_seyirci_mutasyon.py
if __name__ == "__main__":
    raise SystemExit(main())
