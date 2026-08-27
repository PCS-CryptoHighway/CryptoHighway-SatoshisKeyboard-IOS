//
//  RiftView.swift
//  CryptoHighway
//
//  MINERIFT — CO-OP DERİNLİK KOŞUSU (M5f, 2026-08-28)
//

// ─────────────────────────────────────────────────────────────────────────────
// 🔴 EKRAN HİÇBİR ŞEY HESAPLAMAZ. Derinlik, direnç, kalan, sonraki anahtar,
// bekleme süresi — hepsi sunucudan. Burada tek bir formül yoktur.
//
// 🔴 VE DERİNLİK KADRONUNDUR, SENİN DEĞİL. Bu modun tezi budur: havuz TÜM
// aktif katılımcıların madenciliğidir. "Ne kadarı benden" ayrı bir satır ve
// ikisi asla aynı sayıda gösterilmez — birleştirmek, tek kişilik bir oyunmuş
// gibi göstermek olurdu.
//
// ⚠ GRIND GERÇEK KALIR, HIZLANDIRICI SATILMAZ (LFA yasasının kardeşi). Bu
// ekranda hiçbir "hızlandır" kapısı yoktur ve olmayacaktır.
// ─────────────────────────────────────────────────────────────────────────────

import SwiftUI

struct RiftView: View {
    @StateObject private var vm = RiftViewModel()
    @EnvironmentObject var router: MainFlowRouter

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: normalizeHeight(14)) {
                baslik
                if let s = vm.state {
                    derinlikKarti(s)
                    kadroSatiri(s)
                    kazButonu(s)
                } else {
                    girisKarti
                }
                anahtarBlogu
                if let h = vm.hata {
                    Text(h)
                        .font(.dmSans(normalize(11), weight: .medium))
                        .foregroundStyle(.red)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(12))
            .padding(.bottom, normalizeHeight(40))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.colorTabBar)
        .onAppear {
            // ⚠ SIRA: önce AKTİF ODA. Oyuncu bir rift açıp çıktıysa buraya
            // dönünce koşusuna devam etmeli — "RIFT AÇ" gösterip 409 yedirmek
            // bir çıkmazdır (ölçüldü, bayrak açıldıktan sonra).
            vm.devamEt()
            vm.anahtarlariOku()
            #if DEBUG
            // 🔬 Kare nöbeti — koşunun İÇİNİ ölçmenin tek yolu (Release'de yok).
            if ProcessInfo.processInfo.arguments.contains("-riftProbeRun") {
                vm.kareIcinKosuKur()
            }
            #endif
        }
    }

    private var baslik: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(AppLocale.t("rift.title"))
                .font(.dmSans(normalize(11), weight: .semibold))
                .tracking(1.2)
                .foregroundStyle(.colorTextMutedDark2)
            Text(AppLocale.t("rift.subtitle"))
                .font(.inter(normalize(15), weight: .medium))
                .foregroundStyle(.colorTextDark)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var girisKarti: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(10)) {
            Text(AppLocale.t("rift.enter.reason"))
                .font(.dmSans(normalize(11), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2)
                .fixedSize(horizontal: false, vertical: true)
            CustomButton(
                title: vm.yukleniyor
                    ? AppLocale.t("rift.enter.opening")
                    : AppLocale.t("rift.enter.cta"),
                bgColor: .colorSurfaceDark,
                textColor: .colorPrimary2,
                action: { hapticFeedback(); vm.odaKur(tier: nil) }
            )
            .disabled(vm.yukleniyor)
            .opacity(vm.yukleniyor ? 0.6 : 1)
        }
        .padding(normalizeWidth(14))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: normalizeWidth(12)).fill(Color.colorSurfaceDark))
    }

    private func derinlikKarti(_ s: RiftState) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(alignment: .lastTextBaseline, spacing: normalizeWidth(6)) {
                Text(AppLocale.t("rift.depth"))
                    .font(.dmSans(normalize(9), weight: .semibold))
                    .tracking(1.0)
                    .foregroundStyle(.colorTextMutedDark2)
                Text(verbatim: "\(s.depth)")
                    .font(.dmSans(normalize(34), weight: .semibold).monospacedDigit())
                    .foregroundStyle(.colorPrimary2)
                Spacer()
                // 🔴 SONRAKİ ANAHTAR — yoksa satır HİÇ ÇİZİLMEZ. "—" ya da 0
                // yazmak, olmayan bir hedefi varmış gibi gösterirdi.
                if let k = s.nextKeyDepth {
                    Text(String(format: AppLocale.t("rift.nextKey"), k))
                        .font(.dmSans(normalize(10), weight: .semibold))
                        .foregroundStyle(.colorTextMutedDark2)
                }
            }
            // İlerleme — sunucunun verdiği iki sayıdan, formülsüz.
            let gecilen = max(0, s.resistance - s.remaining)
            ProgressView(value: Double(gecilen), total: Double(max(1, s.resistance)))
                .tint(.colorPrimary2)
            Text(String(format: AppLocale.t("rift.remaining"), s.remaining, s.resistance))
                .font(.dmSans(normalize(10), weight: .regular).monospacedDigit())
                .foregroundStyle(.colorTextMutedDark2)
        }
        .padding(normalizeWidth(14))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: normalizeWidth(12)).fill(Color.colorSurfaceDark))
    }

    private func kadroSatiri(_ s: RiftState) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            // 🔴 İKİ SAYI AYRI: kadronun toplamı ve senin katkın. Birleştirmek,
            // co-op bir modu tek kişilikmiş gibi göstermek olurdu.
            Text(String(format: AppLocale.t("rift.crew"), s.activePlayers, s.pooled))
                .font(.dmSans(normalize(11), weight: .medium).monospacedDigit())
                .foregroundStyle(.colorTextDark)
            Text(String(format: AppLocale.t("rift.yours"), s.yourMined))
                .font(.dmSans(normalize(10), weight: .regular).monospacedDigit())
                .foregroundStyle(.colorTextMutedDark2)
        }
    }

    private func kazButonu(_ s: RiftState) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            if s.status == "RUNNING" {
                CustomButton(
                    title: vm.bekliyor ? AppLocale.t("rift.mine.wait") : AppLocale.t("rift.mine"),
                    bgColor: .colorSurfaceDark,
                    textColor: vm.bekliyor ? .colorTextMutedDark2 : .colorPrimary2,
                    action: { hapticFeedback(); vm.kaz() }
                )
                .disabled(vm.bekliyor)
                .opacity(vm.bekliyor ? 0.6 : 1)
                // ⚠ SESSİZ KAPI OLMAZ: buton kapalıysa oyuncu NEDEN kapalı
                // olduğunu okumalı — ve süre SUNUCUNUN söylediği süredir.
                if vm.bekliyor {
                    Text(String(format: AppLocale.t("rift.mine.cooldown"), s.mineCooldownMs))
                        .font(.dmSans(normalize(10), weight: .regular).monospacedDigit())
                        .foregroundStyle(.colorTextMutedDark2)
                }
            } else {
                CustomButton(
                    title: AppLocale.t("rift.start"),
                    bgColor: .colorSurfaceDark,
                    textColor: .colorPrimary2,
                    action: { hapticFeedback(); vm.basla() }
                )
            }
            // ⚠ GRIND GERÇEK KALIR: hızlandırıcı YOK ve bu yazılı.
            Text(AppLocale.t("rift.grind.honest"))
                .font(.dmSans(normalize(10), weight: .regular))
                .foregroundStyle(.colorTextMutedDark2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var anahtarBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(AppLocale.t("rift.keys.title"))
                .font(.dmSans(normalize(10), weight: .semibold))
                .tracking(1.1)
                .foregroundStyle(.colorTextMutedDark2)
            // Sebep KOŞULSUZ — boş da dolu da doğru (Clash lobisinin dersi).
            Text(AppLocale.t("rift.keys.reason"))
                .font(.dmSans(normalize(10), weight: .regular))
                .foregroundStyle(.colorTextMutedDark2)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(vm.keys?.keys ?? [], id: \.earnedAt) { k in
                HStack(spacing: normalizeWidth(6)) {
                    Image(systemName: "key.fill")
                        .font(.system(size: normalize(9), weight: .semibold))
                        .foregroundStyle(.colorPrimary2)
                    Text(verbatim: k.tier)
                        .font(.dmSans(normalize(11), weight: .semibold))
                        .foregroundStyle(.colorTextDark)
                    Spacer()
                }
                .padding(.vertical, normalizeHeight(3))
            }
        }
    }
}
