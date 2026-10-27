//
//  KanitKozmetikleriView.swift
//  CryptoHighway
//
//  🥇 PROOF COSMETICS — KANIT KOZMETİKLERİ SAYFASI (2026-09-10)
//
//  ═══ NE ═════════════════════════════════════════════════════════════════
//  Üç raf: GILT GROUND · PERIOD SEAL · REFORGE MARK. Her rafın kendi n/N
//  sayacı ve kendi besleyicisi var; hiçbiri satılmaz; kilitli karo
//  şartıyla görünür. Raf gövdesi `KanitRafiView` (Components/Kanit);
//  bu dosya yalnız SAYFA kabuğudur: kaydırma + başlık.
//
//  ═══ NİYE AYRI SAYFA, PROOF SHELF'İN İÇİ DEĞİL ═════════════════════════
//  İlk niyet `KazanimSiciliView`in içine tek satır montajdı. Ölçüldü
//  (23:1x): kardeş hat aynı dakikalarda `KazanimIzi.swift` + `Sicil.strings`
//  + `SicilMetin.swift`i yeniden yazıyordu ve `SicilHatti` case adlarını
//  değiştirmişti — yani `KazanimSiciliView` de o hattın elinde ve yeniden
//  yazılacak. Başka bir hattın elindeki dosyaya satır koymak, o satırı
//  sessizce kaybetmenin en kısa yoludur. Sayfa kendi kabuğunu taşır;
//  montaj yalnız rota + profil satırıdır (ikisi de ekleme, ikisi de tek
//  satır sınıfı).
//
//  ═══ RAF ÜCRETSİZDİR, ÜSTÜNDEKİ KARO DEĞİL ═══════════════════════════════
//  Bu sayfa hiçbir kapının arkasında değildir ve olamaz: boş rafı
//  saklamak hedefi GİZLEMEKTİR — "zorluk gizlenemez"in doğrudan ihlali.
//
import SwiftUI

struct KanitKozmetikleriView: View {
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                KanitRafiView()
                Spacer().frame(height: normalizeHeight(32))
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(12))
        }
        .pageTitle(KanitMetin.t("kanit.title"))
    }
}
