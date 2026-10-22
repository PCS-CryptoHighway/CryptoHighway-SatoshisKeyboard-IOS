//
//  SKKlavyeKusanmaAgi.swift
//  CryptoHighway · Satoshi's Keyboard · klavye kuşanmanın AĞ UCU (Blok 269 · T5)
//
//  Saf kural `SKKlavyeKusanma.kus(id:gonder:)`ın uygulamadaki taşıyıcısı:
//  kimlikli `SKM3Istemci.gonder`. Hata sunucunun satırına çevrilir —
//  önce iki dilli oyuncu cümlesi (`sunucuSozu`), sonra sunucunun `message`ı;
//  kodsuz 404 (slot bayrağı kapalı, gövde yalnız "Not Found") satırsız
//  kalır ve sinema kendi kapalı satırını yazar.
//

import Foundation

/// Cevap gövdesi `GET /sk/keyboard/equipped` ile aynı; burada yalnız "oldu" okunur.
private struct SKKusanmaCevapDTO: Decodable {}

/// `GET /sk/keyboard/equipped` — bitiş sinemasının SK·AI satırı için yalnız klavyeler.
enum SKStandardArtisi: Equatable {
    case arti(Int)
    case okunamadi
}

private struct SKKusanmaDurumuDTO: Decodable {
    let keyboards: [SKDenemeKlavyesiDTO]
}

extension SKKlavyeKusanma {
    @MainActor
    static func kus(id: String) async -> SKKusanmaSonucu {
        // KARAR 93 (Blok 240): yerel oturum yoksa onaylı hesap cümlesi, OFFLINE değil.
        guard SKM3Istemci.istenebilir else {
            return SKM3Istemci.oturumsuz ? .reddedildi(satir: SKM3KokDurumu.hesap.metin) : .ulasilamadi
        }
        let client = APIClient()
        return await SKKlavyeKusanma.kus(id: id, gonder: { yol, govde in
            do {
                let _: SKKusanmaCevapDTO = try await SKM3Istemci.gonder(yol, govde: govde, client: client)
                return .tamam
            } catch let e as APIError {
                guard case .server(let status, _) = e else { return .ulasilamadi }
                let kodsuz404 = status == 404 && e.backendCode == nil
                return .ret(durum: status, kod: e.backendCode,
                            satir: e.sunucuSozu ?? (kodsuz404 ? nil : e.errorDescription))
            } catch {
                return .ulasilamadi
            }
        })
    }

    /// Standard'ın sunucudaki artısı (bitiş sinemasının "Your Standard is +N").
    /// Slot bayrağı kapalı (404) → terminal varsayılan yuvada, Standard +0
    /// (Server `kusanma.route.ts` başlığı). Ulaşılamazsa `.okunamadi`: sinema
    /// SK·AI satırını çizmez (sayı uydurulmaz).
    @MainActor
    static func standardArtisi() async -> SKStandardArtisi {
        guard SKM3Istemci.istenebilir else { return .okunamadi }
        do {
            let d: SKKusanmaDurumuDTO = try await SKM3Istemci.al("/sk/keyboard/equipped", client: APIClient())
            return .arti(d.keyboards.filter { $0.tier == "standard" && $0.trialEndsAt == nil }.map(\.plus).max() ?? 0)
        } catch APIError.server(let status, _) where status == 404 {
            return .arti(0)
        } catch {
            return .okunamadi
        }
    }
}
