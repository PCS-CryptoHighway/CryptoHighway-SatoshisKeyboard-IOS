//
//  SKUyanisKapisi.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C1 · h.52 · h.46a)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Uyanışı KİM görür, uyanış BAŞLARKEN ve BİTİNCE ne yazılır. Tek dosya:
//  kapıyı açan koşul ile kapıyı kapatan kayıt ayrı yerlerde yaşarsa bir gün
//  ayrışırlar (`SKKabukKarti`nin "tek anahtar, üç hâl" gerekçesi). Kuralların
//  kendisi saf tabloda: `SKUyanisKapiKurali` (nöbet U4 koşturur). Tasarım:
//  DURUM.md › "h.52 · KAPI ↔ SUNUCU TASARIM NOTU".
//
//  ═══ KAPI (h.52 + tasarım ilkesi, Reader 2026-09-24) ══════════════════════
//  Hesap başına: sunucunun `SkOnboarding` kaydı (önbellek `SKUyanisHesapKaydi`,
//  prefetch'te dolar) karar verir; sunucu cevap vermezse cihaz işareti
//  `sk_uyanis`. 1.3 hesabı / tek seferlik kart / Classic'in yeni-kullanıcı
//  işareti için ayrı yol YOK (App Store'da 0 oyuncu): bitirmemiş her hesap
//  uyanışı bir kez görür.
//
//  ═══ ÇIKIŞ (h.46a) + VARIŞ (plan §0.3) ════════════════════════════════════
//  Seçim ezilmez. Kabuk sorusunu cevaplamış oyuncu (Classic'teyse Classic)
//  seçtiği kabuğa döner; hiç cevaplamamış oyuncu SK'ye geçer. Varış düğmenin
//  dediği yer: SK'de Fun › Terminal, Classic'te Classic'in Terminal'i.
//  Cevapsız oyuncunun seçimi uyanış BAŞLARKEN SK yazılır: uyanış yarıda
//  kesilir ve oyuncu bir yoldan kabuğa düşerse varsayılan Classic'te
//  açılmasın (denetçi uyarısı, 2026-09-24).
//
//  ═══ `yayinda` — BAYRAKLA KAPALI DOĞAR ════════════════════════════════════
//  Plan §0.1 madde 5: *"kararsız kalan şey bayrakla kapalı doğar."* Uyanış
//  bugün İSKELETTİR: strike, leaderboard, cüzdan ve arcade vuruşları henüz
//  yok, yani "Open the terminal" düğmesi de yok. Kapı doğal yoldan açılsaydı
//  yeni oyuncu çıkışsız bir sahnede kalırdı. `yayinda` son vuruş ("Open the
//  terminal") yazıldığı gün `true` olur; o güne kadar uyanışı yalnız
//  `-skBeat` (DEBUG) açar. `yayinda` yalnız KAPI KARARINI bağlar: hesap
//  kaydı (`beat` · `complete`) oturum varsa `yayinda`dan bağımsız yazılır
//  (Blok 245, `SKUyanisKayitKurali`) — Server denemesi bitişten başlar.
//
//  ═══ KAYIT ════════════════════════════════════════════════════════════════
//  `sk_uyanis` CİHAZ anahtarıdır (`HesapKapsami.cihazAnahtarlari`); kapı onu
//  yalnız sunucu cevap vermezken okur (bitiş garantisi de okur: cihazda
//  bitmiş uyanışın `complete`i kaybolduysa açılışta yeniden gönderilir —
//  yalnız `sk_uyanis_uid`deki BİTİREN hesap için).
//  Yarıda kalan uyanış bitiş YAZMAZ: sonraki açılış baştan başlar
//  (prototip: *"a reload starts the minute again"*).
//

import Foundation

@MainActor
enum SKUyanisKapisi {

    static let anahtar = "sk_uyanis"

    /// Uyanışı bu cihazda BİTİREN hesabın uid'si (Blok 245, karar 3 yeniden
    /// açıldı). Yalnız bitiş garantisi okur; kapı okumaz (kapı kararı aynı).
    static let uidAnahtari = "sk_uyanis_uid"

    /// Bitiren hesap — eski kurulumda (anahtar yokken) nil.
    static var bitirenUid: String? {
        UserDefaults.standard.string(forKey: uidAnahtari)
    }

    /// Son vuruş ("Open the terminal") yazılana kadar `false` (dosya başlığı).
    static let yayinda = false

    /// Uyanış bu cihazda bitirildi mi — sunucu bilinmiyorken yedek.
    static var bitti: Bool {
        UserDefaults.standard.bool(forKey: anahtar)
    }

    /// `startMainFlow()`in TEK sorusu. Senkron: kök kurulmadan cevaplanır;
    /// sunucu cevabı prefetch'te önbelleğe alınmıştır.
    static var acik: Bool {
        SKUyanisKapiKurali.acik(
            probe: SKUyanisProbu.baslangic != nil && !SKUyanisProbu.tuketildi,
            yayinda: yayinda,
            hesap: SKUyanisHesapKaydi.durum,
            cihazBitti: bitti
        )
    }

    /// Prefetch'in sorusu: kapı için sunucuya sorulacak mı. Yayında değilken
    /// cevap kapıyı değiştiremez ⇒ kapı okuması yok (kayıt yazma ve bitiş
    /// garantisi bundan bağımsızdır — `SKUyanisKayitKurali`).
    static var sorguGerekli: Bool { yayinda }
}

// MARK: - Başlangıç ve çıkış

@MainActor
enum SKUyanisKaydi {

    /// Uyanış kökü kurulurken (`AppCoordinator`). Dönen değer h.46a'nın
    /// girdisidir: oyuncu kabuk sorusunu BAŞLAMADAN önce cevaplamış mıydı.
    /// Cevapsızsa seçim şimdi SK yazılır (dosya başlığı › ÇIKIŞ). Probe
    /// (`-skBeat`) yalıtımdır: kalıcı seçim yazmaz.
    static func basla() -> Bool {
        let yanitliydi = SKKabukKarti.yanitlandi
        if !yanitliydi && SKUyanisProbu.baslangic == nil {
            SKKabukKarti.yanitla(.sk)
        }
        return yanitliydi
    }

    /// "Open the terminal" — uyanışın TEK çıkışı (not §3). Sıra: bitiş
    /// kaydı (cihaz + hesap) → h.46a kabuk çıkışı → varış.
    @discardableResult
    static func tamamla(basladigindaYanitliydi: Bool) -> SKUyanisVaris {
        UserDefaults.standard.set(true, forKey: SKUyanisKapisi.anahtar)
        // Bitiren hesap (garanti yalnız ona çalışır); probe ve oturumsuz bitiş yazmaz.
        if let uid = SKUyanisKayitKurali.bitirenUidYazilir(uid: SKUyanisHesapKaydi.oturumUid,
                                                          probe: SKUyanisProbu.baslangic != nil) {
            UserDefaults.standard.set(uid, forKey: SKUyanisKapisi.uidAnahtari)
        }
        SKUyanisHesapKaydi.tamamlaYaz()
        let cikis = SKUyanisKapiKurali.cikis(basladigindaYanitliydi: basladigindaYanitliydi)
        switch cikis {
        case .skTerminal:
            SKKabukKarti.yanitla(.sk)
            // Plan Ek B iOS-A: karşılama turu SK kohortunda tetiklenmez. Tur
            // kodda kalır (eksiltme yok); yalnız bu oyuncu için bekleyen iş söner.
            UserDefaults.standard.set(false, forKey: "welcomeCarouselPending")
        case .secimiKoru:
            break
        }
        // Varış: kabuk yukarıda korundu; pil bir KONUMDUR — SK'de "Open the
        // terminal" Fun › Terminal'e iner (plan §0.3), pil Ranked'de kalmış olsa
        // da (orkestra denetimi 13). Classic'te Classic'in Terminal'i (coordinator).
        let varis = SKUyanisKapiKurali.varis(cikis: cikis, classic: SKKabukSecimi.ortak.mod == .classic)
        if varis == .skFunTerminal { SKKabukDurumu.ortak.sec(.terminal, "fun") }
        SKUyanisProbu.tuketildi = true
        return varis
    }
}

// MARK: - `-skBeat <vuruş>` (yalnız DEBUG)

/// Kapıyı zorla açar ve akışı o vuruşta başlatır (prototipin `jumpToBeat`ı).
/// Vuruşun ihtiyacı gerçek kaynaktan gelir; yoksa dürüst OFFLINE. Sahte
/// oturum, sahte fiyat, kayıt oynatma YOK. Release'te argüman okunmaz.
enum SKUyanisProbu {
    /// Probe kapıyı süreç başına BİR KEZ açar: uyanış bitince
    /// `startMainFlow()` yeniden koşar ve kabuğa inmelidir, uyanışa değil.
    @MainActor static var tuketildi = false

    static let baslangic: SKVurus? = {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        guard let ix = a.firstIndex(of: "-skBeat"), ix + 1 < a.count else { return nil }
        return SKVurus(rawValue: a[ix + 1])
        #else
        return nil
        #endif
    }()
}
