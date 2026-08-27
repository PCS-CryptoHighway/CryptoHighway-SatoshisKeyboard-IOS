//
//  ClashLobbyView.swift
//  CryptoHighway
//
//  CLASH LOBİSİ — kuyruk · aktif maçlar · sıralama (M4f, 2026-08-27)
//

// ─────────────────────────────────────────────────────────────────────────────
// 🔴 BU EKRAN BİR VAAT TAŞIMAZ. Bekleme süresi TAHMİN EDİLMEZ ("~30 sn içinde
// eşleşirsin" gibi bir cümle YOKTUR) çünkü o sayı bugün ölçülemiyor: kuyrukta
// kaç kişi olduğu nüfusa bağlı ve nüfus 44. Uydurma bir bekleme süresi, tam
// olarak `feedback_language_tone`'un yasakladığı tutulmayan vaattir.
//
// Söylenen tek şey ÖLÇÜLEN şey: kaç saniyedir beklendiği ve eşleşme
// penceresinin ne kadar genişlediği — ikisi de sunucudan gelir.
// ─────────────────────────────────────────────────────────────────────────────

import SwiftUI

struct ClashLobbyView: View {
    @StateObject private var vm = ClashViewModel()
    @EnvironmentObject var router: MainFlowRouter

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: normalizeHeight(16)) {
                baslik
                kuyrukKarti
                if !vm.aktifMaclar.isEmpty { aktifMaclarBlogu }
                siralamaBlogu
                if let h = vm.hata { hataSatiri(h) }
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(12))
            .padding(.bottom, normalizeHeight(40))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.colorTabBar)
        .onAppear {
            vm.katalogYukle()
            vm.kuyrukDurumu()
            vm.fetchAktifMaclar()
            vm.fetchLadder()
        }
        // Eşleşme dürtüsü gelince maça GEÇ — oyuncunun bir şeye basması
        // gerekmez; kuyruğa girmek zaten "beni maça sok" demektir.
        .onChange(of: vm.eslesenMacId) { _, yeni in
            guard let id = yeni else { return }
            vm.eslesmeTuketildi()
            SFXManager.shared.playEnhanced(.win, haptic: .successPop)
            router.pushClashMatch(id: id)
        }
    }

    private var baslik: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(AppLocale.t("clash.lobby.title"))
                .font(.dmSans(normalize(11), weight: .semibold))
                .tracking(1.2)
                .foregroundStyle(.colorTextMutedDark2)
            Text(AppLocale.t("clash.lobby.subtitle"))
                .font(.inter(normalize(15), weight: .medium))
                .foregroundStyle(.colorTextDark)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var kuyrukKarti: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(10)) {
            if vm.queue?.inQueue == true {
                Text(AppLocale.t("clash.queue.searching"))
                    .font(.dmSans(normalize(12), weight: .semibold))
                    .foregroundStyle(.colorPrimary2)
                // ⚠ ÖLÇÜLEN SAYI, TAHMİN DEĞİL.
                Text(verbatim: "\(vm.queue?.waitedSeconds ?? 0)s · ±\(vm.queue?.windowPoints ?? 0)")
                    .font(.dmSans(normalize(11), weight: .regular).monospacedDigit())
                    .foregroundStyle(.colorTextMutedDark2)
                Text(AppLocale.t("clash.queue.window.reason"))
                    .font(.dmSans(normalize(10), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark2)
                    .fixedSize(horizontal: false, vertical: true)
                CustomButton(
                    title: AppLocale.t("clash.queue.leave"),
                    bgColor: .colorSurfaceDark,
                    textColor: .colorTextMutedDark2,
                    action: { hapticFeedback(); vm.kuyruktanCik() }
                )
            } else {
                Text(AppLocale.t("clash.queue.idle"))
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2)
                    .fixedSize(horizontal: false, vertical: true)
                CustomButton(
                    title: vm.yukleniyor
                        ? AppLocale.t("clash.queue.joining")
                        : AppLocale.t("clash.queue.join"),
                    bgColor: .colorSurfaceDark,
                    textColor: .colorPrimary2,
                    action: { hapticFeedback(); vm.kuyrugaGir() }
                )
                .disabled(vm.yukleniyor)
                .opacity(vm.yukleniyor ? 0.6 : 1)
            }
        }
        .padding(normalizeWidth(14))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalizeWidth(12)).fill(Color.colorSurfaceDark)
        )
    }

    private var aktifMaclarBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(AppLocale.t("clash.active.title"))
                .font(.dmSans(normalize(10), weight: .semibold))
                .tracking(1.1)
                .foregroundStyle(.colorTextMutedDark2)
            ForEach(vm.aktifMaclar, id: \.id) { m in
                Button {
                    hapticFeedback()
                    router.pushClashMatch(id: m.id)
                } label: {
                    HStack(spacing: normalizeWidth(8)) {
                        Text(AppLocale.t("clash.active.turn"))
                            .font(.dmSans(normalize(11), weight: .medium))
                            .foregroundStyle(.colorTextMutedDark2)
                        Text(verbatim: "\(m.turn)/6")
                            .font(.dmSans(normalize(12), weight: .semibold).monospacedDigit())
                            .foregroundStyle(.colorTextDark)
                        Spacer()
                        // 🔴 "SIRA SENDE" — sunucunun `youSubmitted`ı; istemci
                        // bunu HESAPLAMAZ, okur.
                        if !m.youSubmitted {
                            Text(AppLocale.t("clash.active.yourTurn"))
                                .font(.dmSans(normalize(10), weight: .semibold))
                                .foregroundStyle(.colorPrimary2)
                        }
                    }
                    .padding(.horizontal, normalizeWidth(12))
                    .padding(.vertical, normalizeHeight(10))
                    .background(
                        RoundedRectangle(cornerRadius: normalizeWidth(8))
                            .fill(Color.colorBlack.opacity(0.2))
                    )
                }
                .buttonStyle(LFAPressStyle())
            }
        }
    }

    /// SIRALAMA bölümü — **`.isEmpty` DALI YOK.**
    ///
    /// 🔴 İKİ NÖBETİN ÇELİŞKİSİNDEN DOĞDU VE ÜÇÜNCÜ YAZIMDA ÇÖZÜLDÜ:
    ///  ① `EmptyListView` kullandım → ölçüm karesi kusuru gösterdi
    ///     (`karne/probe/clash.png`, 2026-08-28): **"KUYRUĞA GİR" tek ekranda
    ///     İKİ KEZ** — biri kuyruk kartında, biri boş durumda.
    ///  ② Düğmesiz bir `emptyState` yazdım → `bos_durum_altin_standart_guard`
    ///     haklı olarak *"glif yok, kapı yok"* dedi. İki nöbet BİLEREK bağlı:
    ///     bir şeye "boş durum" adını verirsen dört-parça yasası uygulanır.
    ///  ③ Ve ikinci yazımda yorumum *"dalı kaldırdım"* diyordu ama dal HÂLÂ
    ///     oradaydı — yorum kodu taklit etti, bugün dördüncü kez.
    ///
    /// Çözüm düğmeyi taklit etmek değil, **sebebi KOŞULSUZ söylemek**: satır
    /// iki hâlde de doğru ("sıralamayı biten maçlar doldurur") ve `ForEach`
    /// boşken zaten hiçbir şey çizmez. Ne gizli boş durum kalır, ne çıkmaz —
    /// birincil CTA hemen yukarıda. Emsal: `ClashMatchView.satir`.
    private var siralamaBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(AppLocale.t("clash.ladder.title"))
                .font(.dmSans(normalize(10), weight: .semibold))
                .tracking(1.1)
                .foregroundStyle(.colorTextMutedDark2)
            // ⚠ SIRALAMA SATIN ALINAMAZ — modun kendi tezi, ve boşluğun sebebi
            // aynı cümlede: koşulsuz, çünkü ikisi de her hâlde doğru.
            Text(AppLocale.t("clash.ladder.reason"))
                .font(.dmSans(normalize(10), weight: .regular))
                .foregroundStyle(.colorTextMutedDark2)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(Array(vm.ladder.prefix(20).enumerated()), id: \.element.id) { i, r in
                HStack(spacing: normalizeWidth(8)) {
                    Text(verbatim: "\(i + 1)")
                        .font(.dmSans(normalize(11), weight: .semibold).monospacedDigit())
                        .foregroundStyle(.colorTextMutedDark2)
                        .frame(width: normalizeWidth(22), alignment: .leading)
                    Text(verbatim: String(r.userId.prefix(8)))
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                    Spacer()
                    Text(verbatim: "\(r.points)")
                        .font(.dmSans(normalize(12), weight: .semibold).monospacedDigit())
                        .foregroundStyle(.colorPrimary2)
                }
                .padding(.vertical, normalizeHeight(4))
            }
        }
    }

    private func hataSatiri(_ h: String) -> some View {
        Text(h)
            .font(.dmSans(normalize(11), weight: .medium))
            .foregroundStyle(.red)
            .fixedSize(horizontal: false, vertical: true)
    }
}
