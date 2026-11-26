//
//  SKDunyaKoku.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Bir dünyanın (ve pil tarafının) KÖK EKRANI.
//
//  ═══ PİL TARAFLARININ KÖKLERİ (ölçüldü, I4-K2 2026-10-02) ════════════════
//    · Train · Dōjō      → `LFAPlayView`  (resmi CH LFA)      ✅ var
//    · Keyboard · Wshop  → `SKEnvanterKoku` (M0 `ROOT.kb`; dürüst iskelet,
//                          içi I3-c)                           ✅ kök var
//    · Signal · Signals  → `Signal`       (resmi CH Signal)   ✅ var
//    · Pro               → `CryptoView`   (resmi CH Pro)      ✅ var
//    · Fun / Ranked      → SK CryptoTerminal (`SKTerminalKoku`) ✅ var (M1-D I-a)
//    · Train · Lessons   → `SKTrainKoku` (TI-0 iskelet, TI-1)  ✅ kök var
//    · Keyboard · Legend → `SKLegendKoku` (M3 boş kök)        ✅ var
//    · Signal · SK·AI    → `SKAjanDunyasi` (M1-D I-d)         ✅ var
//
//  ⚠ OLMAYAN BİR EKRANIN YERİNE YAKIN BİR EKRAN KONMADI. "Fun terminali"
//    yerine CH'nin Item Terminal'ini göstermek kareyi doldururdu ve bir
//    karneyi YALANLARDI: ölçen kişi o dünyanın yapıldığını sanırdı. Boş olan
//    boş görünür: "NOT OPEN YET" + o dünyada yaşayacak çiplerin listesi.
//
//  🔴 KİLOMETRE TAŞI OYUNCUYA ÇİZİLMEZ (2026-09-22, denetim #20 · #7).
//    Önceki hâl kartın altına "NOT BUILT YET · M1-D" basıyordu ve bu dosyanın
//    kendi gerekçesi *"bu yüzeyi bugün hiçbir oyuncu görmüyor"* idi. B4'ten
//    beri o cümle YANLIŞ: anahtar üç yerde canlı, oyuncu SK kökünde yaşayabilir.
//    §0.3: *"oyuncu ekranında inşaatçı notu bulunmaz"*. Taş bilgisi artık
//    yalnız KODDA (`SKCipHedefi.henuzYok`un yükü) yaşar, hiçbir `Text`e ya da
//    VoiceOver ipucuna ulaşmaz — `sk_insaatci_notu_guard` bunu kilitler.
//

import SwiftUI

struct SKDunyaKoku: View {
    let dunya: SKDunya
    let pilDegeri: String
    @EnvironmentObject private var router: MainFlowRouter

    var body: some View {
        ekran
            // SK KÖKÜ bayrağı (A8): kök ekran kendi `HeaderView`ını çizmez —
            // SK üst çubuğu aynı bilgiyi taşır. Bayrak BURADA, kökün
            // gövdesinde: itilen ekranlar (`navigationDestination`) onu
            // almaz ve kendi başlıklarıyla gelir. Classic hiç yazmaz.
            .environment(\.skKabukIcinde, true)
    }

    @ViewBuilder
    private var ekran: some View {
        switch (dunya, pilDegeri) {
        case (.train, "dojo"):
            LFAPlayView()
        case (.train, "lessons"):
            SKTrainKoku()
        case (.signal, "signals"):
            // 🔴 ÖLÜ KONTROL YOK (2026-09-22, denetim #24): `{}` idi — CH'nin
            //   2026-08-11'de kapattığı kusurun ta kendisi (router
            //   `destinationView` .signal). Pozisyona dokunan oyuncu evine,
            //   Terminal'e gider.
            // 🔴 VE İKİNCİ KEZ ÖLÜYDÜ (denetim EKSİLTME 2026-10-01, I4-K2):
            //   `navigateToTerminal(.signal)`in SK dalı Signal dünyasını
            //   istiyordu — oyuncu zaten oradaydı; ses + yükleme perdesi,
            //   sonra yalnız tepeye. Pozisyonun evi SK'de Terminal DÜNYASIDIR:
            //   doğrudan onun köküne (çekmecenin kök satırıyla aynı yol).
            Signal(onOpenMarket: {
                SKKabukDurumu.ortak.dunyaKokuneGit(.terminal, pil: nil, router: router)
            })
        case (.pro, _):
            ProKoku()   // #449: ince kabuk; Pro gövdesi `CryptoView` (örtülüyken tikle kurulmaz)
        case (.keyboard, "legend"):
            // M3 (I4-K): Legend'in kökü artık VAR — boş kök, dürüst OFFLINE.
            SKLegendKoku()
        case (.keyboard, "workshop"):
            // I4-K2: Keyboard dünyasının kökü SK Inventory (M0 `ROOT.kb`) —
            // dürüst iskelet; içini I3-c doldurur.
            SKEnvanterKoku()
        // CryptoTerminal (M1-D): iki mod tek kök, mod parametre (mimari notu §2).
        // #474 (tarama 12, ölçüldü `TF-2017-kanit/474-kare/`): iki ayrı `case` iki ayrı
        // yapısal kimlikti — FUN ↔ RANKED her basışta bütün terminal ağacı (grafik, paneller,
        // `sk.terminal.canli` nabzı) sıfırdan kuruluyor, ana iş parçacığı geçiş başına ~1–3 sn (Debug)
        // duruyordu; hızlı üç basışta duruşlar art arda bindi, fiyat akarken «ÇEVRİMDIŞI» ve
        // seçilisiz hap göründü, nabız sürücüsü bir an iki kez kayıtlı kaldı. TEK dal = tek kök:
        // mod yalnız parametre olarak değişir (`SKTerminalKoku` › `onChange(of: mod)`).
        case (.terminal, let deger) where SKMod(rawValue: deger) != nil:
            SKTerminalKoku(mod: SKMod(rawValue: deger) ?? .fun)
        // Signal › SK·AI (M1-D I-d): aynı ajan paneli tam ekran + LIVE FLOW + TOKEN REPORT.
        case (.signal, "ai"):
            SKAjanDunyasi()
        default:
            SKBekleyenDunya(dunya: dunya, pilDegeri: pilDegeri)
        }
    }
}

// MARK: - Bekleyen dünya

/// Henüz yazılmamış bir dünyanın kökü. Sahte veri YOK, örnek kart YOK:
/// yalnız dünyanın adı, dürüst "NOT OPEN YET" ve orada YAŞAYACAK
/// çiplerin listesi — yani rayın kendisi, dürüstçe "henüz yok" diyerek.
struct SKBekleyenDunya: View {
    let dunya: SKDunya
    let pilDegeri: String

    /// Rayın ilk çipi bu dünyanın köküdür (plan §0.3).
    private var kok: SKCip {
        dunya.ray(pilDegeri).first
            ?? SKCip(ad: dunya.rawValue, hedef: .henuzYok(dunya.rawValue))
    }

    var body: some View {
        VStack(spacing: normalize(12)) {
            Spacer(minLength: 0)

            Text(AppLocale.t(kok.dilAnahtari, value: kok.ad))
                .rdlYazi(.bolum)
                .skTekSatir()
                .foregroundStyle(Color.rdlMetin)

            Text(AppLocale.t("sk.pending.title", value: "NOT OPEN YET"))
                .rdlYazi(.etiket)
                .skTekSatir()
                .foregroundStyle(Color.rdlSoluk)

            VStack(spacing: normalize(4)) {
                ForEach(dunya.ray(pilDegeri).dropFirst()) { cip in
                    Text(AppLocale.t(cip.dilAnahtari, value: cip.ad))
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlSoluk)
                }
            }
            .padding(.top, normalize(8))

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.rdlZemin)
    }
}
