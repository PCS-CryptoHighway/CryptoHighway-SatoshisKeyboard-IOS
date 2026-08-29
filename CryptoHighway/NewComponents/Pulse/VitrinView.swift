//
//  VitrinView.swift
//  CryptoHighway
//
//  VİTRİN — stüdyonun KENDİ GÖZÜ (Görsel Devrim · K17 yasası).
//  ------------------------------------------------------------------
//  K17: dört "olmamış" üst üste geldi çünkü stüdyo KÖR teslim ediyordu.
//  Bu ekran o körlüğün panzehiri: login'siz, ağsız, görsel sistemlerin
//  sahnesi. Yalnız CHW_VITRIN=1 ortam değişkeniyle açılır (normal oyuncu
//  yolu BİREBİR aynı; bayrağı dışarıdan kimse set edemez).
//
//  K17 tanı hasadı (bu sahnede yakalanan gerçek bug'lar):
//   • struct-içi Timer.publish her yeniden çizimde sıfırlanır → senaryo akmaz
//   • TimelineView periodic `from: .now` schedule'ı sonsuz sıfırlar → donma
//   • 42 per-harf .shadow = 42 offscreen yüzey/kare → render donması
//   • sim'de CHHapticEngine/CoreAudio ilk dokunuşu render'ı dondurabilir
//  Dersler HUKUM-DEFTERI K17'de mühürlü.
//

import SwiftUI

struct VitrinView: View {
    /// Sabit zaman çapası — periodic schedule kimliği (`.now` YASAK: her
    /// body'de değişip zamanlayıcıyı sonsuz sıfırlıyordu).
    private static let epoch = Date()

    /// Otomatik numpad senaryosu — ısı merdiveni (küçük→dev artış), buz
    /// merdiveni (silme), uzun sayı, hızlı düşüş; sonra baştan.
    private static let script: [String] = [
        "7", "74", "742", "7429", "74295", "742958", "7429581",
        "742958", "74295", "7429", "742", "74", "7", "",
        "5", "55", "555", "5555", "55555", "555555", "5555555", "55555555",
        "555555", "5555", "55", "",
    ]

    var body: some View {
        // Sahne seçici — CHW_VITRIN=1 kapıyı açar, CHW_VITRIN_SAHNE hangi
        // sahnenin kurulacağını söyler (yoksa PULSE — K17 sahnesi birebir).
        if ProcessInfo.processInfo.environment["CHW_VITRIN_SAHNE"] == "reader" {
            ReaderVitrinSahnesi()
        } else {
            pulseSahnesi
        }
    }

    private var pulseSahnesi: some View {
        ZStack {
            // Gerçek nötr oda — UFUK IZGARASI dahil (kuşanılmamış dünya).
            FocusChamberEnvironment(phase: .idle)

            TimelineView(.periodic(from: Self.epoch, by: 0.55)) { ctx in
                let idx = Int(
                    ctx.date.timeIntervalSinceReferenceDate / 0.55
                ) % Self.script.count

                VStack(spacing: normalizeHeight(14)) {
                    Text(verbatim: "VITRIN · PULSE + ZEMIN")
                        .font(.system(
                            size: normalize(10), weight: .black,
                            design: .monospaced))
                        .tracking(3)
                        .foregroundStyle(Color.textBright.opacity(0.45))

                    TerminalValueCard(
                        valueText: Self.script[idx],
                        baseImageUrl: "",
                        estimatedText: nil,
                        quoteUnit: "P1X"
                    )
                    .padding(.horizontal, normalizeWidth(16))
                }
            }

            // NOT (K17-ek): Uyanış vitrinden BİLEREK çıkarıldı — sim'de yalnız
            // bu sahnede tetiklenen bir render-donması Heisenbug'ı yaşandı
            // (5 izolasyon turu; kod-dengi kopya T5'te çalışıp temiz derleme
            // sonrası dondu → sim-only sınıfı). Tören CİHAZDA kanıtlı çalışır
            // (yönetmen ilk sürümde gördü); görsel doğrulaması cihaz turunda.
        }
    }
}

// MARK: - YAMA 2 · THE READER varyant sahnesi

/// K28 · SEANS PROVASI — usta oyun odasında: FocusChamber (nötr dünya) +
/// ReaderPresence, faz merdiveni otomatik döner (idle→active→ultimate→
/// omegatsu) ki YAKLAŞMA gözle doğrulansın. Statik epoch (K17: `.now`
/// YASAK — schedule kimliği her body'de değişip donduruyordu).
private struct ReaderVitrinSahnesi: View {
    private static let epoch = Date()
    private static let fazlar: [ChamberPhase] = [
        .idle, .active, .ultimate, .omegatsu,
    ]

    var body: some View {
        // countdown_kadans nöbeti: sabit `by: ≥1sn` periodic YASAK (geri
        // sayım kusuru sınıfı). Faz indeksi .animation saatinden türetilir —
        // 4Hz tazeleme, vitrin-only maliyet.
        TimelineView(.animation(minimumInterval: 0.25)) { ctx in
            let idx = Int(
                ctx.date.timeIntervalSince(Self.epoch) / 1.8
            ) % Self.fazlar.count
            let faz = Self.fazlar[idx]
            ZStack {
                FocusChamberEnvironment(
                    phase: faz, neutralWorld: true, readerPresence: true)
                VStack {
                    Text(verbatim: "VITRIN · THE READER SEANSTA · FAZ \(idx)")
                        .font(.system(
                            size: normalize(10), weight: .black,
                            design: .monospaced))
                        .tracking(3)
                        .foregroundStyle(Color.textBright.opacity(0.45))
                        .padding(.top, normalizeHeight(70))
                    Spacer()
                    // K32 — RITUAL sigil provası (sabit 12 gün; gerçek veri
                    // oyunda TrueMind zincirinden gelir).
                    RitualSigil(streak: 12)
                        .frame(
                            width: normalizeWidth(96),
                            height: normalizeWidth(96))
                        .padding(.bottom, normalizeHeight(120))
                }
            }
        }
    }
}

#Preview {
    VitrinView()
}
