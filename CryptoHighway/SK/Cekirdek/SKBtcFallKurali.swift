//
//  SKBtcFallKurali.swift
//  CryptoHighway · SK çekirdeği (M4 · I5-0)
//
//  BTC FALL — CH 1.3 MergeFall'un kuralları, AYNEN
//  ================================================
//
//  Suika tipi: toplar kutuya düşer, aynı kademeden iki top değince bir üst
//  kademe olur; tepe kademe birleşmez. Fizik SpriteKit'te yaşar (I5-e) ve
//  belirlenimci DEĞİLDİR; bu dosya fiziğin dışındaki her kuralı taşır:
//  kademe tablosu, düşme ağırlıkları, tohumlu doğum sırası, puan, süreler.
//
//  Kaynak: Server `src/features/sk-arena/btc-fall.rules.ts` (S5-0; Unity
//  `ch-repos/CryptoHighwayMergeFall` salt okunarak ölçüldü). Sayılar KARAR 10
//  gereği değişmez. Kaynak izi kodları (`kayit.json`): EOK5SZ3D kademe +
//  puan · EO8HTRNH ağırlıklar · SZ8VNN6W aralık · SZJR136R taşma ·
//  SZ6R7HA6 güç bekleme.
//
//  ⚠ ÖNİZLEME (M4 §4.6): skoru sunucu olay defterinden kendisi hesaplar;
//    buradaki puan ekranın aynı sayıyı önceden göstermesi içindir.
//  ⚠ `art` bir VARLIK adıdır (logo); oyuncu metninde marka adı geçmez.
//
import Foundation

public struct SKBtcFallKademesi: Equatable, Sendable {
    /// 1…9 (Unity `Tier.TIER_1…TIER_9`).
    public let kademe: Int
    /// Kademenin logo varlığının adı (`Assets.xcassets/BtcFall/`).
    public let art: String
}

/// Dört güç (Unity `PowerUps/*PowerUpSO.cs`); stok sunucuda.
public enum SKBtcFallGucu: String, CaseIterable, Sendable {
    case tokenBurn = "TOKEN_BURN"
    case pumpIt = "PUMP_IT"
    case p2pSwap = "P2P_SWAP"
    case dustSweep = "DUST_SWEEP"
}

public enum SKBtcFallKurali {

    /// Kademe tablosu (EOK5SZ3D) — Unity prefab ölçeğiyle ölçülen sıra; T9 tepe.
    public static let kademeler: [SKBtcFallKademesi] = [
        .init(kademe: 1, art: "DOGE"),
        .init(kademe: 2, art: "MATIC"),
        .init(kademe: 3, art: "USDT"),
        .init(kademe: 4, art: "XRP"),
        .init(kademe: 5, art: "NEO"),
        .init(kademe: 6, art: "SOL"),
        .init(kademe: 7, art: "ETH"),
        .init(kademe: 8, art: "BTC"),
        .init(kademe: 9, art: "PIX"),
    ]

    /// Tepe kademe: birleşmez; Burn/Pump etkisiz.
    public static let tepeKademe: Int = 9
    /// Düşürülebilir toplar T1/T2/T3, ağırlık 5/3/2 (EO8HTRNH).
    public static let dusmeAgirliklari: [Double] = [5, 3, 2]
    /// Açılış dökümü: 12 top, T1–T4 ağırlık 4/3/2/1, 0,02 s arayla (EO8HTRNH).
    public static let acilisSayisi: Int = 12
    public static let acilisAgirliklari: [Double] = [4, 3, 2, 1]
    public static let acilisAdimMs: Int = 20
    /// İki düşürme arası (SZ8VNN6W; oyuncunun oynadığı sahne değeri).
    public static let dusmeAraligiMs: Int = 650
    /// Tehlike çizgisi: 0,2 s bekleme + 2 s sayaç (SZJR136R). Kutu dışı → anında.
    public static let tehlikeBeklemeMs: Int = 200
    public static let tehlikeMs: Int = 2_000
    /// Her güç kullanımdan sonra 5 s bekler (SZ6R7HA6).
    public static let gucBeklemeMs: Int = 5_000

    /// Bir kademe BİRLEŞMEYLE doğduğunda yazılan puan: 2^(k−1), k = 2…9.
    public static func kademePuani(_ kademe: Int) -> Int {
        guard kademe >= 2, kademe <= tepeKademe else { return 0 }
        return 1 << (kademe - 1)
    }

    /// İki `kademe` topu birleşince yazılan puan; tepe birleşmez → 0.
    public static func birlesmePuani(_ kademe: Int) -> Int {
        kademe >= tepeKademe ? 0 : kademePuani(kademe + 1)
    }

    /// Güç olayının puanı: Burn/Pump (k+1)'in puanı · Sweep adet × (k+1) · Swap 0.
    public static func gucPuani(_ guc: SKBtcFallGucu, kademe: Int, adet: Double = 1) -> Int {
        if guc == .p2pSwap || kademe >= tepeKademe { return 0 }
        let n = guc == .dustSweep ? max(0, Int(adet.rounded(.down))) : 1
        return n * kademePuani(kademe + 1)
    }

    private static func agirlikliSec(_ agirliklar: [Double], _ u: Double) -> Int {
        var r = u * agirliklar.reduce(0, +)
        for (i, w) in agirliklar.enumerated() {
            r -= w
            if r < 0 { return i + 1 }
        }
        return agirliklar.count
    }

    /// `indeks`. düşürülecek topun kademesi (1…3), sunucu tohumundan.
    public static func dusmeKademesi(tohum: String, indeks: Int) -> Int {
        agirlikliSec(dusmeAgirliklari, SKHash.birim(SKHash.tohum("\(tohum):btc-fall:drop"), indeks))
    }

    /// Açılış dökümünün `indeks`. topu (0…11) için kademe (1…4).
    public static func acilisKademesi(tohum: String, indeks: Int) -> Int {
        agirlikliSec(acilisAgirliklari, SKHash.birim(SKHash.tohum("\(tohum):btc-fall:opening"), indeks))
    }
}
