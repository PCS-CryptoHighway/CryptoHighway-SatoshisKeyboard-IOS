//
//  DmInboxViewModel.swift
//  CryptoHighway
//
//  DM GELEN KUTUSU — M2c (2026-08-27)
//

import Combine
import Foundation

@MainActor
final class DmInboxViewModel: ObservableObject {
    /// ⚠ TEK KOPYA: rozet ve liste AYNI gerçeği okumalı. İki `@StateObject`
    /// iki istek ve bağlanabilecek tek gerçeğin olmaması demekti (sinyal
    /// ağının kayıtlı dersi).
    static let shared = DmInboxViewModel()

    private init() {
        // 🔴 CANLI ROZET (2026-08-27) — kendi gönderdiğim özelliğin kalan açığı.
        //
        // Gelen kutusu 266'da indi ama `chatMessages` yayınına ABONE DEĞİLDİ:
        // uygulama AÇIKKEN bir DM gelirse rozet ve liste GÜNCELLENMİYORDU.
        // Oyuncu ancak çekmeceyi kapatıp açarsa (60 sn pencere) görürdü — ve
        // bildirim de gitmez, çünkü sunucu onu "çevrimiçi" sayar. Yani mesaj
        // geliyor, hiçbir yerde görünmüyordu.
        RealTimeCenter.shared.chatMessages
            .receive(on: DispatchQueue.main)
            .sink { [weak self] m in self?.canliMesaj(m) }
            .store(in: &cancellables)
    }

    /// Gelen bir DM'i listeye işler.
    ///
    /// ⚠ SAYI SUNUCUDAN GELMEYE DEVAM EDER: buradaki artış yalnız bir ARADIR.
    /// Sonraki `fetch` sunucunun saydığı gerçeği yazar. İstemcinin kendi
    /// saydığı KALICI bir sayaç, bir gün sunucudan ayrışırdı ve hangisinin
    /// doğru olduğunu kimse bilemezdi.
    private func canliMesaj(_ m: ChatMessage) {
        guard m.channel.hasPrefix("dm:") else { return }
        // O an okunan sohbetin sayacı artmaz.
        let okunuyor = (m.channel == acikKanal)

        if let i = threads.firstIndex(where: { $0.channel == m.channel }) {
            let t = threads[i]
            var kopya = threads
            kopya[i] = DmThread(
                channel: t.channel, peerId: t.peerId, peerUsername: t.peerUsername,
                sonMesaj: m.body, sonMesajAt: t.sonMesajAt,
                okunmamis: okunuyor ? t.okunmamis : t.okunmamis + 1
            )
            // En son konuşulan ÜSTE — listenin kendi sırası bu.
            let tasinan = kopya.remove(at: i)
            kopya.insert(tasinan, at: 0)
            threads = kopya
            canliDamga[m.channel] = sira.sonNo()   // X162: uçuştaki liste bu satırı ezmez
        } else {
            // ⚠ BİLİNMEYEN KANAL: eş adını ve gerçek sayacı BİLMİYORUZ.
            // Uydurma bir satır çizmek yerine sunucuya soruyoruz — pencere
            // sıfırlanır ki `fetchIfStale` gerçekten koşsun.
            sonCekim = nil
            fetchIfStale()
        }
    }

    @Published private(set) var threads: [DmThread] = []
    @Published private(set) var yukleniyor = false

    /// Toplam okunmamış — rozet bunu okur.
    var toplamOkunmamis: Int { threads.reduce(0) { $0 + $1.okunmamis } }

    private var sonCekim: Date?
    private var cancellables = Set<AnyCancellable>()
    /// X162: yalnız EN SON çıkan liste isteği yazar.
    private var sira = SKYanitSirasi()
    /// X162: kanal → canlı DM / okundu imi geldiği andaki son istek numarası.
    /// O ve önceki isteklerin yanıtı o satırı ezmez (canlı sayaç ve sıra kalır).
    private var canliDamga: [String: Int] = [:]

    /// Açık olan DM sohbeti — o kanalın sayacı ARTMAZ.
    /// ⚠ `DirectMessageView` zaten okundu imliyor; gelen kutusu aynı kanalı
    /// okunmamış saysaydı rozet, oyuncunun O AN OKUDUĞU mesaj için yanardı.
    private var acikKanal: String?

    /// Sohbet ekranı açılınca/kapanınca bildirilir.
    func sohbetAcildi(channel: String?) { acikKanal = channel }

    /// 60 sn pencere — fırtına üretmez (DailyChallenge/TrueMind emsali).
    func fetchIfStale() {
        if let s = sonCekim, Date().timeIntervalSince(s) < 60 { return }
        fetch()
    }

    func fetch() {
        sonCekim = Date()
        let n = sira.basla()
        yukleniyor = true
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { t in
                DmThreadsService.shared.list(bearerToken: t).mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] c in
                guard let self, self.sira.yazar("", n) else { return }
                self.yukleniyor = false
                // ⚠ HATA SESSİZ DEĞİL AMA GÜRÜLTÜLÜ DE DEĞİL: liste boş kalır,
                // ekran "henüz mesaj yok" der. Uydurma bir sayı basılmaz.
                if case .failure = c { self.threads = [] }
            } receiveValue: { [weak self] r in
                guard let self, self.sira.yazar("", n) else { return }
                // X162: istek çıktıktan SONRA canlı değişen satırlar yerel hâliyle (üstte) kalır.
                let canli = self.threads.filter {
                    SKYanitSirasi.canliKalir(canliDamga: self.canliDamga[$0.channel], yanitNo: n)
                }
                let canliKanal = Set(canli.map(\.channel))
                self.threads = canli + r.data.filter { !canliKanal.contains($0.channel) }
                self.canliDamga = self.canliDamga.filter { $0.value >= n }
            }
            .store(in: &cancellables)
    }

    /// Sohbet açılınca okundu imle — ve listeyi YEREL olarak da düzelt ki
    /// rozet bir sonraki çekime kadar yalan söylemesin.
    func markRead(peerId: String) {
        if let i = threads.firstIndex(where: { $0.peerId == peerId }), threads[i].okunmamis > 0 {
            var kopya = threads
            let t = kopya[i]
            kopya[i] = DmThread(
                channel: t.channel, peerId: t.peerId, peerUsername: t.peerUsername,
                sonMesaj: t.sonMesaj, sonMesajAt: t.sonMesajAt, okunmamis: 0
            )
            threads = kopya
            canliDamga[t.channel] = sira.sonNo()   // X162: uçuştaki liste okundu imini geri almaz
        }
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { t in
                DmThreadsService.shared.markRead(peerId: peerId, bearerToken: t)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { _ in }
            .store(in: &cancellables)
    }
}
