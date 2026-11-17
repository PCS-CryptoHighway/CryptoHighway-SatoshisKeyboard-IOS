//
//  RankUserScore.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 9.10.2025.
//

import SwiftUI

struct RankUserScore: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    var rank: Int = 1
    var name: String? = nil
    var username: String = "The Reader"
    var avatarUrl: String = "human_1"
    var score: String = "120,2500"
    /// Sergi sahnesi (B5) — kimlik hattı rozetleri. SATIR KOZMETİĞİ:
    /// skora/sıralamaya asla etki etmez; statik mini glyph'ler.
    var identityBadges: [String]? = nil
    /// Dalga 5 — kazanılmış set unvanı; herkese görünür statü (MLBB dersi:
    /// unvan izleyicisiz yarım kalır).
    var identityTitle: String? = nil
    /// 21.6 KAZANIM MÜHRÜ — unvanın KÖKENİ (sunucu: `identityTitleEarned`).
    /// `false` ⇒ nötr kapsül, mühür YOK. Varsayılan `false` bir kaza değil
    /// bir KARARDIR: köken bilinmiyorsa kanıt UYDURULMAZ.
    var identityTitleEarned: Bool = false
    /// FAZ-5 VIP satır kozmetiği (server-embedded). SATIR KOZMETİĞİ:
    /// skora/sıralamaya ASLA etki etmez — pay-to-win yok, yalnız frame+renk+badge.
    var vipTier: Int? = nil
    var vipColor: String? = nil
    var vipFrameMotif: String? = nil
    /// Community Order Crest sayısı (kazanılan zafer onuru) — satır kozmetiği.
    var orderCrests: Int? = nil
    /// leaderboard-identity — bu satır oyuncunun KENDİSİ mi? true ise worn
    /// doktrin aksanıyla kenar şeridi + "YOU" işareti ("kendini tanı"). Statik
    /// satır kozmetiği; skora/sıralamaya ASLA etki etmez. Backend title yoksa
    /// bile kendi satırında local worn IdentitySet aksanı kullanılır.
    var isCurrentUser: Bool = false

    /// Kendi satırı vurgusu için kuşanılan doktrin aksanı (yoksa nötr marka
    /// cyan — brandGold DEĞİL; gold yalnız kazanılmış 5/5 dili). Statik.
    private var selfAccent: Color {
        IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.accent ?? Color.brandCyan
    }

    /// VIP tier rengi (server hex). tier yoksa nil → hiçbir VIP süsü çizilmez.
    ///
    /// K-E (2026-08-12, ADIM 6) — SKORSUZ SATIRDA VIP SÜSÜ ÇİZİLMEZ.
    /// Madalya/podium süsü zaten `hasScore` kapısındaydı (aşağıdaki yorum
    /// bunu yazıyor) ama VIP o disipline dahil edilmemişti. Sonuç: henüz
    /// sıralanmamış bir satır — ekranda "NOT YET" yazarken — taç, dış halka
    /// ve renkli isim taşıyabiliyordu. Yani başlığı "bu tahta satın alınamaz"
    /// olan yüzeyde görünen TEK işaret SATIN ALINMIŞ olandı.
    /// VIP sahipliği kaybolmaz; yalnız oyuncunun GERÇEKTEN sıralandığı
    /// satırlarda görünür.
    private var vipAccent: Color? {
        guard hasScore else { return nil }
        guard let vipTier, vipTier > 0, let hex = vipColor, !hex.isEmpty else { return nil }
        return Color(hex: hex)
    }

    /// Görsel tur 2026-08 (DÜRÜST) — skor gerçekten kımıldadı mı? ZeroLaw
    /// kelimesi ("NOT YET" vb.) basan satıra madalya/podium süsü verilmez;
    /// rütbe görseli yalnız kazanılmış skorla gelir. Rakam içeren her skor
    /// (negatif market %'si dahil) kazanılmış sayılır.
    private var hasScore: Bool { score.contains(where: { $0.isNumber }) }

    /// Top-3 sci-fi treatment: HUD frame + accent glow + medal color.
    /// 4-10 mid-tier subtle treatment. 11+ minimal. Skorsuz satır nötr.
    private var rankAccent: String {
        guard hasScore else { return Color.brandMutedHex }
        switch rank {
        case 1:  return Color.brandGoldHex  // gold
        case 2:  return Color.madalyaGumusHex  // silver
        case 3:  return Color.madalyaBronzHex  // bronze
        case 4...10: return Color.brandBlueHex
        default: return Color.brandMutedHex
        }
    }

    private var rankBadge: String {
        switch rank {
        case 1: return "crown.fill"
        case 2: return "medal.fill"
        case 3: return "rosette"
        default: return ""
        }
    }

    private var isPodium: Bool { rank <= 3 && hasScore }

    /// Görsel tur 2026-08 — başlıkta gösterilecek isim: display name yoksa
    /// username. Server'dan üç-nokta ("...") ile kesilmiş gelen adlar tek
    /// karakter ellipsis'e (…) normalize edilir.
    private var rawTitle: String {
        if let name, !name.isEmpty { return name }
        return username
    }

    private var displayTitle: String {
        guard rawTitle.hasSuffix("...") else { return rawTitle }
        return String(rawTitle.dropLast(3)) + "…"
    }

    /// Alt satır (username) yalnız başlıktan FARKLI bilgi taşıyorsa çizilir —
    /// "night_tetsu_37 / night_tetsu_37" tekrarı bilgi değildir.
    private var showsSubtitle: Bool {
        rawTitle.caseInsensitiveCompare(username) != .orderedSame
    }

    /// Ryu Etkisi (Witnessed Doctrine) — kuşanılan doktrinin RENGİ. Avatar'a
    /// hat aksanında ince halka = "başkaları beni cyan Stormborn olarak
    /// görüyor" sergileme gururu.
    ///
    /// 🔴 YORUM DÜZELTİLDİ (21.6, 2026-09-10): burada "unvan çipi HERKESTE düz
    /// brandGold" yazıyordu ve bu cümle artık YANLIŞ — çip kökeni taşıyor
    /// (`UnvanMuhruKapsulu`). Kusuru ANLATAN yorum, kusur kapandıktan sonra
    /// onu taklit etmeye devam eder ([[feedback_yorum_kodu_taklit_eder]]).
    /// TAM istemci-tarafı: mevcut plumbed identityTitle/identityBadges'ten
    /// türer (sıfır backend); satır kozmetiği — skora/sıralamaya SIFIR etki.
    private var doctrineAccent: Color? {
        switch identityTitle {
        case "STILL HAND": return IdentitySet.bushido.accent
        case "STORMBORN":  return IdentitySet.tempest.accent
        case "UNBROKEN":   return IdentitySet.tetsu.accent
        default:
            if identityBadges?.contains("tempest") == true { return IdentitySet.tempest.accent }
            if identityBadges?.contains("bushido") == true { return IdentitySet.bushido.accent }
            if identityBadges?.contains("tetsu") == true { return IdentitySet.tetsu.accent }
            return nil
        }
    }

    var body: some View {
        HStack(spacing: normalizeWidth(12)) {
            // Sci-fi rank badge
            ZStack {
                if isPodium {
                    // Outer glow ring for top 3
                    Circle()
                        .stroke(Color(hex: rankAccent).opacity(0.4), lineWidth: 1)
                        .frame(width: normalize(38), height: normalize(38))
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(hex: rankAccent).opacity(0.3), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: normalize(20)
                            )
                        )
                        .frame(width: normalize(36), height: normalize(36))
                }
                Circle()
                    .fill(Color(hex: rankAccent).opacity(isPodium ? 0.18 : 0.08))
                    .frame(width: normalize(28), height: normalize(28))
                    .overlay(
                        Circle()
                            .stroke(Color(hex: rankAccent).opacity(isPodium ? 0.7 : 0.25), lineWidth: 1)
                    )
                if isPodium && !rankBadge.isEmpty {
                    Image(systemName: rankBadge)
                        .font(.system(size: normalize(13), weight: .bold))
                        .foregroundStyle(Color(hex: rankAccent))
                        .shadow(color: Color(hex: rankAccent).opacity(0.5), radius: 3)
                } else {
                    Text("\(rank)")
                        .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                        .foregroundStyle(Color(hex: rankAccent))
                        .contentTransition(.numericText())
                }
            }

            Avatar(imageName: avatarUrl, frame: 30, showBadge: false)
                .overlay {
                    // Doktrin aksan halkası — dekoratif kenar (çip değil;
                    // ≤2 çip sınırını bozmaz). Statü (brandGold çip) ile
                    // kimlik (accent halka) ayrı konuşur.
                    if let a = doctrineAccent {
                        Circle()
                            .stroke(a.opacity(0.9), lineWidth: 1.5)
                            .padding(-2.5)
                    }
                }
                .overlay {
                    // FAZ-5 VIP frame — DIŞ halka (doktrin halkasının dışında),
                    // tier renginde + hafif glow. Kozmetik; skora etki etmez.
                    if let v = vipAccent {
                        Circle()
                            .stroke(v.opacity(0.95), lineWidth: 1.8)
                            .padding(-5)
                            .shadow(color: v.opacity(0.5), radius: 2)
                    }
                }

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: normalizeWidth(4)) {
                    Text(displayTitle)
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(vipAccent ?? Color.rdlMetin) // VIP isim rengi (kozmetik)
                        .lineLimit(1)

                    // FAZ-5 VIP mini rozet — tier renginde küçük taç (kozmetik).
                    if let v = vipAccent {
                        Image(systemName: "crown.fill")
                            .font(.system(size: normalize(9), weight: .bold))
                            .foregroundStyle(v)
                    }
                    // Community — Order Crest sayısı (kazanılan zafer onuru;
                    // kozmetik, skora etkisiz). Doktrin rengi varsa onu kullan.
                    if let c = orderCrests, c > 0 {
                        HStack(spacing: 0) {
                            Image(systemName: "shield.lefthalf.filled")
                                .font(.system(size: normalize(8), weight: .bold))
                            Text("\(c)")
                                .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                        }
                        .foregroundStyle(doctrineAccent ?? Color.brandGold)
                    }

                    // B5 sergi — kimlik hattı mini rozetleri (statik).
                    if identityBadges?.contains("bushido") == true {
                        Circle()
                            .trim(from: 0.06, to: 0.96)
                            .stroke(Color.ensoKagit.opacity(0.8), lineWidth: 1.4)
                            .rotationEffect(.degrees(-60))
                            .frame(width: normalize(10), height: normalize(10))
                    }
                    if identityBadges?.contains("tempest") == true {
                        TempestBoltShape()
                            .stroke(IdentitySet.tempest.accent.opacity(0.85), lineWidth: 1.4)
                            .frame(width: normalize(8), height: normalize(10))
                    }
                    if identityBadges?.contains("tetsu") == true {
                        Circle()
                            .fill(IdentitySet.tetsu.accent.opacity(0.9))
                            .frame(width: normalize(8), height: normalize(8))
                    }

                    // Dalga 5 — unvan çipi (yalnız 5/5 set).
                    //
                    // 🔴 21.6 KAZANIM MÜHRÜ (2026-09-10) — KAPSÜL ARTIK
                    // KOŞULSUZ ALTIN DEĞİL. Buradaki eski hâl her unvanı
                    // `Color.brandGold` ile boyuyordu: rütbeyle kazanılmış
                    // bir set ile Gold'la toplanmış bir set aynı tahtada
                    // BİREBİR aynı görünüyordu — "zorluk GİZLENEMEZ"in
                    // doğrudan ihlali. Sunucu kökeni ZATEN gönderiyordu
                    // (`identityTitleEarned`), telefon onu yere düşürüyordu.
                    // İki dil tek yerde: `UnvanMuhruKapsulu`.
                    // 🔒 Nöbet: tools/numbers/unvan_muhru_guard.py
                    if let identityTitle {
                        UnvanMuhruKapsulu(unvan: identityTitle, kazanilmis: identityTitleEarned)
                    }

                    // leaderboard-identity — kendi satırın kimlik işareti
                    // ("kendini tanı"). worn doktrin aksanı, yoksa nötr cyan;
                    // brandGold DEĞİL. Yalnız isCurrentUser satırında çizilir.
                    if isCurrentUser {
                        // 🔒 MONO EYEBROW KONVANSİYONU — EN-KANONİK (mühür).
                        // Kardeşleri `LeaderBoardListView`de zaten `verbatim:`:
                        // RANK · USERNAME · SCORE. Gerekçe orada yazılı —
                        // `LocalizedStringKey`e düşünce TR cihazda
                        // "SIRA · USERNAME · PUAN" karışımı basıyordu.
                        // Bu dördüncü kardeş BAŞKA DOSYADA olduğu için mührün
                        // dışında kalmıştı: bugün karşılığı tabloda yok, ama
                        // `"YOU" = "SEN";` diye TEK bir satır eklenmesi tam o
                        // karışık satırı geri getirir. Mühür bir DOSYAYA değil
                        // bir TİPE aittir ([[feedback_muhur_kapsami_tiptir]] ·
                        // [[feedback_ikiz_ekran]]).
                        // 🔒 Nöbet: tools/numbers/rank_ekseni_guard.py (Y6)
                        Text(verbatim: "YOU")
                            .font(.monoOlcekli(normalize(7), relativeTo: .caption2, weight: .black))
                            .tracking(1)
                            .foregroundStyle(selfAccent)
                            .padding(.horizontal, normalizeWidth(4))
                            .padding(.vertical, 2)
                            .background(
                                Capsule()
                                    .fill(selfAccent.opacity(0.12))
                                    // 🔒 SEALED-by-design (2026-08-17): stroke
                                    // 0.7 / 1pt, `BrandChip` kanonik 0.4 / 0.5
                                    // değerinden BİLEREK ayrıktır. Sayım turunda
                                    // "sapma" diye işaretlenip normalize
                                    // edilmesi teklif edildi ve REDDEDİLDİ:
                                    // yukarıdaki yorumun dediği gibi bu satır
                                    // "kendini tanı" işaretidir ve tek işi GÖZE
                                    // ÇARPMAKTIR. Jenerik mikro-etiket
                                    // reçetesine indirmek, işlevini zayıflatır.
                                    // Aynı istisna sınıfı: BrandChip başlığının
                                    // "dolu-gold unvan kapsülü ayrı kalıptır"
                                    // notu. Denetim yeniden açarsa: REJECTED.
                                    .overlay(Capsule().stroke(selfAccent.opacity(0.7), lineWidth: 1))
                            )
                            .fixedSize()
                    }
                }
                if showsSubtitle {
                    Text(username)
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(Color.rdlSoluk)
                        .lineLimit(1)
                }
            }
            // Ad kolonu skordan SONRA yerleşir (2026-08-12, SE karne turu).
            //
            // Eski hâl adı öncelikli yapıyordu ("skor zaten
            // minimumScaleFactor(0.7) ile daralabilir"). O varsayım 402pt'de
            // doğru, 375pt'de DEĞİL: SE'de kendi satırında ad + doktrin
            // rozetleri + UNBROKEN çipi + YOU çipi tüm genişliği yiyor ve skor
            // daralmıyor, TAMAMEN kayboluyor — sıralama satırının var oluş
            // sebebi ekrandan siliniyordu (SE ekran görüntüsüyle görüldü).
            //
            // Sıralama satırında ad KESİLEBİLİR, skor KESİLEMEZ. Skor küçük
            // (2-6 karakter), önce o yerleşir; ad kalan genişliği Spacer'dan
            // önce alır — yani geniş ekranlarda eski davranış korunur.
            .layoutPriority(1)

            Spacer()

            // Score with mono numerics — sci-fi readout feel
            // ZERO LAW notu: sıfır bastırma burada YAPILMAZ — bu view hem efor
            // (.lfa/.streak/.dailyChallenge/.achievements) hem PARA
            // (.market/.wallet) modüllerini render eder. Ayrım LeaderBoardListView
            // .formatScore içinde, modül bazında yapılır.
            Text(score)
                .font(.system(size: normalize(ZeroLaw.isWord(score) ? 11 : 15), weight: .black, design: .monospaced))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(isPodium ? Color(hex: rankAccent) : Color.rdlVurgu)
                .shadow(color: isPodium ? Color(hex: rankAccent).opacity(0.4) : .clear, radius: 3)
                .contentTransition(.numericText())
                // Skor rozetlere yenilemez — satırın tek zorunlu bilgisi bu.
                .layoutPriority(2)
        }
        .padding(.top, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(16))
        .padding(.bottom, normalizeHeight(12))
        .background(
            ZStack {
                // Top-3 podium subtle gradient highlight
                if isPodium {
                    LinearGradient(
                        colors: [Color(hex: rankAccent).opacity(0.08), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                }
                // leaderboard-identity — kendi satırın worn aksanla hafif
                // yıkanır ("kendini tanı"). Statik; skora/sıralamaya etkisiz.
                if isCurrentUser {
                    LinearGradient(
                        colors: [selfAccent.opacity(0.14), selfAccent.opacity(0.03)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                }
            }
        )
        // leaderboard-identity — kendi satırın sol kenarında worn aksan şeridi.
        .overlay(alignment: .leading) {
            if isCurrentUser {
                RoundedRectangle(cornerRadius: 2)
                    .fill(selfAccent)
                    .frame(width: normalize(3))
                    .padding(.vertical, normalizeHeight(8))
                    .shadow(color: selfAccent.opacity(0.55), radius: 3)
            }
        }
        .overlay(alignment: .bottom) {
            Rectangle()
                .frame(height: 0.5)
                .foregroundStyle(Color(hex: rankAccent).opacity(0.15))
                .padding(.horizontal, normalizeWidth(16))
        }
    }
}

#Preview {
    ZStack {
        Color.rdlZemin
            .ignoresSafeArea()
        VStack {
            RankUserScore()
            RankUserScore(username: "Sefades")
            RankUserScore(username: "benim")
        }
    }
}
