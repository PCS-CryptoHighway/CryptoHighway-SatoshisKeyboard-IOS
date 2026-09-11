//
//  RecordHallKaynak.swift
//  CryptoHighway
//
//  KAYIT SALONUNUN VERİ KAPISI — canlı `Position` satırları çekirdeğin
//  tiplerine burada çevrilir (2026-09-11).
//
//  ═══ NİYE AYRI DOSYA ══════════════════════════════════════════════════════
//  `RecordHallReading` bilerek BAĞIMLILIKSIZ (yalnız `Foundation`) ve öyle
//  kalmalı: saf fonksiyon mutasyonla sınanabilir, `View` gövdesine gömülmüş
//  bir `if` sınanamaz. Ağ modelini çekirdeğe sokmak o saflığı bozardı.
//  Çeviri burada durur: TEK YÖNLÜ, ham `Position` → `RecordHallPosition`.
//
//  ═══ ÇEVİRİ BİR İDDİADIR — BU YÜZDEN KAYBEDEN SATIR SAYILIR ══════════════
//  Sunucunun fiyat alanları DİZEDİR (`entryPrice: String`). Bir dizeyi sayıya
//  çevirmek her zaman başarılı DEĞİLDİR ve başarısız çeviri sessizce sıfır
//  döndürürse "giriş fiyatı 0" diye bir YALAN doğar. Bu yüzden:
//    · zorunlu alan çevrilemezse SATIR DÜŞER (nil) — uydurma satır yok,
//    · düşen satırlar `atlanan` ile SAYILIR; sayı sıfır değilse ekranda
//      söylenir. Sessizce kaybolan satır, olmayan satırla aynı şekle sahiptir
//      ve o şekil bu deponun en pahalı kusurudur.
//
//  ═══ YALNIZ KAPANMIŞ SATIR ════════════════════════════════════════════════
//  Salon KAPANMIŞ dosyaları okur. Açık pozisyon bir kayıt değil bir niyettir;
//  `closedAt` yoksa satır salona girmez.
//
//  ⚠ ZİNCİR SATIRLARI (ROWS) BU TURDA YOK: istemcide oyuncunun KENDİ
//    LFA koşu geçmişini veren bir uç YOK (ölçüldü: `LFAService` içinde
//    `history`/`scores` ucu bulunmuyor). "Henüz koşmadın" yazmak, koşmuş bir
//    oyuncuya YALAN olurdu; o yüzden bölüm hiç çizilmiyor ve sebebi içerik
//    paketinin `kalan` satırına yazıldı.
//
import Foundation

enum RecordHallKaynak {
    /// Sunucunun tarih dizelerini okur. İki biçim de denenir: kesirli saniyeli
    /// ve kesirsiz. Çözemezse `nil` — uydurma tarih basılmaz.
    private static let isoKesirli: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    private static let isoDuz: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    static func tarih(_ ham: String?) -> Date? {
        guard let ham, !ham.isEmpty else { return nil }
        return isoKesirli.date(from: ham) ?? isoDuz.date(from: ham)
    }

    /// Fiyat dizesini `Decimal`e çevirir. Boş/çözülemeyen değer `nil` döner —
    /// SIFIR DÖNMEZ: sıfır bir fiyattır ve "bilinmiyor" değildir.
    static func fiyat(_ ham: String?) -> Decimal? {
        guard let ham, !ham.isEmpty else { return nil }
        return Decimal(string: ham, locale: Locale(identifier: "en_US_POSIX"))
    }

    /// Çevirinin sonucu: dönen satırlar + KAÇ satırın düştüğü.
    struct Sonuc {
        let dosyalar: [RecordHallPosition]
        /// Zorunlu alanı çözülemediği için düşen satır sayısı. Sıfır değilse
        /// ekranda SÖYLENİR; sessiz kayıp kayıptır.
        let atlanan: Int
    }

    /// Kapanmış pozisyonları çekirdeğin tipine çevirir.
    static func dosyalar(_ pozisyonlar: [Position]) -> Sonuc {
        var out: [RecordHallPosition] = []
        var atlanan = 0
        for p in pozisyonlar {
            guard let acildi = tarih(p.openedAt),
                  let kapandi = tarih(p.closedAt),
                  let giris = fiyat(p.entryPrice) else {
                atlanan += 1
                continue
            }
            out.append(RecordHallPosition(
                id: p.id,
                symbol: p.symbol,
                // `leverage` yoksa 1: güç çarpanının yokluğu "çarpansız"
                // demektir, "bilinmiyor" değil (sunucu kolonu opsiyonel).
                power: max(1, p.leverage ?? 1),
                entry: giris,
                liquidationLine: fiyat(p.liquidationPrice),
                targetLine: fiyat(p.takeProfitPrice),
                stopLine: fiyat(p.stopLossPrice),
                closePrice: fiyat(p.closePrice),
                closeReason: RecordHallCloseReason.from(raw: p.closeReason),
                openedAt: acildi,
                closedAt: kapandi))
        }
        // Yeni dosya üstte.
        return Sonuc(dosyalar: out.sorted { ($0.closedAt ?? $0.openedAt) > ($1.closedAt ?? $1.openedAt) },
                     atlanan: atlanan)
    }

    /// Deseni yazan YEDİNCİ dosyanın kapanış anı — seans o an yazılır.
    /// Saat GİRDİDİR: `Date()` burada da yok, kaynak satırın kendi zamanı.
    static func atamaAni(_ dosyalar: [RecordHallPosition]) -> Date? {
        let dususler = dosyalar
            .filter(\.isFall)
            .sorted { ($0.closedAt ?? $0.openedAt) < ($1.closedAt ?? $1.openedAt) }
        guard dususler.count >= RecordHallReading.filesRequired else { return nil }
        let yedinci = dususler[RecordHallReading.filesRequired - 1]
        return yedinci.closedAt ?? yedinci.openedAt
    }
}
