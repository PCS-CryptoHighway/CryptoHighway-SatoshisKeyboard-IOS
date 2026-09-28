//
//  UserCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 9.03.2026.
//

import SwiftUI

struct UserCard: View {
    var imageName: String
    var name: String
    var username: String

    // Ryu Etkisi — kullanıcının kendi kimlik kartı kuşandığı doktrini konuşur:
    // unvan eyebrow'u (kazanılmışsa) + sol kenar doktrin barı. Unvan
    // sahiplikten türer (satın alınmaz); kuşanma yoksa hiçbir iz yok.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }
    // WR hesap paneli — kimlik kartı girişte tek-atış kendini duyurur.
    @State private var identityRevealed: Bool = false

    var body: some View {
        HStack{
            Avatar(imageName: imageName, frame: normalizeWidth(40))

            VStack(alignment: .leading, spacing: 2) {
                // Kuşanılan doktrinin unvanı (STILL HAND / STORMBORN / UNBROKEN).
                if let worn {
                    Text(worn.title)
                        .rdlYazi(.satir)
                        .foregroundStyle(worn.accent)
                        // Giriş reveal — unvan yumuşakça yerine oturur (tek-atış).
                        .opacity(identityRevealed ? 1 : 0)
                        .offset(y: identityRevealed ? 0 : normalizeHeight(-4))
                }
                // FIX (audit MEDIUM): koşulsuz "check-badge" (verified rozeti) kaldırıldı —
                // gerçek doğrulama sistemi yok; her kullanıcıya verified göstermek yanıltıcı.
                // M1-E E1-7 — Settings profil kartı: kart `rdlKart` (Pro'da
                // aynı siyah α0,2), ad `rdlMetin`, kullanıcı adı `rdlSoluk`
                // (kör beyaz α0,4 Simple'da kart üstünde görünmüyordu).
                Text(name)
                    .font(.inter(normalize(16), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)

                Text("@\(username.replacingOccurrences(of: "@", with: ""))")
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(Color.rdlSoluk)
            }

            Spacer()
            // FIX (audit MEDIUM): bağlanmamış '+' (PlusCircle) butonu kaldırıldı — boş action,
            // kullanıcının kendi Settings profil kartında işlevsizdi.
        }
        .padding(.vertical, normalizeHeight(16))
        .padding(.horizontal, normalizeWidth(16))
        .background(Color.rdlKart)
        .clipShape(RoundedRectangle(cornerRadius: normalize(24)))
        // Sol kenar doktrin barı — kuşanma varsa; girişte dikey büyür + hafif accent aura.
        .overlay(alignment: .leading) {
            if let worn {
                RoundedRectangle(cornerRadius: 2)
                    .fill(worn.accent)
                    .frame(width: 2)
                    .padding(.vertical, normalizeHeight(16))
                    .scaleEffect(x: 1, y: identityRevealed ? 1 : 0, anchor: .center)
                    .shadow(color: worn.accent.opacity(identityRevealed ? 0.5 : 0), radius: 4)
            }
        }
        // WR hesap paneli — kimlik girişte tek-atış kendini duyurur; kuşanma yoksa sessiz.
        .onAppear {
            guard worn != nil else { return }
            withAnimation(RDLMotion.honest(RDLMotion.arrive)) { identityRevealed = true }
        }
    }
}
