#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_barbell_kaynak_guard.py (2026-10-08)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Mutasyon YORUMA yazılmaz.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
KART = UYG / "Components/Signal/BarbellToggleCard.swift"
MODEL = UYG / "Model/UserWallet.swift"
SIGNAL = UYG / "View/Main/Signal/Signal.swift"
WALLET = UYG / "View/Main/Profile/ProfileSubViews/Wallet.swift"
NOBET = Path(__file__).with_name("sk_barbell_kaynak_guard.py")

MUTASYONLAR = [
    ("M1 kart yerel @State kopyası geri doğar", "B1", KART,
     "    @State private var showConfirm: Bool = false",
     "    @State private var isBarbellOn: Bool = false\n    @State private var showConfirm: Bool = false"),
    ("M2 cüzdan değeri bir değişkene kopyalanır", "B1", KART,
     "        isUpdating = true\n        userVM.updateStrategyMode(\"BARBELL\") {",
     "        isUpdating = true\n        var acikKopya = userVM.wallet?.isBarbellActive\n        userVM.updateStrategyMode(\"BARBELL\") {"),
    ("M3 Wallet ham dize karşılaştırmasına döner", "B2", WALLET,
     "userVM.wallet?.isBarbellActive == true",
     "userVM.wallet?.strategyMode == \"BARBELL\""),
    ("M4 kart durumu Bool'a düşürür (nil = kapalı)", "B3", KART,
     "    private var barbellDurumu: Bool? {\n        userVM.wallet.map(\\.isBarbellActive)\n    }",
     "    private var barbellDurumu: Bool? {\n        userVM.wallet?.isBarbellActive == true\n    }"),
    ("M5 cüzdan yokken anahtar çizilir", "B3", KART,
     "if isUpdating || barbellDurumu == nil {",
     "if isUpdating {"),
    ("M6 anahtar başka kaynaktan okur", "B3", KART,
     "get: { barbellDurumu == true },",
     "get: { isUpdating == false },"),
    ("M7 kart .onAppear ile fotoğraf çeker", "B4", KART,
     "        .alert(AppLocale.t(\"wallet.barbellStrategy\"), isPresented: $showConfirm) {",
     "        .onAppear { _ = userVM.wallet?.isBarbellActive }\n        .alert(AppLocale.t(\"wallet.barbellStrategy\"), isPresented: $showConfirm) {"),
    ("M8 Signal kartı çizmez (tek kart kırılır → VAKUM)", "B5", SIGNAL,
     "            BarbellToggleCard()\n",
     "            EmptyView()\n"),
    ("M10 bilinmeyen cüzdan 'kapalı' yazar", "B3", KART,
     '} ?? "—")', '} ?? AppLocale.t("signal.barbell.riskOff"))'),
    ("M9 model türevi silinir", "B2", MODEL,
     "    var isBarbellActive: Bool {\n        strategyMode == \"BARBELL\"\n    }",
     "    var isBarbellActive: Bool {\n        strategyMode != \"MISSION_FOLLOW\"\n    }"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=KOK)
    return r.returncode, r.stdout


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main():
    rc, cikti = kos()
    if rc != 0:
        print("🔴 KONTROL: nöbet mutasyonsuz ağaçta yeşil değil —\n" + cikti)
        return 1
    gecen = 0
    for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
        once = sha(dosya)
        metin = dosya.read_text(encoding="utf-8")
        if eski not in metin:
            print("🔴 %s: bozulacak metin kaynakta YOK — sınav bayat." % ad)
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos()
        finally:
            dosya.write_text(metin, encoding="utf-8")
        if sha(dosya) != once:
            print("🔴 %s: kaynak geri konamadı!" % ad)
            return 1
        if rc in (1, 2) and (yasa + " ") in cikti:
            gecen += 1
            print("✅ %s → %s (%s)" % (ad, "KIRMIZI" if rc == 1 else "VAKUM", yasa))
        else:
            print("🔴 %s → nöbet %s yasasını YAKALAMADI (rc=%d)\n%s" % (ad, yasa, rc, cikti))
    rc, _ = kos()
    print("── %d/%d mutasyon kırmızı · geri yüklemede nöbet %s"
          % (gecen, len(MUTASYONLAR), "YEŞİL" if rc == 0 else "KIRMIZI"))
    return 0 if gecen == len(MUTASYONLAR) and rc == 0 else 1


# Keşif deseni bilerek tek parça yazılmaz (kaynağı yazan betik nöbet değildir;
# emsal `tools/numbers/history_para_mutasyon.py`).
_kod = main()
sys.exit(_kod)
