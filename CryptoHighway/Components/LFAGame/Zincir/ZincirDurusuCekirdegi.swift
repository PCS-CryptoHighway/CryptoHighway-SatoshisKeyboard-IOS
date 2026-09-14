//
//  ZincirDurusuCekirdegi.swift
//  CryptoHighway
//
//  ZİNCİRİN DURUŞU — saf çekirdek (2026-09-15 · indeks:21.210)
//  ============================================================
//
//  ═══ NEREDEN GELDİ ═══════════════════════════════════════════════════════
//  Reader: *"oyuna dair hiçbir yerde gerçek authenticity göremiyorum.
//  SADECE VIP MEMBERSHIP SAYFASINDA bir görsel authenticity hâkim."*
//
//  Bu bir şikâyet değil bir REFERANS: çalışan örneği gösterdi. VIP sayfası
//  ölçüldü (`karne/probe/vip.png` + `VIPStatusView.swift`) ve öteki
//  ekranlardan YAPISAL farkı yedi maddede çıktı:
//
//      ① SAHNE       ekran bir DÜNYAYLA açılıyor (yıldız alanı + hale),
//                    başlık şeridiyle değil
//      ② OYUNCU İÇİNDE  kendi portresi, kendi kademe çerçevesinde,
//                    TAŞ KAİDENİN üstünde — "tahta çıkmış"
//      ③ MERTEBE KAZINMIŞ  rank taşa oyulmuş çift-metinle yazılı
//      ④ MERDİVEN ÇİZİLİ  beş basamak, her biri kendi metaliyle, KİLİTLERİYLE
//      ⑤ "YOU ARE HERE"   oyuncu merdivende KENDİNİ görüyor
//      ⑥ İLERLEME    "NEXT: VIP BRONZE · 5K pts to go" — adı ve mesafesi olan hedef
//      ⑦ DÜRÜST SINIR  "Play earns none; none can be spent" — NE OLMADIĞINI söylüyor
//
//  ⇒ YASA: **Bir ekran, oyuncuyu bir MERTEBENİN İÇİNE yerleştirdiğinde
//    authentic olur:** nerede durduğunu, üstünde ne olduğunu, bedelini,
//    karşılığını gösterir — ve ne OLMADIĞI konusunda dürüsttür.
//
//  Ekipman sayfasında bunların HİÇBİRİ yoktu: sahne yok, oyuncu yok,
//  merdiven yok, "buradasın" yok, ilerleme yok. Üç yuva ve düz kartlar —
//  yani bir FORM.
//
//  ═══ VE MALZEME ZATEN VARDI ══════════════════════════════════════════════
//  Ekipmanın kendi mertebe merdiveni var ve VIP'inkiyle birebir aynı yapıda:
//      STANDARD → PARAGON → ANCIENT → PRIMAL ANCIENT
//  her birinin kendi metali, çerçevesi ve motifi çizili (`TierFrameView`).
//  Eksik olan veri değil, SAHNEYDİ.
//
//  ═══ ZİNCİR NEREDE DURUR — ve bu neden UYDURMA DEĞİL ═════════════════════
//  Yeni bir mekanik türetilmedi (LFA DONUK). Bu bir OKUMADIR, tıpkı
//  `KunyeEtkiDali.kisaIsaret` gibi: üç yuvanın kademelerinden bir DURUŞ
//  okunur ve kural oyunun kendi tezinden gelir —
//
//      **LFA(ItemTerminal(CryptoMarket))** bir ZİNCİRDİR ve bir zincir
//      EN ZAYIF HALKASI kadar durur.
//
//  Bu yüzden duruş = üç parçanın EN DÜŞÜK kademesi. Ve bir yuva BOŞSA
//  zincir hiç durmaz: ÇIPLAKTIR. (Aynı hüküm `BareChainSatiri`de zaten
//  yazılı: *"Unequip above and the chain closes bare."*)
//
//  ⚠ Neden en yüksek DEĞİL: en yüksek kademeyi göstermek oyuncuya
//    taşımadığı bir güç vaat ederdi — "it is going to hurt more" tezinin
//    tam tersi. Zayıf halkayı ADIYLA söylemek, bir sonraki hamleyi de
//    söyler; gizlemek onu bir sürprize çevirir.
//

import Foundation

/// Zincirin okunmuş duruşu.
enum ZincirDurusu: Equatable {
    /// En az bir yuva boş — zincir kapanmıyor.
    case ciplak(bosYuva: Int)
    /// Üç yuva dolu; zincir en zayıf halkasının kademesinde durur.
    case duruyor(kademe: ItemTier, zayifHalka: String)
}

enum ZincirCekirdegi {
    /// Merdivenin sırası — SUNUCUNUN kademe adlarıyla birebir.
    static let merdiven: [ItemTier] = [.standard, .paragon, .ancient, .primalAncient]

    /// Bir kademenin merdivendeki basamağı (0 = en alt).
    static func basamak(_ t: ItemTier) -> Int {
        merdiven.firstIndex(of: t) ?? 0
    }

    /// ÜÇ YUVANIN OKUNUŞU.
    ///
    /// - Parameter yuvalar: slot sırasına göre `(kademe, ad)`; boş yuva `nil`.
    /// - Parameter yuvaSayisi: ekranın kaç yuvası olduğu (bugün 3). Sabit
    ///   yazılmaz: yuva sayısı değişirse çekirdek DEĞİL çağrı yeri değişir.
    static func oku(yuvalar: [(kademe: ItemTier, ad: String)?], yuvaSayisi: Int) -> ZincirDurusu {
        let dolu = yuvalar.compactMap { $0 }
        let bos = max(0, yuvaSayisi - dolu.count)
        guard bos == 0, !dolu.isEmpty else {
            return .ciplak(bosYuva: bos == 0 ? yuvaSayisi : bos)
        }
        // En zayıf halka: merdivende en aşağıdaki. Eşitlikte İLK yuva —
        // "hangisi" sorusunun cevabı kararlı olmalı, rastgele değil.
        var enZayif = dolu[0]
        for p in dolu.dropFirst() where basamak(p.kademe) < basamak(enZayif.kademe) {
            enZayif = p
        }
        return .duruyor(kademe: enZayif.kademe, zayifHalka: enZayif.ad)
    }

    /// Duruşun üstünde KİLİTLİ kalan basamaklar — "daha ne var".
    static func ustundekiler(_ d: ZincirDurusu) -> [ItemTier] {
        switch d {
        case .ciplak:
            return merdiven
        case .duruyor(let kademe, _):
            return Array(merdiven.dropFirst(basamak(kademe) + 1))
        }
    }
}
