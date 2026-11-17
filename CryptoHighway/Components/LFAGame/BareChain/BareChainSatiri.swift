//
//  BareChainSatiri.swift
//  CryptoHighway
//
//  ÇIPLAK ZİNCİR SATIRI — ekipman ekranının altında, PLAY'in üstünde
//  (2026-09-12 · 21.17).
//
//  ═══ NİYE BURADA ══════════════════════════════════════════════════════════
//  Yemin KUŞANIMLA ilgilidir ve kuşanımın yönetildiği yer burasıdır. Oyuncu
//  slotlarını burada boşaltır; satır tam o kararın yanında durur ve kararın
//  NE ANLAMA GELDİĞİNİ söyler. Ayrı bir ekrana koymak, yemini kuşanımdan
//  koparmak olurdu.
//
//  ═══ BU BİR CTA DEĞİL ═════════════════════════════════════════════════════
//  PLAY bu ekranın TEK birincil eylemidir. Satır onun yanında ikinci bir
//  hiyerarşi kurmaz: buton değil, bir SATIR — köprü satırının (`equip.
//  collection.bridge`) görsel dilini aynen kullanır. Dokunuşu yalnız yemin
//  notunu açar; hiçbir şey satın almaz, hiçbir şey başlatmaz.
//
//  ═══ SESSİZ HÂL YOKTUR ════════════════════════════════════════════════════
//  Üç hâlin üçü de konuşur — taşıyor · çıplak · gizli. "Gizli" hâli SATIRI
//  HİÇ ÇİZMEZ ve bu bir susma değil bir doğruluk: elinde kuşanılacak hiçbir
//  şey yokken "hiçbir şey kuşanmadan" demek, verilmemiş bir karardan yemin
//  üretmek olurdu (çekirdek `satirDurumu` bunu hükme bağlar).
//
//  ═══ ALTIN NEREDE ═════════════════════════════════════════════════════════
//  Satırın kendisinde ALTIN YOKTUR. Altın yalnız ÇENTİK varken sicil
//  cümlesinde doğar (`sicilAnahtari(centikVar:)` → `altin == true`) ve rengin
//  kararı tek sözlükten gelir (`UnvanMuhruDili`). Yemin bir hedefse altın bir
//  vaat olurdu; yemin TUTULDUĞUNDA kanıttır.
//
//  ═══ HAREKET ══════════════════════════════════════════════════════════════
//  Çekirdek `hareketKarari()` → "SNAP": LFA Play satırlarının kare bütçesi
//  ÖLÇÜLMEDİ (`karne/perf-taban-2026-08-22/OLCUM.md`) ve ölçülmemiş maliyet
//  eklenmez. Durum değişince metin ANINDA değişir; geçiş animasyonu YOK.
//
import SwiftUI

struct BareChainSatiri: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    /// Kuşanılan parça sayısı — `LFAViewModel.equippedItems.count`.
    let kusanilanSayisi: Int
    /// Rozet pasifi (slot 1) — kuşanılı olmasa da etki verir, o yüzden sayılır.
    let rozetPasifi: String?
    /// Kuşanılabilir sahiplik — `LFAViewModel.availableItems.count`.
    let kusanilabilirSahiplik: Int
    /// Çentik defterde var mı (`RekorDefteri` → `vowBareChain`).
    let centikVar: Bool

    @State private var notAcik = false

    private var durum: BareChainSatirDurumu {
        BareChainCekirdegi.satirDurumu(
            canta: BareChainCanta(kusanilabilirSahiplik: kusanilabilirSahiplik),
            sirt: BareChainSirt(kusanilanSayisi: kusanilanSayisi, rozetPasifi: rozetPasifi))
    }

    var body: some View {
        // GİZLİ hâlde satır HİÇ doğmaz — çekirdeğin hükmü.
        if let satirAnahtari = BareChainCekirdegi.satirAnahtari(durum) {
            let ad = BareChainMetin.t("barechain.title")
            let durumMetni = BareChainMetin.t(satirAnahtari)

            // ⚠ `Button`, `.onTapGesture` DEĞİL — `tap_jesti_guard` ilk yazımı
            //   yakaladı ve haklıydı: bu bir KUMANDA (sheet açıyor). Button'la
            //   gelenler süs değil GEREK: basılı-durum, dokunma merdiveni ve
            //   VoiceOver'ın düğme rolü.
            // ⚠ ÜÇ DUYU AYNI KOŞULDAN: `playEnhanced(.select, haptic: .light)`
            //   sesi ve dokunuşu tek çağrıda verir. Sessiz bir kumanda
            //   `dokunus_hissi_guard`ı kırar ve haklı olarak kırar.
            Button {
                SFXManager.shared.playEnhanced(.select, haptic: .light)
                notAcik = true
            } label: {
                HStack(spacing: normalizeWidth(4)) {
                    Text(ad)
                        .tracking(2)
                    Text(verbatim: "·")
                    Text(durumMetni)
                        .tracking(0)
                    Image(systemName: "chevron.right")
                        .font(.monoOlcekli(normalize(7), relativeTo: .caption2, weight: .bold))
                }
                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                .foregroundStyle(Color.rdlSolukIkincil)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(minHeight: normalizeHeight(BareChainCekirdegi.hedefMinPt))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(
                BareChainCekirdegi.erisilebilirlikEtiketi(ad: ad, durumMetni: durumMetni))
            .accessibilityHint(BareChainMetin.t("barechain.row.hint"))
            .sheet(isPresented: $notAcik) {
                BareChainNotu(durum: durum, centikVar: centikVar)
            }
        }
    }
}

/// YEMİN NOTU — bir dokunuş. Ne satar, ne başlatır; ANLATIR.
private struct BareChainNotu: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let durum: BareChainSatirDurumu
    let centikVar: Bool

    @Environment(\.dismiss) private var kapat

    var body: some View {
        let sicil = BareChainCekirdegi.sicilAnahtari(centikVar: centikVar, durum: durum)

        ScrollView {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                Text(BareChainMetin.t("barechain.title"))
                    .font(.interOlcekli(normalize(20), relativeTo: .title2, weight: .bold))
                    .foregroundStyle(Color.rdlMetin)

                // [K] DOKTRİN DAMGASI — iki dilde de EN kalır.
                Text(BareChainMetin.t("barechain.note.mantra"))
                    .rdlYazi(.mantra)
                    .foregroundStyle(Color.rdlMetin.opacity(0.72))

                paragraf("barechain.note.lore")
                paragraf("barechain.note.return")
                paragraf("barechain.note.verify")

                // SİCİL SATIRI — üç hâl de konuşur. Altın YALNIZ çentik varken
                // ve kararı tek sözlükten (`UnvanMuhruDili`) gelir.
                HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(6)) {
                    if sicil.altin {
                        Image(systemName: UnvanMuhruDili.kazanilmisGlif)
                            .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                            .foregroundStyle(UnvanMuhruDili.kazanilmisDolgu)
                    }
                    Text(BareChainMetin.t(sicil.anahtar))
                        .rdlYazi(.bolum)
                        .foregroundStyle(sicil.altin
                                         ? Color.rdlMetin
                                         : Color.rdlSoluk)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(normalize(12))
                .cardStyle()
                .accessibilityElement(children: .combine)
            }
            .padding(normalize(16))
        }
        .presentationDetents([.medium, .large])
        .overlay(alignment: .topTrailing) {
            // Kapanış kendi geri bildirimini TAŞIR: sheet aşağı kayar ve
            // altındaki ekran geri gelir; ayrı ses/dokunuş, oyuncunun ZATEN
            // gördüğü olayı ikinci kez duyururdu. his:[YOK]
            Button { kapat() } label: {
                Image(systemName: "xmark")
                    .font(.monoOlcekli(normalize(12), relativeTo: .footnote, weight: .bold))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .frame(width: normalize(44), height: normalize(44))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private func paragraf(_ anahtar: String) -> some View {
        Text(BareChainMetin.t(anahtar))
            .font(.interOlcekli(normalize(12), relativeTo: .callout, weight: .regular))
            .foregroundStyle(Color.rdlMetin.opacity(0.62))
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
