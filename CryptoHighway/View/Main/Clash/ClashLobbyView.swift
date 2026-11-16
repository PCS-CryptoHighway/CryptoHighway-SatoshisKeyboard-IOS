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
                // Kuyruk hatası kuyruk kartında, basılan tuşun altında çizilir.
                if let h = vm.hata, vm.hataKaynagi != .kuyruk { hataSatiri(h) }
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(12))
            .padding(.bottom, normalizeHeight(40))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.rdlDerinlik)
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
                .font(.inter(normalize(11), weight: .semibold))
                .tracking(1)
                .foregroundStyle(Color.rdlSolukIkincil)
            Text(AppLocale.t("clash.lobby.subtitle"))
                .font(.inter(normalize(14), weight: .medium))
                .foregroundStyle(Color.rdlMetin)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var kuyrukKarti: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            if vm.queue?.inQueue == true {
                Text(AppLocale.t("clash.queue.searching"))
                    .font(.inter(normalize(12), weight: .semibold))
                    .foregroundStyle(Color.rdlAmberCH)
                // ⚠ ÖLÇÜLEN SAYI, TAHMİN DEĞİL.
                //
                // 🔴 VE BU KURAL BİR SATIR AŞAĞIDA KIRILIYORDU (2026-09-14):
                // `waitedSeconds` ve `windowPoints` modelde `Int?` — sunucu
                // ikisini de ATLAYABİLİR. `?? 0` o boşluğu doldurunca oyuncu
                // kuyrukta **"0s · ±0"** okuyordu: *hiç beklemedin, eşleşme
                // penceresi sıfır puan*. İkisi de yalan ve `monospacedDigit()`
                // yüzünden ikisi de ÖLÇÜLMÜŞ gibi duruyordu.
                //
                // ⇒ Ölçülen ne varsa o yazılır, ölçülmeyen YAZILMAZ. İkisi de
                //   yoksa satır hiç çizilmez — durumu üstteki "aranıyor"
                //   cümlesi zaten taşıyor. Sessizlik, uydurma sayıdan iyidir.
                let olculenler: [String] = [
                    vm.queue?.waitedSeconds.map { SureBirimi.saniye($0) },
                    vm.queue?.windowPoints.map { "±\($0)" },
                ].compactMap { $0 }
                if !olculenler.isEmpty {
                    Text(verbatim: olculenler.joined(separator: " · "))
                        .font(.inter(normalize(11), weight: .regular).monospacedDigit())
                        .foregroundStyle(Color.rdlSolukIkincil)
                }
                Text(AppLocale.t("clash.queue.window.reason"))
                    .font(.inter(normalize(10), weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .fixedSize(horizontal: false, vertical: true)
                CustomButton(
                    title: AppLocale.t("clash.queue.leave"),
                    bgColor: Color.rdlGirdi,
                    textColor: Color.rdlSolukIkincil,
                    action: { hapticFeedback(); vm.kuyruktanCik() }
                )
            } else {
                Text(AppLocale.t("clash.queue.idle"))
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .fixedSize(horizontal: false, vertical: true)
                CustomButton(
                    title: vm.yukleniyor
                        ? AppLocale.t("clash.queue.joining")
                        : AppLocale.t("clash.queue.join"),
                    bgColor: Color.rdlGirdi,
                    textColor: Color.rdlAmberCH,
                    action: { hapticFeedback(); vm.kuyrugaGir() }
                )
                // X348 — KUYRUK DURUMU OKUNMADAN «GİR» BASILMAZ. `vm.queue` ilk `kuyrukDurumu()`
                // cevabına dek `nil`dir ve bu dal o sırada da çizilir: sırada OLAN oyuncu ilk yarım
                // saniyede ikinci kez kuyruğa girebiliyordu. Bilinmeyen hâl = kapalı tuş (aynı tuşun
                // `yukleniyor` deseni; yeni söz yok). Lobide bir okuma DÜŞTÜYSE (hata ekranda yazar) tuş
                // açılır: ekran çıkmaza girmez, sunucu gerçeği cevabında söyler.
                .disabled(vm.yukleniyor || kuyrukBilinmiyor)
            }
            // HATA YERİNDE (Kasa `durumSatiri` emsali): JOIN/LEAVE reddi basılan
            // tuşun hemen altında söylenir — lobinin dibinde, 20 satırlık
            // sıralamanın ardında ekran dışında kalıyordu.
            if let h = vm.hata, vm.hataKaynagi == .kuyruk { hataSatiri(h) }
        }
        .padding(normalizeWidth(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalizeWidth(12)).fill(Color.rdlGirdi)
        )
    }

    /// Kuyruk durumu henüz okunmadı: cevap da yok, hata da. Hata defteri TEK kayıt tutar (son düşen
    /// kaynak öncekini örter), bu yüzden kaynak ayrılmaz: herhangi bir lobi hatası tuşu açar — kuyruk
    /// okuması düşüp üstüne başka bir okuma düşerse tuş kapalı KALMASIN. Nöbet: `x348_perde_itme_guard` yasa L.
    private var kuyrukBilinmiyor: Bool { vm.queue == nil && vm.hata == nil }

    private var aktifMaclarBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(AppLocale.t("clash.active.title"))
                .font(.inter(normalize(10), weight: .semibold))
                .tracking(1)
                .foregroundStyle(Color.rdlSolukIkincil)
            ForEach(vm.aktifMaclar, id: \.id) { m in
                Button {
                    hapticFeedback()
                    router.pushClashMatch(id: m.id)
                } label: {
                    HStack(spacing: normalizeWidth(8)) {
                        Text(AppLocale.t("clash.active.turn"))
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(Color.rdlSolukIkincil)
                        Text(verbatim: "\(m.turn)/6")
                            .font(.inter(normalize(12), weight: .semibold).monospacedDigit())
                            .foregroundStyle(Color.rdlMetin)
                        Spacer()
                        // 🔴 "SIRA SENDE" — sunucunun `youSubmitted`ı; istemci
                        // bunu HESAPLAMAZ, okur. Liste satırı bu alanı TAŞIMAZ
                        // (Server `listClashes`); maçın görünümünden gelir.
                        if ClashSiraSende.goster(vm.macGorunumleri[m.id]) {
                            Text(AppLocale.t("clash.active.yourTurn"))
                                .font(.inter(normalize(10), weight: .semibold))
                                .foregroundStyle(Color.rdlAmberCH)
                        }
                    }
                    .padding(.horizontal, normalizeWidth(12))
                    .padding(.vertical, normalizeHeight(8))
                    // 🔴 KANONİK KABUĞA ÇEKİLDİ (2026-09-15 · hüküm 21.222 · sınıf turu)
                    //    Dolgu ZATEN `Color.kartZemini` idi, elle yazılmış hâli. Kanonu
                    //    KOPYALAYAN kod kanonu ÇAĞIRMIYORSA kanondan yararlanamaz:
                    //    dövülmüş bizote bu yüzeye HİÇ ulaşmıyordu.
                    .cardStyle(cornerRadius: normalizeWidth(8))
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
                .font(.inter(normalize(10), weight: .semibold))
                .tracking(1)
                .foregroundStyle(Color.rdlSolukIkincil)
            // ⚠ SIRALAMA SATIN ALINAMAZ — modun kendi tezi, ve boşluğun sebebi
            // aynı cümlede: koşulsuz, çünkü ikisi de her hâlde doğru.
            Text(AppLocale.t("clash.ladder.reason"))
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(Array(vm.ladder.prefix(20).enumerated()), id: \.element.id) { i, r in
                HStack(spacing: normalizeWidth(8)) {
                    Text(verbatim: "\(i + 1)")
                        .font(.inter(normalize(11), weight: .semibold).monospacedDigit())
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .frame(width: normalizeWidth(22), alignment: .leading)
                    Text(verbatim: String(r.userId.prefix(8)))
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.rdlMetin)
                    Spacer()
                    Text(verbatim: "\(r.points)")
                        .font(.inter(normalize(12), weight: .semibold).monospacedDigit())
                        .foregroundStyle(Color.rdlAmberCH)
                }
                .padding(.vertical, normalizeHeight(4))
            }
        }
    }

    private func hataSatiri(_ h: String) -> some View {
        Text(h)
            .font(.inter(normalize(11), weight: .medium))
            .foregroundStyle(Color.rdlZararCH)
            .fixedSize(horizontal: false, vertical: true)
    }
}
