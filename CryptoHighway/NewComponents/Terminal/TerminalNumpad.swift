//
//  TerminalNumpad.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI

public struct TerminalNumpadAction {
    public let title: String
    public let action: () -> Void
    
    public init(title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }
}

// Helper Model for Keypad
enum KeypadItem: Identifiable {
    case text(String)
    case icon(String)

    var id: String {
        switch self {
        case .text(let str): return str
        case .icon(let str): return str
        }
    }
}

struct TerminalNumpad: View {
    @Binding var input: String
    /// Allowed max value for numpad input (integer-only).
    var maxValue: Int = 0
    
    var maxButton: TerminalNumpadAction?
    var percent75Button: TerminalNumpadAction?
    var percent50Button: TerminalNumpadAction?
    /// X401 KARAR (4) B: kesir hanesi. 0 (varsayılan) = TUTAR: yalnız tam sayı, ayraç tuşu «yalnız tam sayı» der (ADIM-6
    /// [3], bugünkü davranış). > 0 = FİYAT (Item Terminal Sanal $ fiyatı, 2): ayraç bir kez, en çok bu kadar hane. Metin
    /// içte nokta ayraçlı tek kanonik biçim (`SKTusTakimiGirdisi`); ekranda tuş etiketi uygulama dilinin ayracı (X386).
    var ondalikHane: Int = 0

    // Grid Columns
    private let columns = [
        GridItem(.flexible(), spacing: normalizeWidth(8)),
        GridItem(.flexible(), spacing: normalizeWidth(8)),
        GridItem(.flexible(), spacing: normalizeWidth(8)),
        GridItem(.flexible(), spacing: normalizeWidth(8)),
    ]

    // Data
    /// Ondalık tuşunun KİMLİĞİ (görünen adı değil). X386: kimlik ve etiket
    /// aynı `","` literaliydi → EN ekranda da virgül basılıyordu (kaynak ne
    /// cihaz yereli ne uygulama diliydi: sabit). Etiket artık uygulama
    /// dilinin ondalık ayracı (KARAR 52 b: TR «,» · EN «.»), tek kaynak
    /// `SKParaDili.ondalik` — sayfanın tutarlarıyla (`SKSanalDolar`) aynı.
    static let ondalikKimlik = "DECIMAL"

    /// Tuşun EKRANDA görünen adı. Kimlik (`.text("CLEAR")`) sabittir;
    /// `handleTap` switch'i ona bakar. MAX ve yüzdeler [K]/sayı → aynen.
    private func keyLabel(_ str: String) -> String {
        if str == Self.ondalikKimlik { return AppLocale.paraDili.ondalik }
        return str == "CLEAR" ? AppLocale.t("terminal.numpad.clear") : str
    }

    private var keypadData: [[KeypadItem]] {
        let maxTitle = maxButton?.title ?? "MAX"
        let p75Title = percent75Button?.title ?? SKSayi.bps(7_500, dil: AppLocale.paraDili, hane: 0...0)   // EN 75% · TR %75 (KARAR 52 i)
        let p50Title = percent50Button?.title ?? SKSayi.bps(5_000, dil: AppLocale.paraDili, hane: 0...0)

        return [
            [.text(maxTitle), .text("1"), .text("2"), .text("3")],
            [.text(p75Title), .text("4"), .text("5"), .text("6")],
            [.text(p50Title), .text("7"), .text("8"), .text("9")],
            [.text("CLEAR"), .text(Self.ondalikKimlik), .text("0"), .icon("delete.left.fill")],
        ]
    }

    var body: some View {
        LazyVGrid(columns: columns, spacing: normalizeHeight(8)) {
            ForEach(keypadData.flatMap { $0 }, id: \.id) { item in
                Button {
                    // 🔴 HER RAKAM SESSİZDİ (2026-08-23). Bu ekranın EN YOĞUN
                    // dokunuşu: miktar yazmak. Hissiz bir tuş takımı, yazının
                    // ekrana geçip geçmediğini ancak GÖZLE doğrulatır — oyuncu
                    // her rakamdan sonra yukarı bakar. Seçim hissi (impact değil)
                    // çünkü rakam bir onay değil bir SEÇİMDİR.
                    SFXManager.shared.haptic(.selectionChange)
                    handleTap(item)
                } label: {
                    ZStack {
                        RoundedRectangle(
                            cornerRadius: normalize(getItemRadius(item))
                        )
                        .fill(getBackgroundColor(for: item))
                        // "Dökme tuş" kenarı — aksiyon tuşlarında 0.5pt hairline
                        // (düz boya değil, kesilmiş kenar; statik, state'siz).
                        .overlay(
                            RoundedRectangle(
                                cornerRadius: normalize(getItemRadius(item))
                            )
                            .strokeBorder(
                                Color.rdlVurgu.opacity(hasHairline(item) ? 0.12 : 0),
                                lineWidth: 0.5
                            )
                        )

                        switch item {
                        case .text(let str):
                            // Machined-key tipografisi — rakamlar tabular
                            // (optik merkez sabit), aksiyonlar mikro-caps.
                            // DİL: `str` KİMLİKTİR (`handleTap` switch'i onunla
                            // eşleşir) — çevrilemez. Yalnız ETİKET çevrilir.
                            Text(keyLabel(str))
                                .font(
                                    .inter(
                                        normalize(isActionBtn(str) ? 13 : 32),   // X60: ölçekli — ham 32 SE'de son sırayı alt barın altına itiyordu
                                        weight: isActionBtn(str) ? .bold : .medium
                                    )
                                )
                                .monospacedDigit()
                                .tracking(isActionBtn(str) ? 1.2 : 0)
                                .foregroundStyle(textColor(for: str))

                        case .icon(let iconName):
                            Image(systemName: iconName)
                                .font(
                                    .system(
                                        size: normalize(18),
                                        weight: .semibold
                                    )
                                )
                                .foregroundStyle(Color.rdlVurgu)
                        }
                    }
                    // X60: tuş yüksekliği yazıdan geliyordu (~38 pt) — 44 pt dokunma tabanı, dört sıra eşit.
                    .frame(minHeight: 44)
                }
                .buttonStyle(LFAPressStyle())
                .disabled(isDisabled(item))
                .opacity(isDisabled(item) ? 0.35 : 1)
            }
        }
    }

    // MARK: - Helpers

    /// Hairline kenar alan yüzeyler — aksiyon tuşları + delete.
    private func hasHairline(_ item: KeypadItem) -> Bool {
        switch item {
        case .text(let str): return isActionBtn(str)
        case .icon: return true
        }
    }

    private func isActionBtn(_ str: String) -> Bool {
        let maxTitle = maxButton?.title ?? "MAX"
        let p75Title = percent75Button?.title ?? SKSayi.bps(7_500, dil: AppLocale.paraDili, hane: 0...0)   // EN 75% · TR %75 (KARAR 52 i)
        let p50Title = percent50Button?.title ?? SKSayi.bps(5_000, dil: AppLocale.paraDili, hane: 0...0)
        return [maxTitle, p75Title, p50Title, "CLEAR"].contains(str)
    }

    private func getItemRadius(_ item: KeypadItem) -> CGFloat {
        // X60: tek ızgarada tek köşe — silme tuşu 16, ötekiler 12 idi (aynı rol, iki şekil).
        return 12
    }

    private func isDisabled(_ item: KeypadItem) -> Bool {
        // ADIM-6 [3] — ondalık tuşu artık .disabled DEĞİL: sessiz ölü tap yerine
        // sebep söyleyen tap (görünüm textColor'da zaten soluk). Grid aynen.
        return false
    }

    private func textColor(for str: String) -> Color {
        if str == Self.ondalikKimlik { return .rdlMetin }
        return isActionBtn(str) ? Color.rdlVurgu: .rdlMetin
    }

    private func getBackgroundColor(for item: KeypadItem) -> Color {
        // Ortak kullanılan özel renk (Cyan/Teal benzeri renk ve opacity)
        let actionColor = Color.rdlVurgu.opacity(0.05)

        switch item {
        case .text(let str):
            // Eğer aksiyon butonuysa (MAX, %75 vs.) renkli, değilse şeffaf
            if isActionBtn(str) {
                return actionColor
            } else {
                return .clear
            }

        case .icon:
            // Silme butonu (Icon) her zaman renkli olacak
            return actionColor
        }
    }

    private func handleTap(_ item: KeypadItem) {
        // 14.1 · oyuncunun kapattığı titreşim burada da susar (ayar kapısı).
        if SFXManager.shared.hapticEnabled {
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
        }
        
        switch item {
        case .text(let str):
            handleTextTap(str)
        case .icon:
            backspace()
        }
    }

    private func handleTextTap(_ str: String) {
        let maxTitle = maxButton?.title ?? "MAX"
        let p75Title = percent75Button?.title ?? SKSayi.bps(7_500, dil: AppLocale.paraDili, hane: 0...0)   // EN 75% · TR %75 (KARAR 52 i)
        let p50Title = percent50Button?.title ?? SKSayi.bps(5_000, dil: AppLocale.paraDili, hane: 0...0)
        
        if str == maxTitle {
            if let action = maxButton?.action {
                action()
            } else {
                setValue(maxValue)
            }
            return
        }
        
        if str == p75Title {
            if let action = percent75Button?.action {
                action()
            } else {
                setValue(Int(Double(maxValue) * 0.75))
            }
            return
        }
        
        if str == p50Title {
            if let action = percent50Button?.action {
                action()
            } else {
                setValue(Int(Double(maxValue) * 0.50))
            }
            return
        }
        
        switch str {
        case "CLEAR":
            input = "0"
        case Self.ondalikKimlik:
            // X401 KARAR (4) B: fiyat kipinde ayraç yazılır (ikinci ayraç yok sayılır).
            if let sonraki = SKTusTakimiGirdisi.ayracEkle(input, ondalikHane: ondalikHane) {
                input = sonraki
                return
            }
            // ADIM-6 [3] — ondalık kapalı; tuş nedenini TEK ATIŞ söyler
            // (her tap'te toast spam'i değil — oturum başına bir kez).
            if !NumpadCommaNotice.shown {
                NumpadCommaNotice.shown = true
                HapticManager.fire(.warning)
                NotificationCenter.default.post(
                    name: .showInAppToast,
                    object: nil,
                    userInfo: [
                        "title": AppLocale.t("trade.numpad.wholeTitle"),
                        "message": AppLocale.t("trade.numpad.wholeBody"),
                        "icon": "number",
                        "color": "8AA0AA",
                    ]
                )
            }
        default:
            // digits only
            if let digit = Int(str), (0...9).contains(digit) {
                appendDigit(str)
            }
        }
    }

    /// X401 KARAR (4) B: düzenleme saf kuralda (`SKTusTakimiGirdisi`). `ondalikHane == 0` eski tam sayı yolunun aynısıdır;
    /// fiyat kipinde cent'li metin «0»a düşmez (eskiden `Int("12.34")` → 0: +% sonrası ilk rakam / silme fiyatı siliyordu).
    private func appendDigit(_ digit: String) {
        guard let rakam = digit.first else { return }
        input = SKTusTakimiGirdisi.rakamEkle(input, rakam, ondalikHane: ondalikHane)
    }

    private func backspace() {
        input = SKTusTakimiGirdisi.sil(input, ondalikHane: ondalikHane)
    }

    private func setValue(_ value: Int) {
        // Clamp kaldırıldı — kullanıcı yazdığı her sayıyı görür. Trade submit
        // anında final validation NewTerminalViewModel.executeInstantTrade'da
        // yapılır (yetersiz bakiye / market kapasitesi vs).
        input = String(max(value, 0))
    }

}

#Preview {
    ZStack {
        Color.rdlZemin
            .ignoresSafeArea()
        VStack {
            NewActionButton(name: "Test")
            TerminalNumpad(input: .constant("123"))
               
        }
        .padding(.horizontal, normalizeWidth(16))
    }

}


/// ADIM-6 [3] — ondalık tuşu bildirimi oturum başına tek atış (spam yasağı).
enum NumpadCommaNotice { @MainActor static var shown = false }
