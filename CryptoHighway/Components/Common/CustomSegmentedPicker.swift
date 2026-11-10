import SwiftUI


//  ═══ MÜHÜR (2026-08-25) — `CustomSegmentedPicker` TİPİ ÇAĞRISIZ ═══
//
//  🔴 MÜHRÜN KAPSAMI TİPTİR, DOSYA DEĞİL — ve bu ayrım aynı gün, bu mührün
//  YANLIŞ UYGULANMASIYLA öğrenildi (2026-08-25, ikinci ölçüm):
//  Bu dosya İKİ tip bildiriyor. `CustomSegmentedPicker` gerçekten çağrısız;
//  ama kardeşi `RoundedSegmentedPicker` **CANLI** —
//  `AvatarSelection.swift:102`, yani AN-0 kayıt zincirinin avatar kategori
//  seçicisi (Robotic/Human/Animal). Mühür yazıldığında muafiyet DOSYAYA
//  uygulandı ve canlı kardeşteki dokunuş da "hiç yaşanmıyor" diye
//  işaretlendi. Yaşanıyordu: oyuncu kayıt olurken ona basıyor.
//  ⇒ İnsanın TİPE verdiği muafiyet, DOSYAYA genişletilince
//    KİMSENİN VERMEDİĞİ bir aftır. Aşağıdaki canlı tetiğin `his:[YOK]`
//    işareti söküldü ve his eklendi.
//
//  KUSUR NEYDİ: `CustomSegmentedPicker` tipinin depoda DIŞ ÇAĞRISI SIFIR — yalnız kendi
//  dosyasında ve `#Preview`ında geçiyor. Hiçbir ekran onu mount etmiyor.
//
//  NASIL BULUNDU: `dokunus_hissi_guard` cırcırı 167'de takılmıştı. Bölge
//  ölçümü `Components/Common`u en yüksek kaldıraçlı yer gösterdi (23 hissiz
//  tetik) — ama kaldıraç sorgusu tersini söyledi: 18 bileşenin DOKUZU
//  çağrısızdı ve o dokuz **13 hissiz tetik** taşıyordu.
//  ⇒ Cırcırın bir kısmı borç değil, ULAŞILAMAYAN KODDU
//    ([[feedback-ham-sayi-yaniltir]]: N'i önce SINIFLANDIR).
//
//  NEDEN HİS EKLENMEDİ: çağrısız bir bileşenin dokunuşu HİÇ YAŞANMIYOR.
//  Ona his eklemek cırcırı düşürür ama oyuncuya hiçbir şey vermez —
//  ölçümü memnun eden, gerçeği değiştirmeyen bir iş olurdu.
//
//  NEDEN SİLİNMEDİ: [[feedback-transform-dont-delete]]. Korunan şey render
//  yolu değil, buradaki KARAR kaydı.
//
//  🔓 GERİ AÇILIRSA ÖN KOŞUL: bir ekran bu tipi mount ettiği ANDA
//  `his:[YOK]` muafiyetleri geçersizdir — dokunuş artık yaşanır ve his
//  gerekir. `olu_bilesen_muafiyeti_guard` tam bunu çiviler: mühürlü tip
//  çağrılır hâle gelirse KIRMIZI.

struct CustomSegmentedPicker: View {
    @Binding var selection: Int
    let items: [String]
    var maxWidth: CGFloat = .infinity
    var backgroundColor: Color = Color.rdlGirdi

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items.indices, id: \.self) { i in
                // Bu tip (`CustomSegmentedPicker`) çağrısız — kardeşi DEĞİL.
                // his:[YOK]
                Button {
                    selection = i
                } label: {
                    Text(LocalizedStringKey(items[i]))
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(Color.rdlMetin)
                        .frame(maxWidth: maxWidth)
                        .padding(.vertical, normalizeHeight(4))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(2))
                                .fill(
                                    selection == i ? Color.rdlVurgu.opacity(0.15) : Color.clear
                                )
                        )
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: normalize(2))
                .fill(backgroundColor)
        )
    }
}

struct RoundedSegmentedPicker: View {
    @Binding var selection: Int
    let items: [String]
    var maxWidth: CGFloat = .infinity
    var backgroundColor: Color = .rdlKart

    @Namespace private var animation

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items.indices, id: \.self) { i in
                // CANLI TETİK — `AvatarSelection` bu tipi mount ediyor.
                // Kategori değişimi bir SEÇİMDİR (Robotic/Human/Animal), o yüzden
                // dosyanın kendi deseni: `.select` + `.selectionChange`.
                Button {
                    SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                    withAnimation(RDLMotion.honest(.spring(response: 0.3, dampingFraction: 0.75)))
                    {
                        selection = i
                    }
                } label: {
                    Text(LocalizedStringKey(items[i]))
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(
                            selection == i
                            ? Color.rdlVurgu
                                : Color.rdlMetin.opacity(0.6)
                        )
                        .frame(maxWidth: maxWidth)
                        .padding(.vertical, normalizeHeight(8))
                        .background(
                            ZStack {
                                if selection == i {
                                    RoundedRectangle(
                                        cornerRadius: normalize(12)
                                    )
                                    .fill(Color.rdlVurgu.opacity(0.2))
                                    .padding(.vertical, normalizeHeight(2))
                                    .padding(.horizontal, normalizeWidth(2))
                                    .matchedGeometryEffect(
                                        id: "SlideBackground",
                                        in: animation
                                    )
                                }
                            }
                        )
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(backgroundColor)
        )
    }
}

#Preview {
    @Previewable @State var selection: Int = 0
    ZStack {
        Color.rdlDerinlik
            .ignoresSafeArea()

        RoundedSegmentedPicker(
            selection: $selection,
            items: ["Robotik", "İnsan", "Hayvan"]
        )
        .padding(.horizontal, normalizeWidth(16))
    }
}
