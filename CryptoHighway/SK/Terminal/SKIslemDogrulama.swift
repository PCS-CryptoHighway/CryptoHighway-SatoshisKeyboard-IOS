//
//  SKIslemDogrulama.swift
//  CryptoHighway · Satoshi's Keyboard · imzalı kaydın yerel doğrulaması (M1-D I-c)
//
//  ═══ NE (mimari notu §3.6 · §9 D3) ════════════════════════════════════════
//  "Bitti/doğru" beyanı kanıt değildir; kanıt oyuncunun elinde doğrulanır.
//  Sunucu kapanan kaydı Ed25519 ile imzalar (`terminal.imza.ts`, canonical
//  `trade-log.rules` V2 AYNEN); burada aynı kanon DTO'nun SAYILARINDAN
//  kurulur (`SKIslemKaydi.kanonik`, `toFixed(8)` biçimi dahil) ve CryptoKit
//  `Curve25519.Signing.PublicKey.isValidSignature` ile denenir. Bağımlılık yok.
//
//  ═══ DTO → KANON (Server `tests/sk/sk-terminal.test.ts` `dtodanKayit`) ════
//  `margin = marginUsd` · `size = sizeUsd` · `payout = payoutUsd` ·
//  `pnlNet = pnlNetUsd` · `openedAt/closedAt` ISO → ms · `mode` fun → play,
//  ranked → craft, **classic → play** (`SKIslemKaydi.kanonModu`; sunucu
//  `skdenMod` Classic satırını `play` imzalar — X406) · `waived = false` ·
//  `costs.total`.
//  Bir sayı bir basamak oynarsa imza tutmaz — biçim sözleşmenin parçasıdır.
//
//  ═══ İMZASIZ KAYIT (S1-b.2 K4) ═════════════════════════════════════════════
//  `signature` null ⇒ kapanış anında sunucuda anahtar yoktu: kısa kod yok,
//  Verify denenmez, satır "unsigned" der. Geriye dönük imza yoktur.
//

import CryptoKit
import Foundation

enum SKIslemDogrulama {
    /// Doğrulamanın üç sonucu: `nil` = imzasız (denenmez).
    enum Sonuc: Equatable { case gecerli, gecersiz }

    /// DTO'dan kanonik kayıt; tarih çözülemezse `nil` (imza denenmez, "Invalid" de denmez).
    static func kanonikKayit(_ t: SKKapaliIslemDTO) -> SKKapanmisIslem? {
        guard let acilis = SKZamanYazisi.tarih(t.openedAt), let kapanis = SKZamanYazisi.tarih(t.closedAt)
        else { return nil }
        let mod = SKIslemKaydi.kanonModu(t.mode)
        return SKKapanmisIslem(
            id: t.id, marketId: t.marketId, side: t.side, leverage: t.leverage,
            margin: t.marginUsd, size: t.sizeUsd, entryPrice: t.entryPrice, exitPrice: t.exitPrice,
            openedAt: (acilis.timeIntervalSince1970 * 1000).rounded(),
            closedAt: (kapanis.timeIntervalSince1970 * 1000).rounded(),
            reason: t.reason, payout: t.payoutUsd, pnlNet: t.pnlNetUsd,
            mode: mod, waived: false, pnlPct: t.pnlPct, maliyetToplami: t.costs.total)
    }

    /// Yerel doğrulama. `nil` = kayıt imzasız ya da anahtar yok (denenmedi).
    static func dogrula(_ t: SKKapaliIslemDTO, anahtar: SKImzaAnahtariDTO?) -> Sonuc? {
        guard let imzaB64 = t.signature, let keyId = t.signatureKeyId, t.signatureVersion != nil else { return nil }
        guard let anahtar else { return nil }
        guard anahtar.alg == "ed25519", anahtar.keyId == keyId,
              let ham = Data(base64Encoded: anahtar.publicKey), ham.count == 32,
              let acik = try? Curve25519.Signing.PublicKey(rawRepresentation: ham),
              let imza = Data(base64Encoded: imzaB64),
              let kayit = kanonikKayit(t)
        else { return .gecersiz }
        let mesaj = Data(SKIslemKaydi.kanonik(kayit).utf8)
        return acik.isValidSignature(imza, for: mesaj) ? .gecerli : .gecersiz
    }

    /// Satırdaki kısa kod: imzanın ilk 10 karakteri + "…" (prototip `slice(0, 10)`).
    static func kisaKod(_ t: SKKapaliIslemDTO) -> String? {
        guard let s = t.signature, !s.isEmpty else { return nil }
        return String(s.prefix(10)) + "…"
    }
}
