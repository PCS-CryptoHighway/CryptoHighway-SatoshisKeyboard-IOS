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
    case slotLFAOnly = "SLOT_1_LFA_ONLY"
    case alreadyMaxLevel = "ALREADY_MAX_LEVEL"
    case positionNotFound = "POSITION_NOT_FOUND"
    case positionStateChanged = "POSITION_STATE_CHANGED"
    case signalPositionLocked = "SIGNAL_POSITION_LOCKED"

    // General
    case unknown = "UNKNOWN"
}

/// Standardized application error
struct AppError: Error, Equatable, Identifiable {
    let id = UUID()
    let code: AppErrorCode
    /// i18n key (e.g., "errors.auth.emailAlreadyInUse")
    let key: String
    /// Original error for debugging
    let original: Error?

    init(code: AppErrorCode, key: String, original: Error? = nil) {
        self.code = code
        self.key = key
        self.original = original
    }

    /// Localized message from key
    var localizedMessage: String {
        return NSLocalizedString(key, comment: "")
    }

    static func == (lhs: AppError, rhs: AppError) -> Bool {
        return lhs.code == rhs.code && lhs.key == rhs.key
    }
}

extension AppError: LocalizedError {
    var errorDescription: String? {
        return localizedMessage
    }
}
