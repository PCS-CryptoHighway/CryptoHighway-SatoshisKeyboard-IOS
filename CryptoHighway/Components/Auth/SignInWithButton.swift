//
//  SignInWithButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//
//  ⚠ DOSYA CANLI — ÖLÜ OLAN YALNIZ İLK TİPTİR.
//  Bu dosya İKİ tip barındırır: aşağıdaki `SignInWithButton` (çağrısız) ve
//  dosyanın altındaki daire düğmesi — giriş kapısının GERÇEK sağlayıcı
//  düğmesi, iki ekranda toplam dört kez mount ediliyor. Bu yüzden damga
//  dosya başına DEĞİL, ölü tipin kendi bildiriminin üstüne yazıldı: dosya
//  başına yazılsaydı canlı bir bileşeni "sökülmüş" ilan ederdi.

import SwiftUI

//  ═══ MÜHÜR (2026-08-22) — `SignInWithButton` TİPİ ÇAĞRISIZ · PK-compliance-13 ═══
//
//  ⚠ KAPSAM TİPTİR, DOSYA DEĞİL (not eklendi 2026-08-25): bu dosya İKİ tip
//  bildiriyor ve kardeşi `SignInWithCircleButton` **CANLI** — `CreateAccount`
//  ve `SignIn` onu mount ediyor. Buradaki mühür ona DOKUNMAZ; onun tetiği
//  zaten hisli ve öyle kalmalı. Aynı gün kardeş dosyada (`CustomSegmentedPicker`)
//  bu ayrım atlandı ve canlı bir kayıt-ekranı kontrolü yanlışlıkla muaf
//  tutuldu — o yüzden kapsam artık BAŞLIKTA yazılı.
//
//  KUSUR NEYDİ: `SignInWithButton` tipinin depodaki TÜM geçişleri üç tane —
//  dosya başlığı yorumu, aşağıdaki bildirim, ve kendi `#Preview`ı. Dış çağrı
//  SIFIR; hiçbir ekran onu mount etmiyor.
//
//  NASIL GÖRÜNÜYORDU: hiç görünmüyordu — kusurun türü tam olarak buydu.
//  `#Preview`dan çağrılmak bir kullanım DEĞİLDİR (yalnız Xcode kanvası çizer),
//  ama düz "çağrı sayısı" ölçümü onu 1 sayıp tipi CANLI gösteriyordu. Ölü ile
//  canlı aynı şekle sahipti ([[feedback_vakum_basari]], [[feedback_ham_sayi_yaniltir]]).
//
//  NEDEN BU ÇÖZÜM: silinmiyor ([[feedback_transform_dont_delete]]). Korunan şey
//  render yolu değil KARAR: sağlayıcı düğmesinin GENİŞ etiketli biçimi
//  ("Continue with …", 54pt yükseklik, ikon + metin) burada yazılı duruyor.
//  Kapı daire düğmeye geçtiği için sökük; etiketli biçim geri istenirse
//  ölçüler ve tipografi sıfırdan keşfedilmek zorunda kalmaz.
//
//  Ölçen kapı: `tools/numbers/auth_saglayici_esitlik_guard.py` — `#Preview`
//  bloklarını SÖKEREK sayar, bu yüzden bu tipi ölü görebilen tek nöbettir.
struct SignInWithButton: View {
    var iconName: String = ""
    var title: String = ""
    var action: () -> Void = {}

    var body: some View {
        Button {
            hapticFeedback()
            action()
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: normalize(14))
                    .foregroundStyle(.colorTextDark)
                    .frame(height: normalizeHeight(54))

                HStack {
                    Image(iconName)
                        .resizable()
                        .frame(
                            width: normalizeWidth(18),
                            height: normalizeWidth(18)
                        )
                    Text(LocalizedStringKey(title))
                        .fontWeight(.semibold)
                        .font(.inter(normalize(18)))
                        .lineLimit(1)
                        .foregroundStyle(.colorBackgroundDark)
                }
                .padding(.horizontal, normalizeWidth(68))
            }
        }

    }
}

#Preview {
    SignInWithButton()
        .background(Color.black)
}

struct SignInWithCircleButton: View {
    var iconName: String
    var action: () -> Void = {}
    var body: some View {
        Button(
            action: {
                action()
            },
            label: {
                Image(iconName)
                    .resizable()
                    .frame(
                        width: normalizeWidth(20),
                        height: normalizeWidth(20)
                    )
                    .padding(normalize(16))
                    .background(.colorTextDark.opacity(0.05))
                    .clipShape(Circle())
            }
        )
        // 🔴 BASILMA HİSSİ YOKTU (2026-09-08, indeks:12.1 sınıflandırması).
        // Bu düğme giriş kapısının GERÇEK sağlayıcı tuşu — `CreateAccount` ve
        // `SignIn`de toplam DÖRT kez mount ediliyor — ve dokunulduğunda hiçbir
        // şey hissettirmiyordu. Huninin en başında, oyuncunun oyunla ilk
        // teması olan tuşta sessiz bir dokunuş: "bastım mı, basmadım mı?"
        //
        // Merdivenin İKİNCİL basamağı (0.95) doğru olan: bu bir sağlayıcı
        // SEÇİMİ, birincil taahhüt değil. Birincil 0.92 `LFAPressStyle`
        // kalır (`buton_merdiveni_guard` sırayı çiviliyor).
        //
        // ⚠ Dosyanın ÖTEKİ tipi (`SignInWithButton`) MÜHÜRLÜ ve çağrısız —
        // ona DOKUNULMADI. Mühürün kapsamı TİPTİR, dosya değil.
        .buttonStyle(ScaleButtonStyle())
    }
}
