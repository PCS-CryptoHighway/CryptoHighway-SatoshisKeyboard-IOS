//
//  WorldChatParcalari.swift
//  CryptoHighway
//
//  DÜNYA SOHBETİNİN PAYLAŞILAN PARÇALARI (M1-D I-d, 2026-09-27)
//
//  `WorldChatView` (Classic, tam ekran) ile SK terminalinin FUN CHAT paneli
//  AYNI mesaj satırını, aynı yazma şeridini ve aynı moderasyon sayfasını
//  kullanır. Kopya değil, taşıma: `WorldChatView`in gövdesi buradan okur.
//
// ─────────────────────────────────────────────────────────────────────────────
// 🔴 MODERASYON HER YERDE ÜÇÜ BİRDEN (App Store 1.2, UGC): filtre sunucuda;
// rapor + engelleme HER MESAJIN yanında, dokununca. Sohbeti hangi yüzey
// gösterirse göstersin bu üçlü onunla gelir — parçalar bu yüzden BİR yerde.
// ─────────────────────────────────────────────────────────────────────────────

import SwiftUI

/// Bir sohbet satırı: ad (sunucudan) + gövde; dokununca moderasyon sayfası.
struct WorldChatMesajSatiri: View {
    let mesaj: ChatMessage
    let benimId: String
    let sec: (ChatMessage) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            // ⚠ Ad SUNUCUDAN gelir; gelmiyorsa kimliğin ilk 8 hanesi.
            // Uydurma takma ad ÜRETİLMEZ — olmayan bir kişi gösterirdi.
            Text(verbatim: mesaj.senderId == benimId ? "•" : mesaj.displayName)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSolukIkincil)
            // ⚠ `verbatim:` — oyuncu metni ÇEVİRİ ANAHTARI DEĞİLDİR.
            Text(verbatim: mesaj.body)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlMetin)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .onTapGesture {
            // Kendi mesajını raporlamak/engellemek anlamsız — sunucu da reddeder.
            guard mesaj.senderId != benimId else { return }
            hapticFeedback()
            sec(mesaj)
        }
        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
    }
}

/// Yazma şeridi: hata/moderasyon satırı + alan + gönder.
struct WorldChatYazmaSeridi: View {
    @ObservedObject var vm: ChatViewModel
    var yaziyor: FocusState<Bool>.Binding

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            if !vm.bagli {
                // DÜRÜST BAĞLANTI HÂLİ: gönder tuşu NEDEN kapalı — sayı uydurulmaz, durum söylenir.
                Text(AppLocale.t("chat.offline"))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSolukIkincil)
            }
            if let hata = vm.gonderimHatasi {
                Text(hata)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlZararCH)
            }
            if let sonuc = vm.moderasyonSonucu {
                Text(sonuc)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlAmberCH)
            }

            // X276 (EN-TURU S-5): SEND, SK·AI kartının gönder tuşuyla AYNI ROL — aynı bileşen
            // (`SKAksiyonTusu` birincil · `rdlVeri` · 44 pt), aynı alan kutusu (`SKAjanPaneli.girdiSatiri`).
            // Eskiden alanla aynı kutuda düz sistem yazısı amber metindi. Basış haptiği tuşun kendisinde.
            HStack(spacing: normalize(8)) {
                HStack(spacing: 0) {
                    TextField(AppLocale.t("chat.placeholder"), text: $vm.taslak, axis: .vertical)
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlMetin)
                        .focused(yaziyor)
                        .lineLimit(1...3)
                        .onChange(of: vm.taslak) { _, yeni in
                            // Sunucu sınırı 300 — oyuncu 301. karakteri yazıp
                            // GÖNDERDİKTEN sonra öğrenmemeli. Kural yine sunucuda.
                            if yeni.count > ChatViewModel.azamiUzunluk {
                                vm.taslak = String(yeni.prefix(ChatViewModel.azamiUzunluk))
                            }
                        }
                }
                .padding(.horizontal, normalize(8))
                .padding(.vertical, normalizeHeight(8))
                .frame(minHeight: 44)
                .background(Color.rdlGirdi, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
                .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
                SKAksiyonTusu(etiket: AppLocale.t("chat.send"), renk: .rdlVeri,
                              bicim: .birincil, boy: .esnek(asgariYukseklik: 44),
                              acik: !vm.taslak.trimmingCharacters(in: .whitespaces).isEmpty && vm.bagli) {
                    vm.gonder()
                }
                .fixedSize(horizontal: true, vertical: false)
            }
        }
    }
}

/// Rapor / engelle sayfası — içeriğin GÖRÜLDÜĞÜ yerden iki dokunuş.
struct WorldChatModerasyonSayfasi: View {
    @ObservedObject var vm: ChatViewModel
    let mesaj: ChatMessage
    let kapat: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            Text(verbatim: mesaj.body)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlMetin)
                .fixedSize(horizontal: false, vertical: true)

            CustomButton(
                title: AppLocale.t("chat.action.report"),
                bgColor: Color.rdlGirdi,
                textColor: Color.rdlAmberCH,
                action: {
                    vm.raporla(messageId: mesaj.id, reason: AppLocale.t("chat.report.reason"))
                    kapat()
                }
            )

            CustomButton(
                title: AppLocale.t("chat.action.block"),
                bgColor: Color.rdlGirdi,
                textColor: Color.brandRed,
                action: {
                    vm.engelle(userId: mesaj.senderId)
                    kapat()
                }
            )

            Text(AppLocale.t("chat.moderation.note"))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSolukIkincil)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(20))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.rdlDerinlik)
    }
}
