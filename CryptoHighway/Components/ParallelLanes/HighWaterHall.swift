//
//  HighWaterHall.swift
//  CryptoHighway
//
//  HIGH WATER — beş ölçünün salonu (2026-09-11 · 21.6).
//
//  ═══ NİYE VAR ═════════════════════════════════════════════════════════════
//  `ParallelLanesReading` çekirdeği 2026-09-11'de yazıldı, nöbetlendi,
//  mutasyonla sınandı — ve HİÇBİR YERDEN ÇAĞRILMADI. Yani kural koda indi,
//  oyuncuya inmedi: Reader'ın "ürettiğin hiçbirisi yok oyunda, deneyimleyemiyorum"
//  cümlesinin ölçülmüş karşılığı tam olarak buydu (dış çağrı sayımı: 0).
//  Bu dosya o çekirdeğin YÜZEYİDİR.
//
//  ═══ NE ANLATIR ═══════════════════════════════════════════════════════════
//  Beş ölçü, beşi de KİŞİSEL EN YÜKSEK: combo · zincir · APS tepe · oynama ·
//  gün nöbeti. Hiçbiri düşmez — "yüksek su izi" bir hatıra değil, taşa
//  kazınmış bir çizgidir. Her ölçü için üç hâlden biri basılır:
//    · ÖLÇÜLMEDİ  → "0" bir başarı değil bir BOŞLUKTUR, sayı basılmaz
//    · SONRAKİ    → şimdi · sonraki basamak · kalan mesafe
//    · TEPE       → bu ölçüde bir sonraki sayı yok
//  Üçünün de kararı ÇEKİRDEKTEDİR (`ParallelLanesReading.rung`); bu dosya
//  hesap yapmaz, yalnız çizer.
//
//  ═══ SATILMAZ ═════════════════════════════════════════════════════════════
//  Bu salonda satın alınabilecek hiçbir şey yoktur ve boş durumu bunu
//  AÇIKÇA söyler ("There is nothing here to buy"). Basamak atlatan bir ürün
//  yok; tek yol oynamak.
//
//  ═══ HAREKET ══════════════════════════════════════════════════════════════
//  SIFIR animasyon. Cihaz taban ölçümü KIRMIZI (karne/perf-taban-2026-08-22)
//  ve ölçülmemiş maliyet eklenmez. Sözleşmede tasarlanan tek atış
//  (`RDLMotion.reveal` sınıfı basamak varışı) cihaz önce/sonra örneğiyle
//  iner — `ÖLÇÜM BORCU`.
//
import SwiftUI

struct HighWaterHall: View {
    /// Beş ölçü — değerleri ÇAĞIRAN verir, bu dosya veri kaynağı bilmez.
    let olculer: [HighWaterMeasure]

    // Ölçekli tipografi ORTAM OKUMASI ister; okunmazsa punto DONAR.
    @Environment(\.dynamicTypeSize) private var dinamikTip

    /// Kanonik yönlendirici — boş durumun kapısı buradan çıkar.
    @EnvironmentObject private var router: MainFlowRouter

    /// Reduce Motion — kayma SIFIRLANIR; opaklık `honest` kapısından geçer.
    @Environment(\.accessibilityReduceMotion) private var azHareket
    /// Tek atışlık varış. `onAppear`de bir kez true olur ve bir daha dönmez —
    /// tekrar YOK, durdurulacak döngü YOK.
    @State private var varildi = false


    /// Ölçü anahtarı → SF Symbol. İçerik paketinin `ikon` alanının aynası.
    private func ikon(_ anahtar: String) -> String {
        switch anahtar {
        case "combo":  return "scope"
        case "chains": return "link"
        case "aps":    return "bolt.fill"
        case "plays":  return "circle.hexagongrid.fill"
        case "watch":  return "flame.fill"
        default:       return "circle"
        }
    }

    private var bosMu: Bool { ParallelLanesReading.hallIsEmpty(olculer) }
    private var mantraKazanildi: Bool { ParallelLanesReading.mantraEarned(olculer) }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            baslikBlogu
            if bosMu {
                bosDurum
            } else {
                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    // VARIŞ — tek atış, YALNIZ opaklık (+6pt), tavan 6×35 ms.
                    // Sevk edilmiş sınıf: `KanitRafiView` ve `SicilKaidesi`
                    // bugün canlıda aynı satırı çalıştırıyor.
                    ForEach(Array(olculer.enumerated()), id: \.element.key) { indeks, olcu in
                        olcuSatiri(olcu)
                            .opacity(varildi ? 1 : 0)
                            .offset(y: azHareket ? 0 : (varildi ? 0 : 6))
                            .animation(
                                RDLMotion.honest(RDLMotion.reveal.delay(RDLMotion.staggerDelay(indeks))),
                                value: varildi
                            )
                    }
                }
                ikizNotu
            }
            if mantraKazanildi { mantraSatiri }
        }
        .padding(normalize(12))
        .cardStyle()
        .onAppear { varildi = true }
    }

    // MARK: - Başlık

    private var baslikBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(ParallelLanesMetin.t("highwater.title"))
                .rdlYazi(.bolum)
                .foregroundStyle(Color.rdlMetin)

            Text(ParallelLanesMetin.t("highwater.subtitle"))
                .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Ölçü satırı

    /// Bir ölçü: glif · başlık · basamak okuması. Değer basılırken ölçünün
    /// KENDİ biçimi kullanılır (`%d COMBO`) — sayı ile birim asla ayrışmaz.
    private func olcuSatiri(_ olcu: HighWaterMeasure) -> some View {
        let okuma = ParallelLanesReading.rung(for: olcu)
        return HStack(alignment: .top, spacing: normalizeWidth(8)) {
            Image(systemName: ikon(olcu.key))
                .font(.glifOlcekli(normalize(14), relativeTo: .caption, weight: .semibold))
                .foregroundStyle(renk(okuma))
                .frame(width: normalizeWidth(20), alignment: .center)

            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                Text(basligi(olcu, okuma))
                    .rdlYazi(.bolum)
                    .foregroundStyle(renk(okuma))

                Text(okumaCumlesi(okuma))
                    .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
                    .foregroundStyle(Color.rdlMetin.opacity(0.6))
                    .fixedSize(horizontal: false, vertical: true)

                Text(ParallelLanesMetin.t("highwater.measure.\(olcu.key).desc"))
                    .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(sesliCumle(olcu, okuma))
    }

    /// Ölçülmemiş ölçü NÖTR kalır: altın yalnız gerçekten ulaşılmış bir
    /// basamağın dilidir, bir vaadin değil.
    private func renk(_ okuma: RungReading) -> Color {
        switch okuma {
        case .notMeasured, .bilinmiyor: return Color.brandMuted
        case .next, .top: return Color.brandGold
        }
    }

    /// Başlık — ölçülmemişse SAYI BASILMAZ. "0 COMBO" bir kazanım gibi
    /// görünür; oysa orada henüz bir çizgi yoktur.
    private func basligi(_ olcu: HighWaterMeasure, _ okuma: RungReading) -> String {
        if case .notMeasured = okuma {
            return ParallelLanesMetin.t("highwater.rung.notmeasured")
        }
        // Okunmadı — sayı da "ölçülmedi" sözü de yok (okunamaz rolü).
        if case .bilinmiyor = okuma { return ZeroLaw.unknownTight }
        return ParallelLanesMetin.cogul("highwater.measure.\(olcu.key).title", olcu.value)
    }

    private func okumaCumlesi(_ okuma: RungReading) -> String {
        switch okuma {
        case .notMeasured:
            return ParallelLanesMetin.t("highwater.rung.notmeasured")
        case .bilinmiyor:
            return ZeroLaw.unknown
        case let .next(now, next, toGo):
            return ParallelLanesMetin.tf("highwater.rung.next", "\(now)", "\(next)", "\(toGo)")
        case .top:
            return ParallelLanesMetin.t("highwater.rung.top")
        }
    }

    private func sesliCumle(_ olcu: HighWaterMeasure, _ okuma: RungReading) -> String {
        if case let .next(now, next, toGo) = okuma {
            // Blok 132 (A6) — şablon 4 yer tutucu ister; `%1$@` ölçünün başlığıdır
            // (öteki dallardaki `basligi + ". " + …` ile aynı söz). Eksik argüman
            // `String(format:)`ta tanımsız bellek okuyordu.
            return ParallelLanesMetin.tf("highwater.a11y.rung", basligi(olcu, okuma),
                                         "\(now)", "\(next)", "\(toGo)")
        }
        // "—" sesli okunmaz; ölçünün açıklaması + yokluğun sözü.
        if case .bilinmiyor = okuma {
            return ParallelLanesMetin.t("highwater.measure.\(olcu.key).desc") + ". " + ZeroLaw.unknown
        }
        return basligi(olcu, okuma) + ". " + okumaCumlesi(okuma)
    }

    // MARK: - İkiz not (gün nöbeti)

    /// En uzun nöbet ile ŞİMDİKİ nöbet ayrı sayılardır ve tahtada farklı
    /// davranırlar. Bu satır o ayrımı söyler — iki ekranda iki farklı şey
    /// sanılmasın.
    private var ikizNotu: some View {
        Text(ParallelLanesMetin.t("highwater.twin"))
            .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
            .foregroundStyle(Color.rdlSolukIkincil)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - Mantra (KAZANILIR)

    /// Mantra satın alınmaz: beş ölçünün HEPSİNDE bir basamak gerekir
    /// (`ParallelLanesReading.mantraEarned`). Tek eksende değil, hepsinde bir iz.
    private var mantraSatiri: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            // [K] — kazanılmış mantra ÇEVRİLMEZ; TR tablosunda bilerek yok,
            // çözücü EN yedeğe düşer.
            Text(ParallelLanesMetin.t("highwater.mantra"))
                .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .medium))
                .foregroundStyle(Color.rdlAltinMetin.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)

            Text(ParallelLanesMetin.t("highwater.mantra.earnedby"))
                .rdlYazi(.mantra)
                .foregroundStyle(Color.rdlSolukIkincil)
        }
        .padding(.top, normalizeHeight(2))
    }

    // MARK: - Boş durum (DÖRT PARÇA)

    /// glif · başlık · SEBEP · kapı. Kapı LFA'ya çıkar: ilk basamağın tek
    /// yolu oynamaktır ve sebep cümlesi bunu açıkça söyler.
    private var bosDurum: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Image(systemName: "water.waves")
                .font(.glifOlcekli(normalize(18), relativeTo: .caption, weight: .light))
                .foregroundStyle(Color.brandMuted.opacity(0.6))

            Text(ParallelLanesMetin.t("highwater.rung.notmeasured"))
                .rdlYazi(.bolum)
                .foregroundStyle(Color.brandMuted)

            // SEBEP — ilk basamağın nasıl kazanıldığı ve burada satılık bir
            // şey OLMADIĞI aynı cümlede yazılı.
            Text(ParallelLanesMetin.t("highwater.empty"))
                .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)

            // KAPI — oynamanın yapıldığı yer. Boş durum çıkmaz olamaz.
            // Rota kanonik yönlendiriciden geçer; bu dosya hedef görünümü
            // ADIYLA bilmez (bilseydi her yeniden adlandırma burayı kırardı).
            Button {
                // ÜÇ DUYU: kapıya basmak parmakta da duyulur. Kutlama DEĞİL
                // bir GEÇİŞ — ses yok, yalnız temasın onayı.
                HapticManager.fire(.soft)
                router.pushLFAPlay()
            } label: {
                HStack(spacing: normalizeWidth(4)) {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.glifOlcekli(normalize(10), relativeTo: .caption2, weight: .semibold))
                    Text(ParallelLanesMetin.t("highwater.empty.cta"))
                        .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .black))
                        .skHarfAraligi(1)
                        .skTekSatir()
                }
                .foregroundStyle(Color.inkOnGold)
                .padding(.horizontal, normalizeWidth(12))
                .padding(.vertical, normalizeHeight(6))
                .background(Capsule().fill(Color.brandGold))
                .frame(minHeight: 44)
            }
            .buttonStyle(LFAPressStyle())
            .padding(.top, normalizeHeight(2))
        }
    }
}
