//
//  SKM3KokIskeleti.swift
//  CryptoHighway · Satoshi's Keyboard · M3 yüzeylerinin BOŞ KÖKÜ (I4-K)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  M3'ün on yüzeyi (Arcade · Events · Manipulation · Token Launch · Legend ·
//  Council · Vote · Hall of Champions · Transparency · Invite & Gift) bugün
//  bir ÇİPTEN ulaşılan gerçek bir köke sahip. Kökün içi bu iskelettir:
//  ekranın adı, ⓘ sayfası (`<grup>.page`, ev Server) ve TEK SATIR durum.
//
//  ═══ DURUM ZORUNLU (TF 2009 K1) ═══════════════════════════════════════════
//  Plan §0.3: *"her şey gerçek … bağlantı yoksa OFFLINE"*. Eskiden `durum`
//  varsayılanı `.offline`tı ve dokuz kök hiç sormadan "ÇEVRİMDIŞI" yazıyordu
//  (sunucu açıkken). Artık VARSAYILAN YOK: çağıran durumu kendi modülünün
//  ucuna sorar (`SKM3KokYoklamasi`) — 404 `.kapali`, boş cevap `.bos`, kayıt
//  `.acik`, bağlantı yoksa `.offline`, hesap isteyen cevap (401 · 409/403
//  hesap kodu) `.hesap`, cevap yoldayken `.soruluyor`.
//  Örnek kart, sahte havuz, "yakında" nesri YOK. Nöbet:
//  `tools/numbers/sk_kok_durum_guard.py`.
//  KAPALI KÖK (KARAR 167 · #231): `.kapali` hâlinde satırın altında TEK yön
//  düğmesi (`SKKapaliYonDugmesi`) — rayın ilk açık çipi, yoksa Pro kökü.
//
//  ⚠ KİLOMETRE TAŞI OYUNCUYA ÇİZİLMEZ (`sk_insaatci_notu_guard`): hangi
//    dilimin dolduracağı yalnız bu yorumda yaşar.
//

import SwiftUI

/// Kökün veri hâli. Üçüncü hâl (veri var) iskelet değil, ekranın kendisidir.
enum SKM3KokDurumu {
    /// İstek yolda; cevap henüz gelmedi.
    case soruluyor
    /// İstek atılamadı ya da sunucuya ulaşılamadı (adres · ağ · 5xx). Yerel
    /// oturum yoksa `.hesap` (KARAR 93, Blok 240).
    case offline
    /// Sunucu cevap verdi, gösterilecek kayıt yok (0 oyuncu).
    case bos
    /// Sunucu cevap verdi ama modül bu sunucuda açık değil (404: bayrak kapalı).
    case kapali
    /// Sunucu cevap verdi ama bu uç bağlı hesap ister (401 · 409 `ACCOUNT_REQUIRED`
    /// · 403 `ACCOUNT_LINK_REQUIRED`, Blok 210). Bağlantı VAR, modül AÇIK:
    /// OFFLINE ya da "açık değil" demek yalan olur — onaylı hesap cümlesi.
    case hesap
    /// Sunucu cevap verdi, isteği kabul etmedi (tanınmayan 4xx; KARAR 97): bağlantı VAR, modül AÇIK —
    /// OFFLINE yalan olur. Satır `sk.m3.durum.istekReddi` (BÜYÜK HARF kök ailesi, Onay 212; 4xx-satiri-3).
    case istekReddi
    /// 429: sunucu sınırladı, istek İŞLENMEDİ — bağlantı VAR, modül AÇIK; biraz sonra aynı istek geçer
    /// (Server `app.ts` iki kalkanı da 429 döner). Ret değil, bekleme: ayrı hâl (Onay 213 notu, `sk-m3-sinirli`).
    /// Satır KAPILI: `sk.m3.durum.sinirli` (Server→iOS `sk.*` yönü, denetim 215; Onay 218) katalogda yoksa
    /// bugünkü ret satırı — anahtar gelince kendiliğinden açılır, yeni kod gerekmez.
    case sinirli
    /// Sunucu cevap verdi, kayıt var (ekranı bu kökte henüz çizilmiyor).
    case acik

    /// Tek satır durum — katalogdan (`sk.m3.durum.*`, EN + TR).
    var metin: String {
        switch self {
        case .soruluyor: return AppLocale.t("sk.m3.durum.soruluyor", value: "CONNECTING…")
        case .offline: return AppLocale.t("sk.m3.durum.offline", value: "OFFLINE · NOT CONNECTED")
        case .bos:     return AppLocale.t("sk.m3.durum.bos", value: "EMPTY · NO ENTRIES YET")
        case .kapali:  return AppLocale.t("sk.m3.durum.kapali", value: "NOT OPEN ON THIS SERVER")
        case .hesap:   return AppLocale.t("sk.paket.hata.hesap", value: "Connect your account with Apple or Google first.")
        case .istekReddi: return AppLocale.t("sk.m3.durum.istekReddi", value: "REQUEST NOT ACCEPTED")
        case .sinirli:
            // Kapı: anahtar yoksa `t` anahtarın KENDİSİNİ döner (NSLocalizedString davranışı) — o zaman ret satırı.
            let m = AppLocale.t(Self.sinirliAnahtar)
            return m == Self.sinirliAnahtar || m.isEmpty ? SKM3KokDurumu.istekReddi.metin : m
        case .acik:    return AppLocale.t("sk.m3.durum.acik", value: "CONNECTED · OPEN ON THIS SERVER")
        }
    }

    /// 429 satırının anahtarı (Server `sk.*` sözlüğü yazar; iOS aynadan okur). EN yedeği YOK: yedek kapıyı
    /// delerdi — anahtar gelmeden İngilizce satır her dilde görünürdü.
    static let sinirliAnahtar = "sk.m3.durum.sinirli"
}

/// Dürüst 4xx satırı (KARAR 97 · dürüst 4xx satırı nöbeti `sk_4xx_satiri`, 2026-11-02): sunucuya ULAŞILDI, isteği
/// kabul etmedi — «OFFLINE» ya da «ulaşılamadı» demek yalan olur. Yeni anahtar yok: katalogdaki `errors.http.badRequest`
/// (öteki 4xx) ve `errors.backend.rateLimited` (429 — Server `app.ts` iki kalkanı da 429 döner: `networkShieldLimiter` ·
/// `authenticatedUserLimiter`; her uç alabilir), EN+TR. Train/Terminal (`SKTrainHatasi` · `SKTerminalHatasi`) aynı
/// anahtarları taşır; modül hataları (`SKLfkHatasi` … `SKEventHatasi`) satırı BURADAN okur (rol kuralı: aynı rol, tek
/// kaynak). Kök hâli ailesi (`sk.m3.durum.*`, BÜYÜK HARF) bu satırı taşımaz: `SKM3KokDurumu.istekReddi` (4xx-satiri-3).
/// EN yedekleri de burada (Z7): anahtar tek kaynak, yedek ikinci kopya değil — Events tuple'ı buradan okur.
enum SKIstekReddiSatiri {
    static let anahtar = "errors.http.badRequest"
    static let sinirliAnahtar = "errors.backend.rateLimited"
    /// Öteki 4xx (405 · 418 · 422 · tanınmayan kodlu 400/403/409 …): sunucu reddetti, bir şey değişmedi.
    static let enYedek = "Invalid request"
    static let sinirliEnYedek = "Too many attempts. Give it a minute and try again."
    static var metin: String { AppLocale.t(anahtar, value: enYedek) }
    /// 429: sunucu sınırladı; istek İŞLENMEDİ — bekleyen kimlik (deneme · açılış · vuruş) KALIR, aynı kimlikle yeniden.
    static var sinirliMetin: String { AppLocale.t(sinirliAnahtar, value: sinirliEnYedek) }
}

/// 429 sonrası TEK yeniden sorma (Onay 219 Z1, `sk-m3-sinirli` d1): satır «BİR DAKİKA BEKLE» der — ekran da bir
/// dakika sonra kendini bir kez daha sorar. DÖNGÜ YOK (ikinci 429 satırı bırakır; ekrana dönüş yeniden başlatır):
/// kalkan dolmuşken ısrar kovayı yeniden doldurur. Bekleme görevin içindedir — ekran kapanınca iptal olur, istek atılmaz.
/// Arada başka bir yol (öne geliş · çekip yenileme) sorup hâli değiştirdiyse sorulmaz. Tüketiciler: M3 kök yoklaması
/// (dokuz kök + BOARDS) · BOARDS tahtası + kesim kayıtları · Train kökü · Streak.
enum SKSinirliYenidenSorma {
    static let bekleSn: Double = 60

    @MainActor
    static func birKez(_ halaSinirli: () -> Bool, _ sor: () async -> Void) async {
        guard halaSinirli() else { return }
        try? await Task.sleep(for: .seconds(bekleSn))
        guard !Task.isCancelled, halaSinirli() else { return }
        await sor()
    }
}

struct SKM3KokIskeleti: View {
    /// Başlığın dil anahtarı — çipin kendi anahtarı (`sk.cip.*`/`sk.cekmece.*`),
    /// ikinci bir ad doğmaz.
    let dilAnahtari: String
    let baslik: String
    /// ⓘ sayfası (`arcade.page` gibi). Katalogda yoksa ⓘ çizilmez; `nil` =
    /// sayfası henüz sunucuda doğmamış yüzey (M4 BTC FALL: `btcfall.*` S5-d'nin).
    let bilgi: String?
    /// Varsayılan YOK (TF 2009 K1): sormayan kök "çevrimdışı" diyemez.
    let durum: SKM3KokDurumu
    /// Kökün kendi yolu (rayda çipse) — kapalıyken yön düğmesi kendine gitmesin
    /// (KARAR 167 · #231). Dünya kökü (KEYBOARD · LEGEND) `nil`.
    var yol: SKYol? = nil
    /// İtilen ekran kendi başlığını yazar; dünya kökü (Legend) yazmaz —
    /// başlığı SK üst çubuğu taşır.
    var itilen: Bool = true
    /// Dünya İÇİNDE açılan ray çipi (M3 · I4-A `SKRayKoku`): kök bayrağı
    /// açıksa ekran itilmemiştir, başlığı ray taşır — `itilen` ne derse desin.
    @Environment(\.skKabukIcinde) private var kabukIcinde

    var body: some View {
        if itilen && !kabukIcinde {
            icerik.pageTitle(AppLocale.t(dilAnahtari, value: baslik))
        } else {
            icerik
        }
    }

    /// Kaydırma bağlamı KÖKÜN kendisindedir (`ScrollView { SKM3KokIskeleti }`),
    /// `kaydirma_baglami_guard` itilen hedefi dosyasında ölçer; I4-A/B/C/D
    /// iskeletin yerine ekranı koyunca bağlam yerinde kalır.
    /// Kart = `SKYuzeyKarti` (M1-E E-1, iki katman kuralı): başlık + ⓘ
    /// sarmalayıcının; gövde yalnız tek satır durum — nesir yok.
    private var icerik: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            SKYuzeyKarti(baslik: baslik, dilAnahtari: dilAnahtari, bilgi: bilgi) {
                SKYuzeyDurumu(metin: durum.metin)
                // KARAR 167 (2): kapalı kök çıkmaz sokak olmaz — TEK düğme, açık bir yere.
                if durum == .kapali { SKKapaliYonDugmesi(kendi: yol) }
            }
        }
        .padding(normalize(12))
        .padding(.bottom, AltSeritAcikligi.pay)
    }
}

extension View {
    /// M3 köklerinin zemini — tek yer.
    func skM3KokZemini() -> some View {
        self.background(Color.rdlZemin)
    }
}
