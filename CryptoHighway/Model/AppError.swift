//
//  AppError.swift
//  CryptoHighway
//
//  Centralized error handling
//

import Foundation

/// App-specific error codes
enum AppErrorCode: String {
    // Firebase Authentication Errors
    case emailInUse = "EMAIL_IN_USE"
    case invalidEmail = "INVALID_EMAIL"
    case weakPassword = "WEAK_PASSWORD"
    case userDisabled = "USER_DISABLED"
    case userNotFound = "USER_NOT_FOUND"
    case wrongPassword = "WRONG_PASSWORD"
    case tooManyRequests = "TOO_MANY_REQUESTS"
    case network = "NETWORK"
    case operationNotAllowed = "OPERATION_NOT_ALLOWED"
    case expiredActionCode = "EXPIRED_ACTION_CODE"
    case invalidCredential = "INVALID_CREDENTIAL"
    case expiredToken = "EXPIRED_TOKEN"
    case requiresRecentLogin = "REQUIRES_RECENT_LOGIN"

    // Backend Specific Errors
    case unknownError = "UNKNOWN_ERROR"
    case entityNotFound = "ENTITY_NOT_FOUND"
    case entityAlreadyExists = "ENTITY_ALREADY_EXISTS"
    case foreignKeyConstraintFailed = "FOREIGN_KEY_CONSTRAINT_FAILED"
    case validationError = "VALIDATION_ERROR"
    case internalError = "INTERNAL_ERROR"
    case limitReached = "LIMIT_REACHED"
    case insufficientGold = "INSUFFICIENT_GOLD"
    case insufficientUSD = "INSUFFICIENT_USD"
    case insufficientFunds = "INSUFFICIENT_FUNDS"
    case keyboardRequired = "KEYBOARD_REQUIRED"
    /// KARAR 67 — rozet pasifi sahip olunmayan eşyadan seçilemez.
    case passiveNotOwned = "PASSIVE_NOT_OWNED"
    // Misafir kapısı (account-link.guard.ts): claim/emir yolları adlı hesap
    // ister; istemci bu kodu "önce hesabını bağla" köprüsüne çevirir.
    case accountLinkRequired = "ACCOUNT_LINK_REQUIRED"
    // Misafir BAĞLAMA kapıları (guest.service.ts). Bunlar `AuthErrorCode`
    // DEĞİL sunucu kodudur; eşlenmedikleri sürece oyuncu ham İngilizce
    // `localizedDescription` görüyordu — üstelik misafir→kalıcı DÖNÜŞÜM
    // yolunun tam ortasında.
    case emailTaken = "EMAIL_TAKEN"
    case emailProofRequired = "EMAIL_PROOF_REQUIRED"
    case slotLFAOnly = "SLOT_1_LFA_ONLY"
    case alreadyMaxLevel = "ALREADY_MAX_LEVEL"
    case positionNotFound = "POSITION_NOT_FOUND"
    case positionStateChanged = "POSITION_STATE_CHANGED"
    case signalPositionLocked = "SIGNAL_POSITION_LOCKED"

    // Refinement / Quantum Forge specific (Plan §35)
    case targetItemNotFound = "TARGET_ITEM_NOT_FOUND"
    case notRefineable = "NOT_REFINEABLE"
    case refineMasterInsufficient = "REFINE_MASTER_INSUFFICIENT"
    case sacrificeRequired = "SACRIFICE_REQUIRED"
    case sacrificeNotFound = "SACRIFICE_NOT_FOUND"
    case sacrificeTypeMismatch = "SACRIFICE_TYPE_MISMATCH"
    case sacrificeSameStack = "SACRIFICE_SAME_STACK"
    case sacrificeLevelInvalid = "SACRIFICE_LEVEL_INVALID"
    case copyScrollNotAllowed = "COPY_SCROLL_NOT_ALLOWED"
    case copyScrollInsufficient = "COPY_SCROLL_INSUFFICIENT"
    case boostScrollInsufficient = "BOOST_SCROLL_INSUFFICIENT"
    case insufficientItem = "INSUFFICIENT_ITEM"

    // ═══ SUNUCU SÖZLEŞMESİ — 20.29 (2026-09-06) ══════════════════════════
    // ÖLÇÜLDÜ: sunucunun `ErrorCode` enum'undaki 17 koddan **8'i** iOS'ta
    // HİÇBİR YERDE geçmiyordu. Sonuç bu dosyanın kendi tarihçesinde üç kez
    // yazılı olan kusur: karşılığı olmayan kod → oyuncu "An error occurred"
    // görür. En pahalısı `AGE_REQUIREMENT_NOT_MET`ti: sunucu o kodu TAM DA
    // istemci doğru cümleyi kurabilsin diye eklemişti (`error.ts` yorumu:
    // *"403'ün varsayılanı INVALID_CREDENTIAL'dı; istemci 'yetkiniz yok'
    // diyordu"*) ve istemci onu HİÇ öğrenmemişti — kayıt hunisinin tam
    // ortasında. Nöbet: `tools/numbers/hata_sozlesmesi_guard.py`.
    case conflict = "CONFLICT"
    case unauthorizedRequest = "UNAUTHORIZED_REQUEST"
    case forbiddenRequest = "FORBIDDEN_REQUEST"
    case ageRequirementNotMet = "AGE_REQUIREMENT_NOT_MET"
    case rateLimited = "RATE_LIMITED"
    case rateLimitedNetwork = "RATE_LIMITED_NETWORK"
    case rateLimitedUser = "RATE_LIMITED_USER"
    case rateLimitedSignup = "RATE_LIMITED_SIGNUP"

    // MODERASYON — App Store 1.2 yüzeyi (10.6, 2026-09-07).
    //
    // 🔴 Bu altı kod sunucuda ENUM DIŞINDA, `HttpError`a HAM DİZE olarak
    // geçiyor. Sözleşme nöbeti yalnız enum'a baktığı için hepsi görünmezdi
    // ve oyuncu engelle/şikâyet düştüğünde jenerik bir cümle görüyordu
    // ([[feedback_arac_kapsami]]: aracın VARLIĞI kapsamı değildir).
    case chatMsgNotFound = "CHAT_MSG_NOT_FOUND"
    case reportSelf = "REPORT_SELF"
    case reportNoMessage = "REPORT_NO_MESSAGE"
    case reportNoReason = "REPORT_NO_REASON"
    case blockSelf = "BLOCK_SELF"
    case blockNoTarget = "BLOCK_NO_TARGET"

    // General
    case unknown = "UNKNOWN"
}

/// Standardized application error
struct AppError: Error, Equatable, Identifiable {
    let id = UUID()
    let code: AppErrorCode
    /// i18n key (e.g., "errors.auth.emailAlreadyInUse")
    let key: String
    /// Dynamic message from backend
    let dynamicMessage: String?
    /// Sunucunun iki dilli oyuncu cümlesi, uygulama dilinde (`APIError.sunucuSozu`;
    /// DERSLER KARAR 85: yalnız `istemciyeAcik` hatanın `details.en/tr`si).
    let sunucuSozu: String?
    /// Original error for debugging
    let original: Error?

    init(code: AppErrorCode, key: String, dynamicMessage: String? = nil, original: Error? = nil,
         sunucuSozu: String? = nil) {
        self.code = code
        self.key = key
        self.dynamicMessage = dynamicMessage
        self.original = original
        self.sunucuSozu = sunucuSozu
    }

    /// Localized message from key
    ///
    /// BUG-AVI / KALKAN §6-1 (2026-08-09) — SIRA TERSİNE ÇEVRİLDİ: eski hâl
    /// sunucunun HAM mesajını (dynamicMessage) çeviri anahtarının ÖNÜNDE
    /// döndürüyordu; ErrorMapper'ın 40+ girişlik EN/TR tablosu satın alma
    /// yolunda ÖLÜYDÜ — Türkçe cihazdaki oyuncu "Pack not found or inactive"
    /// görüyordu. Doğru öncelik: tablo KONUŞUYORSA tablo (kopma anında
    /// oyuncunun dilinde cümle); anahtar çözülmüyorsa sunucu mesajı (ham ama
    /// bilgili); o da yoksa anahtar. NSLocalizedString anahtarı bulamazsa
    /// anahtarın kendisini döndürür — karşılaştırma bu sözleşmeye dayanır.
    ///
    /// iOS Blok 137 (DERSLER KARAR 85, Server Blok 125): sunucu reddin KENDİ
    /// cümlesini iki dilde yolladıysa (`details: {…, en, tr}`) o, tablonun da
    /// önündedir — ham mesaj değil, oyuncunun dilinde yazılmış sözdür (ör.
    /// `SK_ITEM_NOT_TRANSFERABLE` = Server `SK_AKTARIM_METNI(_TR)`). Tablo yedek.
    var localizedMessage: String {
        if let sunucuSozu, !sunucuSozu.isEmpty {
            return sunucuSozu
        }
        let localized = AppLocale.t(key)
        if localized != key {
            return localized
        }
        if let dynamicMessage = dynamicMessage, !dynamicMessage.isEmpty {
            return dynamicMessage
        }
        return localized
    }

    static func == (lhs: AppError, rhs: AppError) -> Bool {
        return lhs.code == rhs.code && lhs.key == rhs.key && lhs.dynamicMessage == rhs.dynamicMessage
            && lhs.sunucuSozu == rhs.sunucuSozu
    }
}

extension AppError: LocalizedError {
    var errorDescription: String? {
        return localizedMessage
    }
}
