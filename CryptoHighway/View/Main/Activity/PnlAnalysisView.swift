//
//  PnlAnalysisView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 26.02.2026.
//

import SwiftUI

struct PnlAnalysisView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var pnlStatsVM: PnlStatsViewModel
    @EnvironmentObject var authVM: AuthViewModel
    let columns = [GridItem(.flexible()), GridItem(.flexible())]
    /// X313 G31 (`tur2/90`): `goldValue` bakiyenin GOLD KARŞILIĞIDIR (Server `p1xelScore.service.ts`
    /// `balanceValue / goldPrice`), oyuncunun gold'u değil. GOLD/P1X paritesinin fiyatı yokken (ya da okuma
    /// düşünce) sunucu 0 gönderir: bakiye sıfır değilken 0 bir ölçüm değildir → var olan «—» kalıbı
    /// (`ZeroLaw.unknownTight`); bakiye gerçekten 0 ise söylenmiş sıfır dürüsttür.
    /// X370 · Onay 292 Kalem 3 (HÜKÜM A): biçimleyicinin taktığı işaret (`$`, `%`) bilinmeyende düşer; miktarın NE
    /// olduğunu söyleyen birim kelimesi kalır → «— GOLD» (emsal `ProSearchView.swift:198`, `TerminalCaravanView.swift:539`).
    /// Birimsiz «—» RET (Onay 292 NOT-8). Sesli hâli `goldKarsiligiSesi` (Kalem 2).
    static func goldKarsiligi(_ b: GetPnlAnalysisResponse.PnlAnalysisBalance) -> String {
        if b.goldValue == 0 && b.value != 0 { return ZeroLaw.unknownTight + " GOLD" }
        return "\(TrueScale.exactAmount(b.goldValue, dil: AppLocale.paraDili)) GOLD"
    }

    /// Onay 292 Kalem 2 — bilinmeyen gold karşılığının sesli sözü «GOLD BİLİNMİYOR» / «GOLD UNKNOWN» (kanonik ad +
    /// `ZeroLaw.unknown`); biliniyorsa `nil` (görünen bayt okunur).
    static func goldKarsiligiSesi(_ b: GetPnlAnalysisResponse.PnlAnalysisBalance) -> String? {
        b.goldValue == 0 && b.value != 0 ? "GOLD " + ZeroLaw.unknown : nil
    }

    var body: some View {
        ZStack(alignment: .top) {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            // 🔴 KAYDIRMA BAĞLAMI GERİ GELDİ (2026-09-12). Gövdede yoktu;
            //   içerik bugün sığdığı için kusur görünmüyordu. Kervanda aynı
            //   eksik ölçüldü ve orada kesilen şey PARA YOLUYDU (teklif rayı
            //   ve Premium kartı hiç görünmüyordu). Uyarı metni `safeAreaInset`
            //   ile ekranda ÇİVİLİ kalır; kaydırıcı onun üstüne gelir.
            ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")
                    // X60-550: kabın 16 pt yatay payı başlığa İKİNCİ kez
                    // biniyordu (kendi payı + kap = 32 pt; öteki sayfalarda
                    // 16). Kap payı yalnız içerik sütununa ait → geri al.
                    .padding(.horizontal, -normalizeWidth(16))

                // Authenticity D1 (yasa 1,4) — dekoratif periyot picker'ı
                // kaldırıldı: seçim API'ye hiç gitmiyordu, '24H' seçen kullanıcı
                // all-time sayıları 24 saatlik sanıyordu. Backend period
                // parametresi bağlanana kadar tek dürüst pencere: ALL TIME.
                Text(AppLocale.t("pnl.window.allTime"))
                    .foregroundStyle(Color.rdlSoluk)
                    .rdlYazi(.bolum)
                    .padding(.top, normalizeHeight(20))
                    .padding(.bottom, normalizeHeight(20))

                if let analysis = pnlStatsVM.pnlAnalysis {
                    LazyVGrid(columns: columns, spacing: normalizeHeight(12)) {
                        // SAYI POLİTİKASI §7b.2 (FACT-1 bakiye, FACT-3 PnL) +
                        // §7b.3 R2: burası PERFORMANS SONRASI analiz ekranıdır —
                        // "ledger" register'ı. Eski hâl her dördünü de
                        // `formatToShortNumber` ile kısaltıyordu (12.340,50 →
                        // "12.3K"): bakiyeden ve zarardan rakam siliniyordu.
                        // Artık tam, gruplu, 2 hane.
                        // PARA İŞARETİ (P1XSymbol.swift) — dört kahraman datum
                        // da BİRİMSİZ basıyordu; yanlarındaki GOLD alt satırı
                        // birimliyken oyuncu hangi kabı okuduğunu bilmiyordu.
                        // İşaret ± önekinin ardına girer (markSigned).
                        // TEK FORMATTER (2026-08-12, ADIM 7): Balance
                        // `TrueScale.exact` ile 0 HANE, üç PnL kartı
                        // `exactMoney` ile 2 HANE basıyordu — yan yana duran
                        // dört kahraman datum, iki ondalık lehçesi.
                        // Bakiye de para değeridir; aynı formatter'a çekildi.
                        // `signal:` renk sözleşmesini besler (nötr = bakiye).
                        PnlInfoCard(
                            title: AppLocale.t("pnl.analysis.balance"),
                            value: P1XSymbol.dolar(Double(analysis.data.balance.value), dil: AppLocale.paraDili),
                            description: Self.goldKarsiligi(analysis.data.balance),
                            descriptionSesi: Self.goldKarsiligiSesi(analysis.data.balance)
                        )
                        PnlInfoCard(
                            title: AppLocale.t("pnl.analysis.total"),
                            value: P1XSymbol.dolar(analysis.data.totalPnl.value, dil: AppLocale.paraDili),
                            description: "\(analysisFormatPnl(analysis.data.totalPnl.percentage, dil: AppLocale.paraDili))",
                            signal: analysis.data.totalPnl.value
                        )
                        PnlInfoCard(
                            title: AppLocale.t("pnl.unrealized"),
                            value: P1XSymbol.dolar(analysis.data.unrealizedPnl.value, dil: AppLocale.paraDili),
                            description:
                                "\(analysisFormatPnl(analysis.data.unrealizedPnl.percentage, dil: AppLocale.paraDili))",
                            signal: analysis.data.unrealizedPnl.value
                        )
                        PnlInfoCard(
                            title: AppLocale.t("pnl.realized"),
                            value: P1XSymbol.dolar(analysis.data.realizedPnl.value, dil: AppLocale.paraDili),
                            description:
                                "\(analysisFormatPnl(analysis.data.realizedPnl.percentage, dil: AppLocale.paraDili))",
                            signal: analysis.data.realizedPnl.value
                        )
                    }
                } else if pnlStatsVM.isLoadingPnlAnalysis {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(24))
                } else {
                    // 🔴 ÇARK DURUNCA GERİYE BOŞLUK KALIYORDU (2026-09-15).
                    //
                    // Zincir İKİ daldı: veri varsa ızgara, YÜKLENİRKEN çark.
                    // Üçüncü hâlin — yükleme BİTTİ ve veri YOK — cümlesi
                    // yoktu: çark kayboluyor, ekran boş kalıyordu. Yani
                    // aracın BAŞARISIZLIĞI başarısıyla AYNI ŞEKLE sahipti
                    // (bu deponun 1 numaralı dersi).
                    //
                    // `errorMessagePnlAnalysis` yazılıyordu ama HİÇBİR görünür
                    // dosya okumuyordu (ölçüldü: 0 atıf) — düşüş hem sessiz
                    // hem görünmezdi.
                    //
                    // ⚠ Hata METNİ varsa o basılır (uydurma yok); yoksa
                    //   "bilmiyoruz" denir — ikisi AYNI cümle değildir.
                    EmptyListView(
                        title: ZeroLaw.unknown,
                        subtitle: pnlStatsVM.errorMessagePnlAnalysis
                            ?? AppLocale.t("pnl.analysis.unread"),
                        isError: true,
                        retry: { pnlStatsVM.getPnlAnalysis() }
                    )
                }

                // Authenticity D1 (yasa 1) — yorumlu PositionInfoCard bloğu
                // silindi: açılırsa hardcoded sahte pozisyon listesi canlıya
                // sızacaktı (latent sahte-veri).

                // K-D — KAPANIŞIN TETİKLEYİCİSİ (§6: bu satır boş kalamaz).
                //
                // Bu ekranda ne İLERİ ne görünür GERİ vardı: tab bar gizli
                // (`TabBarHiddenKey = true`), başlıkta geri chevron'u yok,
                // tek çıkış yan menü ya da kenar-çekme jestiydi. Analiz
                // ekranının işi okunup BİR ŞEY YAPILMASIDIR; okuyanı bir
                // sonraki eyleme adıyla çağırır.
                if pnlStatsVM.pnlAnalysis != nil {
                    Button {
                        hapticFeedback()
                        router.navigateToTerminal(.store)
                    } label: {
                        HStack(spacing: normalizeWidth(8)) {
                            Text(LocalizedStringKey("pnl.analysis.cta.terminal"))
                                .rdlYazi(.eylem)
                            Image(systemName: "arrow.right")
                                .font(.system(size: normalize(11), weight: .heavy))
                        }
                        .foregroundStyle(Color.brandCyan)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(12))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(12))
                                .stroke(Color.brandCyan.opacity(0.4), lineWidth: 1)
                        )
                    }
                    .buttonStyle(LFAPressStyle())
                    .padding(.top, normalizeHeight(20))
                }

                Spacer()

                    // 🔴 BEYAN SAYFANIN SONUNDA — READER KARARI (2026-09-15):
                    //    *"kaldıramam dediğin şeyi SAYFANIN SONUNA yaz."* +
                    //    *"beyan ve beyanın yazıldığı kutu KÜTÜK GİBİ duruyor."*
                    //    Metin silinmedi/zayıflamadı; yalnız YERİ değişti.
                    TradingDisclaimerFooter()
                        .padding(.top, normalizeHeight(8))
                        .padding(.bottom, normalizeHeight(16))
                        // X60-550: beyanın kendi 16 pt payı var; kap payı
                        // ikinci kez binince Activity/Pro'dan 16 pt içeride
                        // duruyordu (aynı rol, iki hiza).
                        .padding(.horizontal, -normalizeWidth(16))
            }
            // Authenticity D1 (yasa 3,4) — ölü 'Share' CTA'sı tamamen kaldırıldı:
            // action'ı boştu, ekranın en belirgin butonu ölü pikseldi
            // (erteleme-yok disiplini: ya çalışır ya yoktur).
            .padding(.horizontal, normalizeWidth(16))
            .onAppear {
                pnlStatsVM.getPnlAnalysis()
            }
            }

        }
        // DISCLAIMER SCROLL'UN İÇİNDEN ÇIKTI (2026-08-12, ADIM 7): footer
        // `ScrollView` içeriğinin sonundaydı — yani compliance metni yalnız
        // en dibe kadar kaydıran oyuncuya görünüyordu. `safeAreaInset(.bottom)`
        // onu ekranda sabitler; içerik altına doğru payı kendisi alır.
        .safeAreaInset(edge: .bottom) {
        }
        // Plan §60 — Pro tab post-launch açıldığında otomatik çalışır
        .pageTitle(AppLocale.t("page.pnlAnalysis"))
    }
}

#Preview {
    PnlAnalysisView()
        .environmentObject(PnlStatsViewModel())
}
