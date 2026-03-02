//
//  PrivacyPolicySheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 23.01.2026.
//

import SwiftUI

struct PrivacyPolicySheet: View {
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
                            Text("Gizlilik Politikası")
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
                                title: "GİRİŞ",
                                content: "Bu Gizlilik Politikası, PCS Yazılım ve Organizasyon LTD. ŞTİ. (\"Şirket\") tarafından geliştirilen CryptoHighway mobil uygulamasında verilerin nasıl toplandığını ve kullanıldığını açıklar."
                            )
                            
                            termSection(
                                number: "2.",
                                title: "TOPLANAN VERİLER",
                                content: "Veri Güvenliği beyanımıza uygun olarak aşağıdaki veri türlerini toplamaktayız:\n\nA. Kişisel Bilgiler\n• Ad ve E-posta Adresi: Hesap Yönetimi ve Uygulama İşlevselliği için toplanır.\n• Kullanıcı Kimlikleri: Hesabınızla ilişkilendirilen benzersiz tanımlayıcılar.\n• Diğer Bilgiler: Profiliniz için sağladığınız ek bilgiler.\n\nB. Cihaz veya Diğer Kimlikler\n• Cihaz Kimlikleri: Uygulama İşlevselliği, güvenlik ve bildirim gönderimi için toplanır."

                            )
                            
                            termSection(
                                number: "3.",
                                title: "VERİLERİN KULLANIM AMACI",
                                content: "Toplanan veriler şu temel amaçlarla işlenmektedir:\n• Uygulama İşlevselliği: Oyunun temel özelliklerini sunmak, ilerlemenizi kaydetmek ve simülasyonu çalıştırmak.\n• Hesap Yönetimi: Kimliğinizi doğrulamak, hesabınızı oluşturmak ve tercihlerinizi yönetmek.\n• Güvenlik: Hile ve dolandırıcılığı önlemek."
                            )
                        }
                        
                        // MARK: - Sections 4-6
                        Group {
                            termSection(
                                number: "4.",
                                title: "VERİLERİN PAYLAŞIMI",
                                content: "Kişisel verileriniz kesinlikle üçüncü taraflara satılmaz. Veriler, yalnızca Uygulama İşlevselliği için gerekli olan teknik altyapı sağlayıcıları (örn. Firebase, Bulut Sunucular) ile paylaşılabilir."
                            )
                            
                            termSection(
                                number: "5.",
                                title: "VERİ SAKLAMA VE SİLME",
                                content: "Verileriniz, uygulamayı kullandığınız süre boyunca saklanır. Ayarlar menüsündeki 'Hesabı Sil' seçeneği ile hesabınızın ve ilişkili verilerin silinmesini talep edebilirsiniz. Talep üzerine verileriniz sunucularımızdan kalıcı olarak silinir."
                            )
                            
                            termSection(
                                number: "6.",
                                title: "GÜVENLİK",
                                content: "Verilerinizi korumak için endüstri standardı güvenlik önlemleri (HTTPS/SSL şifreleme) kullanılmaktadır."
                            )
                        }
                        // MARK: - Sections 7-10
                        Group {
                            termSection(
                                number: "7.",
                                title: "İLETİŞİM",
                                content: """
                                Gizlilik ile ilgili sorularınız için:
                                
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
    PrivacyPolicySheet()
}
