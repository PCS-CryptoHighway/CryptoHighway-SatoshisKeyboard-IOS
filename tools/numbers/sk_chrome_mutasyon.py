#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_chrome_guard.py (2026-09-25, Reader'ın Instagram kaydı)
Her mutasyon kaynağı geçici bozar, nöbeti koşar, geri yükler. M0 yalnız
yoruma yazar ve YEŞİL kalmalıdır.
⚠ Nöbet DEĞİLDİR (kaynağı yazar; süite paralel giremez) — keşif deseni
  bilerek taşınmaz.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_chrome_guard.py")
K = KOK / "CryptoHighway/SK/Kabuk"
NAV, KABUK, KOKF = K / "SKAltNavigator.swift", K / "SKKabuk.swift", K / "SKKokKabuk.swift"
KANAL = KOK / "CryptoHighway/Components/MainTab/KayanNavigator.swift"
CLASSIC = KOK / "CryptoHighway/View/MainTabView.swift"

MUTASYONLAR = [
    ("M1 SK yığınına sola küçülen sistem kapsülü geri geldi", KOKF,
     "            .tint(tabRengi)\n", "            .tint(tabRengi)\n            .modifier(KuculenSekmeCubugu())\n", 1),
    ("M2 Classic'in .onScrollDown kapsülü silindi", CLASSIC,
     "            .modifier(KuculenSekmeCubugu())\n", "", 1),
    ("M3 kapsül kendi NavigatorKuculmesi örneğini kurdu (iki çubuk iki durum)", NAV,
     "@ObservedObject private var kuculme = NavigatorKuculmesi.skKabuk",
     "@ObservedObject private var kuculme = NavigatorKuculmesi()", 1),
    ("M4 kapsül küçülmek yerine GİZLENİYOR (opacity)", NAV,
     ".scaleEffect(1 - (1 - Self.kucukOran) * kuculme.kucul, anchor: .center)",
     ".opacity(1 - kuculme.kucul)", 1),
    ("M5 çapa alt kenara döndü", NAV,
     ".scaleEffect(1 - (1 - Self.kucukOran) * kuculme.kucul, anchor: .center)",
     ".scaleEffect(1 - (1 - Self.kucukOran) * kuculme.kucul, anchor: .bottom)", 1),
    ("M6 küçülme oranı ölçülenden saptı", NAV,
     "static let kucukOran: CGFloat = 0.84", "static let kucukOran: CGFloat = 0.5", 1),
    ("M7 kapsül yığından düştü (kök ve itilen ekranlar payını kaybeder)", KOKF,
     "        .modifier(SKAltKapsul())\n", "", 1),
    ("M7b itilen ekran SK chrome'unu giymiyor (HeaderView geri gelir)", KABUK,
     "                .modifier(SKItilenKabuk(dunya: dunya, cubukIcerikte: ekran.skCubukIcerikte,\n                                        etkinCip: ekran.skItilenCipi))", "", 1),  # X265: itilen kabuk `cubukIcerikte` taşır · KARAR 161 g · X289: + `etkinCip`
    ("M8 kök şema bildirmiyor", KOKF,
     "        .preferredColorScheme(TemaYonetici.ortak.tema.renkSemasi)\n", "", 1),
    ("M9 üst çubuk soluyor", KABUK,
     "            .allowsHitTesting(o <= 0.5)",
     "            .opacity(1 - o / SKUstKayma.tavan)\n            .allowsHitTesting(o <= 0.5)", 1),
    ("M9b üst çubuk saat şeridinin altında park ediyor (tavan kendi boyu)", KABUK,
     "v.offset(y: -min(o, g.size.height + g.safeAreaInsets.top))",
     "v.offset(y: -min(o, g.size.height))", 1),
    ("M9c saat şeridi yeniden cam oldu", KABUK,
     # X258: şerit saat bandını zeminle örter (`dolu`), alt kenarda erir — çapa yeni gradyanın ilk satırı.
     "                LinearGradient(stops: [.init(color: Color.rdlZemin, location: 0),",
     "                Rectangle().fill(.ultraThinMaterial).overlay(LinearGradient(stops: [.init(color: Color.rdlZemin, location: 0),", 1),
    ("M10 hareket kanon dışına çıktı (state)", KANAL,
     "withAnimation(RDLMotion.honest(RDLMotion.panel)) { kucul = fark > 0 ? 1 : 0 }",
     "withAnimation(RDLMotion.honest(RDLMotion.state)) { kucul = fark > 0 ? 1 : 0 }", 1),
    ("M11 eşik ölçülenden saptı", KANAL,
     "private let esik: CGFloat = 8", "private let esik: CGFloat = 40", 1),
    ("M12 bounce çubuğu açıyor (parmak fazı düştü)", KANAL,
     "        guard parmakta else { return }\n", "", 1),
    ("M13 faz kanala yazılmıyor", KABUK,
     "                    NavigatorKuculmesi.skKabuk.faz(parmakta: yeni == .interacting)\n", "", 1),
    # ── sk-gezinme 2026-09-26 (N1 · N5 · N7) ─────────────────────────────
    ("N1a üst kayma tek ortak örneğe döndü (static let skKabuk)", KABUK,
     "    private static var dunyalar: [SKDunya: SKUstKayma] = [:]\n",
     "    static let skKabuk = SKUstKayma()\n    private static var dunyalar: [SKDunya: SKUstKayma] = [:]\n", 1),
    ("N1b `icin` her dünyaya AYNI örneği veriyor", KABUK,
     "        if let k = dunyalar[dunya] { return k }\n        let k = SKUstKayma()\n        dunyalar[dunya] = k\n        return k\n",
     "        return ortak\n", 1),
    ("N1c efekt kendi dünyasını değil Pro'nunkini gözlüyor", KABUK,
     "        _kayma = ObservedObject(wrappedValue: SKUstKayma.icin(dunya))",
     "        _kayma = ObservedObject(wrappedValue: SKUstKayma.icin(.pro))", 1),
    ("N1d okuyucu dünyasız yazıyor (hep Pro'ya)", KABUK,
     "                        SKUstKayma.icin(dunya).yaz(olcu.ofset)",
     "                        SKUstKayma.icin(.pro).yaz(olcu.ofset)", 1),
    ("N5 SK köküne UITabBar.appearance geri geldi", KOKF,
     "            .tint(tabRengi)\n",
     "            .tint(tabRengi)\n            .onAppear { UITabBar.appearance().standardAppearance = UITabBarAppearance() }\n", 1),
    ("N7 SK kökü gezinme çubuğunu gizlemiyor", KABUK,
     "            .toolbar(.hidden, for: .navigationBar)\n", "", 1),
    ("N8a yatay kabın yayını yutulmuyor (guard gitti)", KABUK,
     "                    guard olcu.dikey else {\n                        Self.yatayProbu(dunya, ofset: olcu.ofset)\n                        return\n                    }\n", "", 1),
    ("N8b dikey kararı hep true", KABUK,
     "        icerikBoyu > kapBoyu + 0.5", "        true", 1),
    ("N8c dikey ölçüsü sabit true", KABUK,
     "                        dikey: SKKaydirmaOlcusu.dikeyMi(icerikBoyu: g.contentSize.height,\n                                                        kapBoyu: g.containerSize.height))",
     "                        dikey: true)", 1),
    ("M0 yalnız YORUMA `.onScrollDown` yazıldı (yeşil kalmalı)", KOKF,
     "            .tint(tabRengi)\n", "            .tint(tabRengi)\n            // .onScrollDown burada YOK\n", 0),
]


def kos() -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True).returncode


def main_() -> int:
    if kos() != 0:
        print("🔴 temiz ağaçta nöbet zaten kırmızı — sınav anlamsız")
        return 1
    hata = 0
    for ad, dosya, eski, yeni, beklenen in MUTASYONLAR:
        asil = dosya.read_text(encoding="utf-8")
        if eski not in asil:
            print(f"   🔴 {ad}: çapa kaynakta yok (sürüklenme)")
            hata += 1
            continue
        try:
            dosya.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
            rc = kos()
        finally:
            dosya.write_text(asil, encoding="utf-8")
        ok = (rc != 0) == bool(beklenen)
        print(f"   {'✓' if ok else '🔴'} {ad}: {'KIRMIZI' if rc else 'YEŞİL'}")
        hata += 0 if ok else 1
    if kos() != 0:
        print("🔴 sınav sonrası ağaç kırmızı — geri yükleme bozuk")
        return 1
    print("── MUTASYON YEŞİL" if not hata else f"── {hata} MUTASYON KAÇTI")
    return 1 if hata else 0


if __name__ == "__main__":
    sys.exit(main_())
