//
//  TermsOfUseSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 23.01.2026.
//

import SwiftUI

struct TermsOfUseSheet: View {
    @Environment(\.dismiss) var dismiss
    var body: some View {
        ZStack {
            Color.colorTabBar
                .ignoresSafeArea()
            
            VStack(spacing: 0){
                Arrow_Header(title: "") {
                    dismiss()
                }
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: normalizeHeight(16)) {
                        
                        // MARK: - Header Section
                        Group {
                            Text("Kullanım Şartları ve Koşulları")
                                .font(.inter(normalize(24), weight: .bold))
                                .foregroundStyle(.colorTextDark)
                            
                            Text("Son Güncelleme: 23.01.2026")
                                .font(.inter(normalize(12), weight: .regular))
                                .foregroundStyle(.colorTextMutedDark2)
                                .padding(.bottom, normalize(8))
                            
                            Divider()
                                .overlay(.colorTextMutedDark2.opacity(0.2))
                        }
                        
                        // MARK: - Sections 1-3
                        Group {
                            termSection(
                                number: "1.",
                                title: "GİRİŞ VE TARAFLAR",
                                content: "Bu Kullanım Şartları ve Koşulları (\"Şartlar\"), PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ (\"Şirket\") tarafından geliştirilen ve işletilen CryptoHighway mobil uygulamasının (\"Uygulama\" veya \"Hizmet\") kullanımını düzenler.\n\nUygulamayı indirerek, hesap oluşturarak veya kullanarak; bu Şartları ve Gizlilik Politikamızı okuduğunuzu, anladığınızı ve kabul ettiğinizi beyan edersiniz."
                            )
                            
                            termSection(
                                number: "2.",
                                title: "HİZMETİN TANIMI VE OYUN YAPISI",
                                content: "CryptoHighway, kullanıcıların simüle edilmiş bir ortamda borsa ve kripto para ticari deneyimi yaşamalarını sağlayan, çeşitli mini oyunlar ve aktiviteler içeren bir mobil simülasyon oyunudur.\n\nUygulama içerisinde iki temel sanal birim bulunmaktadır: \"Gold\" ve \"USD\" (Sanal Dolar). Kullanıcılar bu birimleri oyun içi aktivitelerle kazanabilir veya uygulama içi satın alma yoluyla edinebilirler. Bu birimler, oyun içindeki kaldıraçlı borsa simülasyonunda işlem yapmak ve oyun içi öğeler (Itemler) satın almak için kullanılır."
                            )
                            
                            termSection(
                                number: "3.",
                                title: "SANAL VARLIKLAR, SANAL PARA VE MÜLKİYET",
                                content: """
                                A. Gerçek Parasal Değeri Yoktur
                                Uygulama içindeki "USD", "Gold" ve cüzdan bakiyesinde gösterilen herhangi bir kripto para birimi (Bitcoin/BTC, Ethereum/ETH vb. karşılıkları); tamamen kurgusal, oyun içi sanal değerlerdir. Bu birimlerin gerçek dünyada bir nakdi karşılığı, yatırım değeri veya kripto para borsalarında bir geçerliliği YOKTUR.

                                B. BTC/Kripto Gösterimi Hakkında Önemli Bildirim
                                Uygulama içerisindeki cüzdanınızda, toplam varlığınızın Bitcoin (BTC) veya diğer kripto para birimleri cinsinden karşılığını görebilirsiniz. Bu gösterim sadece simülasyon ve görsel amaçlıdır. Kullanıcı, bu gösterimin kendisine gerçek bir Bitcoin veya kripto para mülkiyeti kazandırmadığını, Şirket'in kullanıcı adına herhangi bir gerçek kripto para saklamadığını kabul eder.

                                C. Nakde Çevrilemez (No Cash-Out)
                                Uygulama içerisinde kazanılan veya satın alınan hiçbir Sanal Para veya Sanal Eşya; gerçek paraya, gerçek kripto paraya veya herhangi bir menkul kıymete dönüştürülemez. Uygulama dışına transfer edilemez, iade edilemez ve satılamaz.

                                D. Lisans Hakkı
                                Kullanıcının gerçek parayla yaptığı uygulama içi satın alımlar, kullanıcıya yalnızca ilgili sanal içerikleri Uygulama dahilinde kullanması için sınırlı, geri alınabilir ve devredilemez bir lisans hakkı sağlar. Mülkiyet hakları daima Şirket'e aittir.
                                """
                            )
                        }
                        
                        // MARK: - Sections 4-6
                        Group {
                            termSection(
                                number: "4.",
                                title: "BORSA SİMÜLASYONU VE FİNANSAL UYARILAR",
                                content: """
                                A. Yatırım Tavsiyesi Değildir
                                Uygulama içerisindeki grafikler, piyasa hareketleri, kaldıraçlı işlemler ve borsa simülasyonu sadece EĞLENCE amaçlıdır. Uygulama, herhangi bir yatırım danışmanlığı, finansal tavsiye veya aracılık hizmeti sunmamaktadır.

                                B. Gerçek Risk Yoktur
                                Simülasyon ortamında yapılan işlemler (kâr veya zarar), kullanıcının gerçek dünyadaki mali durumunu etkilemez. Buradaki başarı, gerçek borsalarda başarılı olunacağının garantisi değildir.
                                """
                            )
                            
                            termSection(
                                number: "5.",
                                title: "KULLANICI HESABI VE YASAKLI FAALİYETLER",
                                content: """
                                A. Hesap Güvenliği
                                Kullanıcı, hesap bilgilerinin güvenliğinden ve hesabı üzerinden gerçekleşen tüm işlemlerden bizzat sorumludur.

                                B. Yasaklı Eylemler
                                Aşağıdaki eylemlerin tespiti halinde hesap kalıcı olarak kapatılabilir:
                                • Uygulama açıkları, hile (cheat), bot veya otomasyon yazılımları kullanarak haksız kazanç sağlamak.
                                • Uygulama içi sanal birimleri (Gold/USD) gerçek para karşılığında üçüncü şahıslara satmaya çalışmak (Real World Trading).
                                • Sistemi manipüle ederek simülasyon verilerini değiştirmeye çalışmak.
                                """
                            )
                            
                            termSection(
                                number: "6.",
                                title: "GARANTİDEN FERAGAT VE SORUMLULUK SINIRI",
                                content: "Uygulama \"olduğu gibi\" sunulmaktadır. Şirket; teknik hatalar, sunucu kesintileri veya veri kayıpları (sanal bakiye hataları dahil) konusunda kusursuzluk garantisi vermez. Hukukun izin verdiği ölçüde Şirket, oyun içi sanal varlıkların kaybından doğabilecek hiçbir zarardan sorumlu tutulamaz."
                            )
                        }
                        
                        // MARK: - Sections 7-10
                        Group {
                            termSection(
                                number: "7.",
                                title: "UYGULAMA İÇİ SATIN ALIMLAR VE İADELER",
                                content: "Uygulama içi satın alımlar, Apple App Store ve Google Play Store ödeme sistemleri üzerinden gerçekleştirilir. İade talepleri, ilgili mağazanın (Store) iade politikalarına tabidir. Şirket, kendi inisiyatifiyle doğrudan nakit iadesi yapmaz."
                            )
                            
                            termSection(
                                number: "8.",
                                title: "DEĞİŞİKLİKLER VE FESİH",
                                content: "Şirket, bu şartları dilediği zaman güncelleme hakkını saklı tutar. Kullanıcının bu Şartları ihlal etmesi durumunda, Şirket önceden bildirimde bulunmaksızın kullanıcının hesabını askıya alma, silme ve sanal varlıklarına el koyma hakkına sahiptir."
                            )
                            
                            termSection(
                                number: "9.",
                                title: "YETKİLİ MAHKEME",
                                content: "Bu Şartlardan doğabilecek her türlü ihtilafın çözümünde, Türkiye Cumhuriyeti Kanunları geçerli olup, İstanbul Mahkemeleri ve İcra Daireleri yetkilidir."
                            )
                            
                            termSection(
                                number: "10.",
                                title: "İLETİŞİM",
                                content: """
                                Uygulama ile ilgili destek, öneri ve şikayetleriniz için:
                                
                                Şirket Ünvanı: PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ
                                E-posta: info@cryptohighway.app
                                Adres: HALKALI MERKEZ MAH. HALKALI CAD. NO:281/24 İÇ KAPI NO: 53 KÜÇÜKÇEKMECE / İSTANBUL
                                """
                            )
                        }
                        
                        // Alt boşluk (Padding bottom)
                        Spacer()
                            .frame(height: normalize(40))
                        
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, normalize(24))
                }
            }
            .padding(.horizontal, normalizeWidth(16))
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
    
    // MARK: - Helper View Builder
    // Tekrar eden kodları önlemek için yardımcı fonksiyon
    func termSection(number: String, title: String, content: String) -> some View {
        VStack(alignment: .leading, spacing: normalize(8)) {
            HStack(alignment: .top, spacing: normalizeWidth(8)) {
                Text(number)
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                
                Text(title)
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
            }
            
            Text(content)
                .font(.inter(normalize(14), weight: .regular))
                .foregroundStyle(.colorTextMutedDark2) // Okunabilirlik için MutedDark2 veya TextDark tercih edilebilir
                .lineSpacing(4) // Satır aralığı
                .fixedSize(horizontal: false, vertical: true) // Metnin tam görünmesini sağlar
        }
        .padding(.bottom, normalize(12))
    }
}

#Preview {
    TermsOfUseSheet()
}
