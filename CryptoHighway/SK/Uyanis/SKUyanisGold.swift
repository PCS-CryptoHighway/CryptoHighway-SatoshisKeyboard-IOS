//
//  SKUyanisGold.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C5c)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Uyanıştaki GOLD: çip (şeridin altında sağda) + uçan gold (sonuç kartından çipe).
//  Sayı yalnız SUNUCUDAN okunur: `GET /users/:id/items?itemCode=GOLD`
//  (`UserRepository.fetchUserItemByCode`, önbelleksiz). İstemci gold
//  hesaplamaz; strike'ın gold'unu sunucu yazar, biz yeniden OKURUZ.
//
//  ═══ NEDEN AYRI DEPO (kök disiplini, not §5) ══════════════════════════════
//  `UserViewModel.goldItem` envanter sayfasından beslenir ve zorla
//  tazelenmez (`SKUstBar` notu). Uyanış kökü bağsızdır; bu depo yalnız
//  yaprakların okuduğu dar bir `@Observable`dır.
//
//  ═══ DÜRÜST BOŞ ═══════════════════════════════════════════════════════════
//  Oturum yoksa (`-skBeat` probe) ya da okuma düşerse `gold == nil` ⇒ sayaç
//  ÇİZİLMEZ; "0" ya da uydurma sayı basılmaz. Uçan gold yalnız sunucunun
//  sonucu `gold > 0` derse ve yeni bakiye okununca uçar.
//

import Combine
import FirebaseAuth
import Observation
import SwiftUI

@MainActor
@Observable
final class SKUyanisGoldDeposu {
    static let ortak = SKUyanisGoldDeposu()

    /// Sunucudaki kullanılabilir gold; `nil` = okunmadı / okunamadı.
    private(set) var gold: Int?
    /// Son artış (uçan gold'un yazısı). Sayaç yerine ulaşınca sıfırlanır.
    private(set) var ucan: Int?
    /// Sayacın KÜRESEL çerçevesi — uçan gold buraya iner. GÖZLENİR: çip ilk
    /// gold'la (0→N) yeni doğar, çerçevesi ancak yerleşimden sonra bilinir;
    /// uçuş yaprağı o an yeniden değerlendirilmeli (orkestra denetimi 10:
    /// `@ObservationIgnored` iken ilk uçuş tesadüfi yeniden çizime bağlıydı).
    /// Yerleşimde bir kez yazılır (`onGeometryChange` yalnız değişince çağırır).
    var sayacCercevesi: CGRect = .zero

    @ObservationIgnored private var abonelik: AnyCancellable?

    private init() {}

    /// Bir kez okur; oturum yoksa ağa çıkmaz (sayaç görünmez).
    func yukle() {
        guard let uid = Auth.auth().currentUser?.uid, APIConfig.adres != nil else { return }
        abonelik = UserRepository.shared.fetchUserItemByCode(userId: uid, itemCode: "GOLD")
            .receive(on: DispatchQueue.main)
            .sink { _ in
                // Sessiz: sayaç çizilmez; bilmediğini söylemek uydurmaktan iyidir.
            } receiveValue: { [weak self] item in
                guard let self else { return }
                // Sunucu cevap verdi, GOLD satırı yok ⇒ 0 (gerçek; uydurma değil).
                // Hata yolu `receiveCompletion`da: orada `gold` nil kalır. Böylece
                // ilk strike'ın gold'u (0→N) da fark olarak uçar (orkestra denetimi 10).
                let yeni = item?.availableQuantity ?? 0
                if let eski = self.gold, yeni > eski { self.ucan = yeni - eski }
                self.gold = yeni
                SKUyanisGunluk.yaz("[skGold] bakiye=\(yeni) uçan=\(String(describing: self.ucan))")
            }
    }

    /// Uçan gold sayaca indi: yazı söner, sayaç son değeri gösterir.
    func ucusBitti() { ucan = nil }
}

// MARK: - Gold çipi

/// Prototip `data-gold-counter` (`Landing.tsx`): şeridin altında sağda, çerçeveli
/// çip — "N gold ⓘ", yalnız `gold > 0`. Rol: SATIR METNİ (üst çubuğun gold çipiyle
/// aynı: sayı + birim, ana metin rengi); çerçeve `border-amber-dim` = kökün
/// köprüsünde `rdlSoluk` (SKUyanisRoot başlığı; orkestra denetimi 9).
struct SKUyanisGoldSayaci: View {
    let depo: SKUyanisGoldDeposu
    /// ⓘ dokunma alanının yukarı kayması (pt). Hesap: çip ⓘ merkezi ≈ 44 pt
    /// (şerit altı 32 + çip yarısı 12), fiyat ⓘ merkezi ≈ 80 pt (şerit 30 +
    /// içerik 32 + satır yarısı 18); 44'lük alanlar 22..66 ↔ 58..102 = 8–12 pt
    /// çakışma. 16 pt kayınca 6..50 ↔ 58..102: 8 pt boşluk.
    static let bilgiDokunmaKaymasi: CGFloat = 16

    var body: some View {
        if let g = depo.gold, g > 0 {
            HStack(spacing: normalize(6)) {
                HStack(spacing: normalize(2)) {
                    Text(verbatim: TrueScale.exact(g, dil: AppLocale.paraDili))
                        .monospacedDigit()
                        .contentTransition(.numericText(value: Double(g)))
                        .animation(RDLMotion.honest(RDLMotion.ceremony, travel: false), value: g)
                    Text(AppLocale.t("sk.birim.gold", value: "gold"))
                }
                .rdlYazi(.satirMetni)
                .skTekSatir()
                .foregroundStyle(Color.rdlMetin)
                // Dokunma alanı YUKARI kayar: çipin ⓘ'si ile hemen altındaki fiyat
                // satırının ⓘ'si aynı sağ kenarda, 44'lük alanları ~12 pt çakışıyordu
                // (orkestra denetimi 9). Glif yerinde; alan çipin üstüne taşar
                // (şeridin ⓘ'si ortada, çakışmaz).
                SKBilgiDugmesi(kimlik: "bar.gold", dokunmaKaymasi: -Self.bilgiDokunmaKaymasi)
                    .frame(height: RDLOlcu.bilgiCapi)
            }
            .padding(.horizontal, normalize(8))
            .padding(.vertical, normalize(4))
            .background(Color.rdlKart.opacity(0.9), in: RoundedRectangle(cornerRadius: normalize(2)))
            .overlay(RoundedRectangle(cornerRadius: normalize(2)).stroke(Color.rdlSoluk, lineWidth: 1))
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { depo.sayacCercevesi = $0 }
            .accessibilityElement(children: .combine)
        }
    }
}

// MARK: - Uçan gold

/// Sonuç kartındaki "+N gold" rozetinden şeritteki sayaca uçan yazı
/// (prototip `FlyingGold`: 700 ms bekler, 750 ms uçar, inince tık + 16 kıvılcım).
struct SKUcanGold: View {
    let depo: SKUyanisGoldDeposu
    /// "+N gold" rozetinin küresel çerçevesi (kalkış noktası).
    let kalkis: CGRect
    @State private var vardi = false
    @State private var gorunur = false

    /// Prototip `FlyingGold`: kalkış gecikmesi 700 ms; uçuş prototipte 750 ms,
    /// bizde kanonun tören temposu (`RDLMotion.ceremony`, 0,9 sn) — süre
    /// alfabesi büyümez (`hareket_dili_guard` H2), sapma yazılı.
    static let beklemeMs = 700
    static let ucusMs = Int(RDLMotion.ceremonySuresi * 1000)

    var body: some View {
        if let n = depo.ucan, kalkis.width > 0, depo.sayacCercevesi.width > 0 {
            let hedef = depo.sayacCercevesi
            Text(verbatim: "+\(n) " + AppLocale.t("sk.birim.gold", value: "gold"))
                .rdlYazi(.rozet)
                .skTekSatir()
                .foregroundStyle(Color.rdlVurguUstu)
                .rdlTusIcBoslugu(.rozet, 8)
                .frame(height: RDLOlcu.rozetYuksekligi)
                .background(Color.rdlVurgu, in: RoundedRectangle(cornerRadius: normalize(2)))
                .scaleEffect(vardi ? 0.6 : 1)
                .position(x: vardi ? hedef.midX : kalkis.midX, y: vardi ? hedef.midY : kalkis.midY)
                .opacity(gorunur ? 1 : 0)
                .allowsHitTesting(false)
                .ignoresSafeArea()
                .task(id: n) {
                    try? await Task.sleep(for: .milliseconds(Self.beklemeMs))
                    guard !Task.isCancelled else { return }
                    gorunur = true
                    withAnimation(RDLMotion.honest(RDLMotion.ceremony)) { vardi = true }
                    try? await Task.sleep(for: .milliseconds(Self.ucusMs))
                    guard !Task.isCancelled else { return }
                    SKSesCalar.ortak.cal(.tick, kazanc: 0.5, perde: 1.4)
                    SKParcacikHavuzu.ortak.yay(.spark, nokta: CGPoint(x: hedef.midX, y: hedef.midY), sayi: 16, guc: 0.8)
                    depo.ucusBitti()
                }
                .accessibilityHidden(true)
        }
    }
}
