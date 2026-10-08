//
//  SKSeriCumlesi.swift
//  CryptoHighway · SK çekirdeği
//
//  TUTMA CÜMLESİ — serinin hâli tek cümlede, üç hâl + okunmadı
//  ============================================================
//
//  Kaynak: prototip `screens/Streak.tsx:47-52` + M0 `streak` sayfası.
//    · bugün sayıldı        → "Kept today. Tomorrow's first position pays N gold."
//    · seri yaşıyor, bugün yok → "Open one position before HH:MM to keep it: … left."
//    · seri yok             → "Open one position today to start a streak."
//
//  Hâl yalnız SUNUCUNUN iki alanından türer (`GET /sk/streak`: `currentStreak`
//  · `todayCounted`); istemci sayaç yazmaz, gün kesmez. İkisinden biri
//  okunmadıysa hâl `okunmadi`dır ve cümle BASILMAZ ("—") — okunmayan seri
//  sıfır sözüne de "başla" çağrısına da dönüşmez (okunamaz rolü, 2026-10-08).
//  Yarının gold'u `SKSeriGold` (sunucunun `streakGold`u ile aynı 10/2/60).
//  Metin burada yok (çekirdek metin taşımaz): `SKIlerlemeMetin`.
//  Nöbet: `tools/numbers/sk_seri_cumlesi_guard.py` (derler ve 7 vektörü koşar).
//
import Foundation

public enum SKSeriCumlesi {

    public enum Hal: Equatable, Sendable {
        /// Sunucu okunmadı — cümle yok.
        case okunmadi
        /// Seri yok — bugün bir pozisyon açılırsa başlar.
        case basla
        /// Seri yaşıyor, bugün henüz sayılmadı — gün kapanmadan bir pozisyon.
        case koru
        /// Bugün sayıldı — yarının ilk pozisyonunun ödeyeceği gold.
        case tutuldu(yarinGold: Int)
    }

    /// `currentStreak` ve `todayCounted` sunucunun alanlarıdır; biri `nil` ise okunmadı.
    public static func hal(currentStreak: Int?, todayCounted: Bool?) -> Hal {
        guard let seri = currentStreak, let bugun = todayCounted else { return .okunmadi }
        if bugun { return .tutuldu(yarinGold: SKSeriGold.gold(gun: seri + 1)) }
        return seri > 0 ? .koru : .basla
    }
}
