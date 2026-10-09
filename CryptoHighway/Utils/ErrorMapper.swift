//
//  ErrorMapper.swift
//  CryptoHighway
//
//  Error mapping utility
//

import FirebaseAuth
import Foundation

/// Maps various error types to AppError
struct ErrorMapper {

    // MARK: - Firebase Error Mapping

    private static let firebaseErrorMap:
        [AuthErrorCode: (code: AppErrorCode, key: String)] = [
            .emailAlreadyInUse: (
                code: .emailInUse, key: "errors.auth.emailAlreadyInUse"
            ),
            .invalidEmail: (
                code: .invalidEmail, key: "errors.auth.invalidEmail"
            ),
            .weakPassword: (
                code: .weakPassword, key: "errors.auth.weakPassword"
            ),
            .userDisabled: (
                code: .userDisabled, key: "errors.auth.userDisabled"
            ),
            .userNotFound: (
                code: .userNotFound, key: "errors.auth.userNotFound"
            ),
            .wrongPassword: (
                code: .wrongPassword, key: "errors.auth.wrongPassword"
            ),
            .tooManyRequests: (
                code: .tooManyRequests, key: "errors.auth.tooManyRequests"
            ),
            .networkError: (code: .network, key: "errors.auth.network"),
            .operationNotAllowed: (
                code: .operationNotAllowed,
                key: "errors.auth.operationNotAllowed"
            ),
            .expiredActionCode: (
                code: .expiredActionCode, key: "errors.auth.expiredActionCode"
            ),
            .invalidCredential: (
                code: .invalidCredential, key: "errors.auth.invalidCredential"
            ),
            .requiresRecentLogin: (
                code: .requiresRecentLogin,
                key: "errors.auth.requiresRecentLogin"
            ),
        ]

    // MARK: - Backend Error Mapping

    private static let backendErrorMap:
        [String: (code: AppErrorCode, key: String)] = [
            // ── 10.7 SOSYAL SÖZLEŞME (2026-09-10) — friend · gift · barter · clash · invite (oda daveti): 67 kod.
            //    52 + 15: tarayıcının üç kör noktası aynı gün ölçüldü (virgüllü çağrı · motor `kod:` · photon/room).
            // Eskiden HİÇBİRİ eşlenmiyordu; sunucunun İngilizce cümlesi ham basılıyordu.
            // Kova status'a göre (404 entityNotFound · 400 validationError · 403 forbidden · 409 conflict).
            "BARTER_BAD_ITEMS": (code: .validationError, key: "errors.social.barterBadItems"),
            "BARTER_BLOCKED": (code: .forbiddenRequest, key: "errors.social.barterBlocked"),
            "BARTER_CURRENCY": (code: .validationError, key: "errors.social.barterCurrency"),
            "BARTER_DUPLICATE_ITEM": (code: .validationError, key: "errors.social.barterDuplicateItem"),
            "BARTER_EMPTY": (code: .validationError, key: "errors.social.barterEmpty"),
            "BARTER_EXPIRED": (code: .validationError, key: "errors.social.barterExpired"),
            "BARTER_ITEM_NOT_FOUND": (code: .entityNotFound, key: "errors.social.barterItemNotFound"),
            "BARTER_NOT_FOUND": (code: .entityNotFound, key: "errors.social.barterNotFound"),
            "BARTER_NOT_FRIEND": (code: .forbiddenRequest, key: "errors.social.barterNotFriend"),
            "BARTER_NOT_OWNER": (code: .forbiddenRequest, key: "errors.social.barterNotOwner"),
            "BARTER_NOT_PARTY": (code: .forbiddenRequest, key: "errors.social.barterNotParty"),
            "BARTER_NOT_PENDING": (code: .validationError, key: "errors.social.barterNotPending"),
            "BARTER_NO_TARGET": (code: .validationError, key: "errors.social.barterNoTarget"),
            "BARTER_RACE": (code: .conflict, key: "errors.social.barterRace"),
            "BARTER_SELF": (code: .validationError, key: "errors.social.barterSelf"),
            "CLASH_ALREADY_IN_MATCH": (code: .conflict, key: "errors.social.clashAlreadyInMatch"),
            "CLASH_ALREADY_RAISED": (code: .validationError, key: "errors.social.clashAlreadyRaised"),
            "CLASH_BAD_COUNTER": (code: .unknownError, key: "errors.social.clashBadCounter"),
            "CLASH_BAD_MOVES": (code: .validationError, key: "errors.social.clashBadMoves"),
            "CLASH_BLOCKED": (code: .forbiddenRequest, key: "errors.social.clashBlocked"),
            "CLASH_DISABLED": (code: .entityNotFound, key: "errors.social.clashDisabled"),
            "CLASH_NOT_ACTIVE": (code: .validationError, key: "errors.social.clashNotActive"),
            "CLASH_NOT_FOUND": (code: .entityNotFound, key: "errors.social.clashNotFound"),
            "CLASH_NOT_INVITEE": (code: .forbiddenRequest, key: "errors.social.clashNotInvitee"),
            "CLASH_NOT_PENDING": (code: .validationError, key: "errors.social.clashNotPending"),
            "CLASH_NOT_PLAYER": (code: .forbiddenRequest, key: "errors.social.clashNotPlayer"),
            "CLASH_NO_OPPONENT": (code: .validationError, key: "errors.social.clashNoOpponent"),
            "CLASH_NO_SEED": (code: .validationError, key: "errors.social.clashNoSeed"),
            "CLASH_RACE": (code: .conflict, key: "errors.social.clashRace"),
            "CLASH_RAISE_RACE": (code: .conflict, key: "errors.social.clashRaiseRace"),
            "CLASH_SELF": (code: .validationError, key: "errors.social.clashSelf"),
            "CLASH_STAKE_MAX": (code: .validationError, key: "errors.social.clashStakeMax"),
            "CLASH_TURN_RACE": (code: .conflict, key: "errors.social.clashTurnRace"),
            "FRIEND_ACCEPTER_NOT_FOUND": (code: .entityNotFound, key: "errors.social.friendAccepterNotFound"),
            "FRIEND_ALREADY": (code: .validationError, key: "errors.social.friendAlready"),
            "FRIEND_BLOCKED": (code: .forbiddenRequest, key: "errors.social.friendBlocked"),
            "FRIEND_NOT_RECIPIENT": (code: .forbiddenRequest, key: "errors.social.friendNotRecipient"),
            "FRIEND_REQUESTER_NOT_FOUND": (code: .entityNotFound, key: "errors.social.friendRequesterNotFound"),
            "FRIEND_REQUEST_EXISTS": (code: .validationError, key: "errors.social.friendRequestExists"),
            "FRIEND_REQUEST_NOT_FOUND": (code: .entityNotFound, key: "errors.social.friendRequestNotFound"),
            "FRIEND_REQUEST_NOT_PENDING": (code: .conflict, key: "errors.social.friendRequestNotPending"),
            "FRIEND_SELF": (code: .validationError, key: "errors.social.friendSelf"),
            "FRIEND_USER_NOT_FOUND": (code: .entityNotFound, key: "errors.social.friendUserNotFound"),
            "GIFT_BAD_QUANTITY": (code: .validationError, key: "errors.social.giftBadQuantity"),
            "GIFT_BLOCKED": (code: .forbiddenRequest, key: "errors.social.giftBlocked"),
            "GIFT_CLAIMED": (code: .conflict, key: "errors.social.giftClaimed"),
            "GIFT_CODE_INVALID": (code: .validationError, key: "errors.social.giftCodeInvalid"),
            "GIFT_CURRENCY": (code: .validationError, key: "errors.social.giftCurrency"),
            "GIFT_ITEM_NOT_FOUND": (code: .entityNotFound, key: "errors.social.giftItemNotFound"),
            "GIFT_NOT_FOUND": (code: .entityNotFound, key: "errors.social.giftNotFound"),
            "GIFT_NOT_FRIEND": (code: .forbiddenRequest, key: "errors.social.giftNotFriend"),
            "GIFT_NOT_OWNER": (code: .forbiddenRequest, key: "errors.social.giftNotOwner"),
            "GIFT_NO_ITEM": (code: .validationError, key: "errors.social.giftNoItem"),
            "GIFT_NO_TARGET": (code: .validationError, key: "errors.social.giftNoTarget"),
            "GIFT_RETURNED": (code: .conflict, key: "errors.social.giftReturned"),
            "GIFT_SELF": (code: .validationError, key: "errors.social.giftSelf"),
            "GIFT_PACK_USED": (code: .conflict, key: "errors.pack.giftPackUsed"),
            "GIFT_PACK_COSMETIC_ONLY": (code: .validationError, key: "errors.pack.giftPackCosmeticOnly"),
            // KARAR 46 — Server `aktarim.rules.ts` SK_AKTARIM_METNI(_TR) birebir.
            // Yedektir: sunucu `details.en/tr` yollarsa (KARAR 85) o önce çizilir.
            "SK_ITEM_NOT_TRANSFERABLE": (code: .conflict, key: "errors.sk.notTransferable"),
            "BARTER_BAD_QUANTITY": (code: .validationError, key: "errors.social.barterBadQuantity"),
            "CLASH_BAD_SLOT": (code: .validationError, key: "errors.social.clashBadSlot"),
            "CLASH_BAD_TURN": (code: .validationError, key: "errors.social.clashBadTurn"),
            "CLASH_CARD_ALREADY_PLAYED": (code: .conflict, key: "errors.social.clashCardAlreadyPlayed"),
            "CLASH_LOCATION_FULL": (code: .validationError, key: "errors.social.clashLocationFull"),
            "CLASH_LOCATION_LOCKED": (code: .validationError, key: "errors.social.clashLocationLocked"),
            "CLASH_NOT_ENOUGH_ENERGY": (code: .validationError, key: "errors.social.clashNotEnoughEnergy"),
            "CLASH_NOT_IN_HAND": (code: .validationError, key: "errors.social.clashNotInHand"),
            "CLASH_UNKNOWN_CARD": (code: .validationError, key: "errors.social.clashUnknownCard"),
            "INVITE_ALREADY_IN": (code: .conflict, key: "errors.social.inviteAlreadyIn"),
            "INVITE_BLOCKED": (code: .forbiddenRequest, key: "errors.social.inviteBlocked"),
            "INVITE_NOT_FOUND": (code: .entityNotFound, key: "errors.social.inviteNotFound"),
            "INVITE_NOT_FRIEND": (code: .forbiddenRequest, key: "errors.social.inviteNotFriend"),
            "INVITE_NOT_MEMBER": (code: .forbiddenRequest, key: "errors.social.inviteNotMember"),
            "INVITE_SELF": (code: .validationError, key: "errors.social.inviteSelf"),
            "UNKNOWN_ERROR": (
                code: .unknownError, key: "errors.backend.unknown"
            ),
            "ENTITY_NOT_FOUND": (
                code: .entityNotFound, key: "errors.backend.entityNotFound"
            ),
            "ENTITY_ALREADY_EXISTS": (
                code: .entityAlreadyExists,
                key: "errors.backend.entityAlreadyExists"
            ),
            "FOREIGN_KEY_CONSTRAINT_FAILED": (
                code: .foreignKeyConstraintFailed,
                key: "errors.backend.foreignKeyConstraintFailed"
            ),
            "VALIDATION_ERROR": (
                code: .validationError, key: "errors.backend.validation"
            ),
            // Y-07 (2026-08-12) — PARA YOLUNUN EN SESSİZ HATASI.
            //
            // Sunucu bunu ÜÇ yerden atıyor (`purchase.service.ts:250,:366`,
            // `subscription-purchase.service.ts:81`) ve anlamı çok özel:
            // ödeme geçerli ama ürün ARTIK SATILMIYOR — işlem Apple
            // kuyruğunda BİLEREK yaşatılıyor (410 seçilmesinin sebebi de bu,
            // `purchase.service.ts:242-247`de yazılı: 409 olsaydı istemci
            // "zaten işlendi" sanıp transaction'ı finish ederdi).
            // İstemci tarafında karşılığı YOKTU → oyuncu "An error occurred"
            // görüyordu. Ödemesi alınmış olabilecek bir oyuncuya söylenecek
            // en kötü cümle bu.
            "PRODUCT_NOT_DELIVERABLE": (
                code: .operationNotAllowed,
                key: "errors.backend.productNotDeliverable"
            ),
            "INTERNAL_ERROR": (
                code: .internalError, key: "errors.backend.internal"
            ),

            // ═══ 20.29 (2026-09-06) — SUNUCU SÖZLEŞMESİNİN KAPANAN YARISI ═══
            // Sunucunun 17 kodundan 8'i burada YOKTU; her biri oyuncuya
            // "An error occurred" olarak düşüyordu. Dört hız-sınırı kodu AYRI
            // cümleler alır çünkü AYRI gerçekleri söylüyorlar (ağ ↔ hesap ↔
            // e-posta); tek cümleye indirmek oyuncuya yanlış sebebi söylemek olurdu.
            // 🔴 NÖBETİN YAKALADIĞI DOKUZUNCU: `INVALID_CREDENTIAL` enum'da
            // VARDI ama mapper'da YOKTU — yani kod "tanınıyor" görünüyor,
            // oyuncuya yine "An error occurred" düşüyordu. Elle saydığımda
            // (8 eksik) bunu KAÇIRMIŞTIM; kural "enum'da var mı" değil
            // "CÜMLEYE çevriliyor mu" diye sorunca çıktı.
            // ⚠ `errors.auth.invalidCredential` KULLANILAMAZ: o cümle
            // "e-posta veya şifren yanlış" diyor; sunucunun bu kodu 403'ün
            // VARSAYILANI (sahiplik/oturum doğrulanamadı) — yanlış sebebi
            // söylemek yalan olurdu.
            "INVALID_CREDENTIAL": (
                code: .invalidCredential, key: "errors.backend.invalidCredential"
            ),
            "AGE_REQUIREMENT_NOT_MET": (
                // Copy ZATEN vardı (F18.1, ⑧): yaş kapısının kendi cümlesi.
                // Kod eşlenmediği için o cümleye ULAŞILAMIYORDU.
                code: .ageRequirementNotMet, key: "auth.fault.ageGate"
            ),
            "UNAUTHORIZED_REQUEST": (
                code: .unauthorizedRequest, key: "errors.backend.unauthorized"
            ),
            "FORBIDDEN_REQUEST": (
                code: .forbiddenRequest, key: "errors.backend.forbidden"
            ),
            "CONFLICT": (
                code: .conflict, key: "errors.backend.conflict"
            ),
            "RATE_LIMITED": (
                code: .rateLimited, key: "errors.backend.rateLimited"
            ),
            // ── MODERASYON (10.6) — engelle/şikâyet akışının kodları.
            // Bu akışlar `ChatViewModel`de `ErrorMapper.toAppError(e)`
            // üzerinden oyuncuya ÇIKIYOR; kod eşlenmediği için hepsi
            // jenerik cümleye düşüyordu.
            "CHAT_MSG_NOT_FOUND": (
                code: .chatMsgNotFound, key: "chat.error.msgGone"
            ),
            "REPORT_SELF": (
                code: .reportSelf, key: "chat.error.reportSelf"
            ),
            "REPORT_NO_MESSAGE": (
                code: .reportNoMessage, key: "chat.error.reportIncomplete"
            ),
            "REPORT_NO_REASON": (
                code: .reportNoReason, key: "chat.error.reportIncomplete"
            ),
            "BLOCK_SELF": (
                code: .blockSelf, key: "chat.error.blockSelf"
            ),
            "BLOCK_NO_TARGET": (
                code: .blockNoTarget, key: "chat.error.reportIncomplete"
            ),
            "RATE_LIMITED_NETWORK": (
                code: .rateLimitedNetwork, key: "errors.backend.rateLimitedNetwork"
            ),
            "RATE_LIMITED_USER": (
                code: .rateLimitedUser, key: "errors.backend.rateLimitedUser"
            ),
            "RATE_LIMITED_SIGNUP": (
                code: .rateLimitedSignup, key: "errors.backend.rateLimitedSignup"
            ),
            "EXPIRED_TOKEN": (
                code: .expiredToken, key: "errors.backend.expiredToken"
            ),
            "LIMIT_REACHED": (
                code: .limitReached, key: "errors.backend.limitReached"
            ),
            "INSUFFICIENT_GOLD": (
                code: .insufficientGold, key: "errors.backend.insufficientGold"
            ),
            "INSUFFICIENT_USD": (
                code: .insufficientUSD, key: "errors.backend.insufficientUSD"
            ),
            "KEYBOARD_REQUIRED": (
                code: .keyboardRequired, key: "errors.backend.keyboardRequired"
            ),
            // KARAR 67 (Server `v3-badge/badge.service.ts` 400
            // `passive_not_owned`, kod `PASSIVE_NOT_OWNED`) — seçici hatası.
            "PASSIVE_NOT_OWNED": (
                code: .passiveNotOwned, key: "errors.backend.passiveNotOwned"
            ),
            // Misafir kapısı (S1-S10'un son iOS halkası, 2026-08-15):
            // sunucu claim/emir yollarında 403 + bu kodu atar
            // (account-link.guard.ts). Karşılığı yokken misafir ham EN
            // sunucu cümlesi görüyordu; şimdi dilinde dürüst köprü cümlesi
            // alır. Sheet köprüsü hatayı işleyen yüzeyin işidir
            // (.presentAccountLink bildirimi — MainTabView host'u).
            "ACCOUNT_LINK_REQUIRED": (
                code: .accountLinkRequired,
                key: "errors.backend.accountLinkRequired"
            ),

            // Misafir bağlama — dürüst karşılıkları ZATEN yazılıydı
            // (`guest.link.*`) ama bu haritada karşılığı olmadığı için o
            // dala ULAŞILAMIYORDU: sheet yalnız Firebase kodlarını tanıyor,
            // sunucunun 409/403'ü ham cümleye düşüyordu.
            "EMAIL_TAKEN": (
                code: .emailTaken,
                key: "guest.link.takenBody"
            ),
            "EMAIL_PROOF_REQUIRED": (
                code: .emailProofRequired,
                key: "guest.link.proofRequired"
            ),

            // Refinement / Quantum Forge (Plan §35)
            "ALREADY_MAX_LEVEL": (
                code: .alreadyMaxLevel,
                key: "errors.refinement.alreadyMaxLevel"
            ),
            "TARGET_ITEM_NOT_FOUND": (
                code: .targetItemNotFound,
                key: "errors.refinement.targetItemNotFound"
            ),
            "NOT_REFINEABLE": (
                code: .notRefineable,
                key: "errors.refinement.notRefineable"
            ),
            "REFINE_MASTER_INSUFFICIENT": (
                code: .refineMasterInsufficient,
                key: "errors.refinement.refineMasterInsufficient"
            ),
            "SACRIFICE_REQUIRED": (
                code: .sacrificeRequired,
                key: "errors.refinement.sacrificeRequired"
            ),
            "SACRIFICE_NOT_FOUND": (
                code: .sacrificeNotFound,
                key: "errors.refinement.sacrificeNotFound"
            ),
            "SACRIFICE_TYPE_MISMATCH": (
                code: .sacrificeTypeMismatch,
                key: "errors.refinement.sacrificeTypeMismatch"
            ),
            "SACRIFICE_SAME_STACK": (
                code: .sacrificeSameStack,
                key: "errors.refinement.sacrificeSameStack"
            ),
            "SACRIFICE_LEVEL_INVALID": (
                code: .sacrificeLevelInvalid,
                key: "errors.refinement.sacrificeLevelInvalid"
            ),
            "COPY_SCROLL_NOT_ALLOWED": (
                code: .copyScrollNotAllowed,
                key: "errors.refinement.copyScrollNotAllowed"
            ),
            "COPY_SCROLL_INSUFFICIENT": (
                code: .copyScrollInsufficient,
                key: "errors.refinement.copyScrollInsufficient"
            ),
            "BOOST_SCROLL_INSUFFICIENT": (
                code: .boostScrollInsufficient,
                key: "errors.refinement.boostScrollInsufficient"
            ),
            "INSUFFICIENT_ITEM": (
                code: .insufficientItem,
                key: "errors.refinement.insufficientItem"
            ),

            // TP/SL — sunucu RAKAMLI bir cümle döner (bant sınırları mesajın
            // İÇİNDEDİR; `details` tele hiç çıkmaz). `fromAPIError` mapped
            // dalda da `dynamicMessage` taşıdığı için o rakamlar KAYBOLMAZ;
            // buradaki anahtar yalnız fallback'tir.
            "TP_SL_INVALID_LEVEL": (
                code: .validationError, key: "errors.tpsl.invalidLevel"
            ),
            "STOP_LOSS_OUT_OF_BAND": (
                code: .validationError, key: "errors.tpsl.stopLossOutOfBand"
            ),
            "TAKE_PROFIT_OUT_OF_BAND": (
                code: .validationError, key: "errors.tpsl.takeProfitOutOfBand"
            ),
            "STOP_LOSS_UNAVAILABLE": (
                code: .validationError, key: "errors.tpsl.stopLossUnavailable"
            ),
            "TP_SL_CLIENT_OUTDATED": (
                code: .operationNotAllowed, key: "errors.tpsl.clientOutdated"
            ),
            "SIGNAL_POSITION_LOCKED": (
                code: .operationNotAllowed, key: "errors.tpsl.signalLocked"
            ),
            "POSITION_STATE_CHANGED": (
                code: .operationNotAllowed, key: "errors.tpsl.positionStateChanged"
            ),
            "PRICE_FEED_UNAVAILABLE": (
                code: .operationNotAllowed, key: "errors.trade.priceFeedUnavailable"
            ),
        ]

    // MARK: - Fallback

    private static let fallback = (
        code: AppErrorCode.unknown, key: "errors.auth.unknown"
    )

    // MARK: - Main Mapping Function

    /// Converts any error to AppError
    static func toAppError(_ error: Error) -> AppError {
        let nsError = error as NSError

        // Try Firebase Auth Error
        if nsError.domain == AuthErrorDomain,
            let authErrorCode = AuthErrorCode(rawValue: nsError.code),
            let mapped = firebaseErrorMap[authErrorCode]
        {
            return AppError(code: mapped.code, key: mapped.key, original: error)
        }

        // Try API Error
        if let apiError = error as? APIError {
            return fromAPIError(apiError)
        }

        // Ham URLError (APIError'a sarılmamış): `localizedDescription` CİHAZ
        // dilinde konuşur — EN ekranda TR satır basardı (K6 · I-K6-9 dil rolü).
        if let urlError = error as? URLError {
            return AppError(code: .network, key: "errors.auth.network", original: urlError)
        }

        // Try Backend Error Code (from server response)
        if let errorCode = nsError.userInfo["errorCode"] as? String,
            let mapped = backendErrorMap[errorCode]
        {
            return AppError(code: mapped.code, key: mapped.key, original: error)
        }

        // Fallback
        return AppError(code: fallback.code, key: fallback.key, original: error)
    }

    // MARK: - API Error Conversion

    private static func fromAPIError(_ apiError: APIError) -> AppError {
        switch apiError {
        case .invalidURL:
            return AppError(
                code: .internalError,
                key: "errors.api.invalidURL",
                original: apiError
            )

        case .network(let urlError):
            return AppError(
                code: .network,
                key: "errors.auth.network",
                original: urlError
            )

        case .server(let status, let message):
            var extractedMessage: String? = nil
            
            // Try to extract backend error code from server message
            if let message = message,
                let data = message.data(using: .utf8),
                let json = try? JSONSerialization.jsonObject(with: data)
                    as? [String: Any]
            {
                extractedMessage = json["message"] as? String
                
                if let errorCode = json["code"] as? String,
                   let mapped = backendErrorMap[errorCode]
                {
                    return AppError(
                        code: mapped.code,
                        key: mapped.key,
                        dynamicMessage: extractedMessage,
                        original: apiError,
                        sunucuSozu: apiError.sunucuSozu
                    )
                }
            }

            // Handle by status code
            let statusError = handleHTTPStatus(status, message: message)
            return AppError(
                code: statusError.code,
                key: statusError.key,
                dynamicMessage: extractedMessage ?? message,
                original: apiError,
                sunucuSozu: apiError.sunucuSozu
            )

        case .decoding:
            return AppError(
                code: .internalError,
                key: "errors.api.decoding",
                original: apiError
            )

        case .unknown(let underlyingError):
            return toAppError(underlyingError)

        case .emptyResponse:
            return AppError(
                code: .internalError,
                key: "errors.api.emptyResponse",
                original: apiError
            )
        }
    }

    // MARK: - HTTP Status Handler

    private static func handleHTTPStatus(_ status: Int, message: String?) -> (
        code: AppErrorCode, key: String
    ) {
        switch status {
        case 400:
            return (code: .validationError, key: "errors.http.badRequest")
        case 401:
            return (code: .invalidCredential, key: "errors.http.unauthorized")
        case 403:
            return (code: .operationNotAllowed, key: "errors.http.forbidden")
        case 404:
            return (code: .entityNotFound, key: "errors.http.notFound")
        case 409:
            return (code: .entityAlreadyExists, key: "errors.http.conflict")
        case 410:
            // Y-07 — 410 `default`a düşüyordu, yani "An error occurred".
            // Sunucuda 410 BİLİNÇLİ bir sözleşmedir (`purchase.service.ts:242`):
            // "ürün katalogdan kalktı, işlem kuyrukta YAŞASIN". Oyuncuya
            // söylenmesi gereken de tam olarak budur — hata değil, durum.
            return (code: .operationNotAllowed, key: "errors.http.gone")
        case 429:
            return (code: .tooManyRequests, key: "errors.http.tooManyRequests")
        case 500...599:
            return (code: .internalError, key: "errors.http.serverError")
        default:
            return (code: .unknown, key: "errors.http.unknown")
        }
    }
}
