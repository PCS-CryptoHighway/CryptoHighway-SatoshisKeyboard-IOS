//
//  PromptService.swift
//  CryptoHighway
//
//  V3 Prompt / Radar Intel endpoints
//  GET  /v3/prompts/radar — get radar intel data
//  POST /v3/prompts/execute — execute a prompt
//

import Combine
import Foundation

// MARK: - Response Models

struct RadarIntel: Decodable {
    let signals: [RadarSignal]?
    let updatedAt: String?
}

struct RadarSignal: Identifiable, Decodable {
    let id: String?
    let symbol: String?
    let direction: String?
    let confidence: Double?
    let source: String?

    var _id: String { id ?? UUID().uuidString }
}

struct RadarIntelResponse: Decodable {
    let data: RadarIntel?
}

struct ExecutePromptRequest: Encodable {
    let technology: String
    let directive: String
}

struct PromptResult: Decodable {
    let output: String?
    let status: String?
}

struct ExecutePromptResponse: Decodable {
    let data: PromptResult?
}

// MARK: - Service

final class PromptService {
    static let shared = PromptService()
    private let client = APIClient()
    private init() {}

    /// Get radar intel data
    func getRadarIntel(
        bearerToken: String
    ) -> AnyPublisher<RadarIntelResponse, APIError> {
        let endpoint = Endpoint(path: "/v3/prompts/radar", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    /// Execute a prompt
    func executePrompt(
        technology: String,
        directive: String,
        bearerToken: String
    ) -> AnyPublisher<ExecutePromptResponse, APIError> {
        let endpoint = Endpoint(path: "/v3/prompts/execute", method: .POST)
        let body = ExecutePromptRequest(technology: technology, directive: directive)
        return client.send(
            endpoint,
            body: body,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
