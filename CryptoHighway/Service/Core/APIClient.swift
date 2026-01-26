//
//  APIClient.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 18.09.2025.
//

import Alamofire
import Combine
import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case network(URLError)
    case alamofire(AFError)
    case server(status: Int, message: String?)
    case decoding(DecodingError)
    case unknown(Error)
    case emptyResponse

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL."
        case .network(let e): return "Network Error: \(e.localizedDescription)"
        case .alamofire(let e):
            return "Connection Error: \(e.localizedDescription)"
        case .server(let status, let message):
            if let message,
                let data = message.data(using: .utf8),
                let json = try? JSONSerialization.jsonObject(with: data)
                    as? [String: Any]
            {

                // Öncelik: doğrudan "message"
                if let msg = json["message"] as? String, !msg.isEmpty {
                    return msg
                }

                // Alternatif: details.errors.message
                if let details = json["details"] as? [String: Any],
                    let errors = details["errors"] as? [[String: Any]],
                    let firstMessage = errors.first?["message"] as? String
                {
                    return firstMessage
                }
            }

            // fallback
            return "Server (\(status)): \(message ?? "no message")"
        case .decoding(let e):
            return "Decoding Error: \(e.localizedDescription)"
        case .unknown(let e): return e.localizedDescription
        case .emptyResponse: return "Empty Response."
        }
    }

    static func from(afError: AFError) -> APIError {
        if case .responseSerializationFailed(let reason) = afError {
            if case .decodingFailed(let underlyingError) = reason {
                return .decoding(underlyingError as! DecodingError)
            }
        }

        return .alamofire(afError)
    }
}

struct APIConfig {
    static let baseURL = URL(string: "https://api.cryptohighway.app")!
    static let timeout: TimeInterval = 15
}

enum HTTPMethod: String { case GET, POST, PUT, PATCH, DELETE }

struct Endpoint {
    let path: String
    let method: HTTPMethod
    var queryItems: [URLQueryItem] = []

    var url: URL {
        var comps = URLComponents(
            url: APIConfig.baseURL.appendingPathComponent(path),
            resolvingAgainstBaseURL: false
        )!
        if !queryItems.isEmpty { comps.queryItems = queryItems }
        return comps.url!
    }
}

final class APIClient {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    private static let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .custom { decoder -> Date in
            let container = try decoder.singleValueContainer()
            let str = try container.decode(String.self)

            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [
                .withInternetDateTime, .withFractionalSeconds,
            ]

            if let date = formatter.date(from: str) {
                return date
            }
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Invalid date: \(str)"
            )
        }
        return d
    }()

    private static let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .custom { date, encoder in
            var container = encoder.singleValueContainer()
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [
                .withInternetDateTime, .withFractionalSeconds,
            ]
            let str = formatter.string(from: date)
            try container.encode(str)
        }
        return e
    }()

    func send<RequestBody: Encodable, ResponseBody: Decodable>(
        _ endpoint: Endpoint,
        body: RequestBody? = nil,
        additionalHeaders: [String: String] = [:]
    ) -> AnyPublisher<ResponseBody, APIError> {
        var req = URLRequest(
            url: endpoint.url,
            timeoutInterval: APIConfig.timeout
        )
        req.httpMethod = endpoint.method.rawValue
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        additionalHeaders.forEach { req.setValue($1, forHTTPHeaderField: $0) }

        if let body = body {
            do { req.httpBody = try APIClient.encoder.encode(body) } catch {
                return Fail(error: APIError.unknown(error))
                    .eraseToAnyPublisher()
            }
        }

        return session.dataTaskPublisher(for: req)
            .mapError { APIError.network($0) }
            .tryMap { output -> Data in
                guard let http = output.response as? HTTPURLResponse else {
                    throw APIError.emptyResponse
                }
                guard (200..<300).contains(http.statusCode) else {
                    let msg = String(data: output.data, encoding: .utf8)
                    throw APIError.server(status: http.statusCode, message: msg)
                }
                if http.statusCode == 204 || output.data.isEmpty {
                    if ResponseBody.self == EmptyResponseBody.self {
                        return Data("{}".utf8)
                    }
                }
                return output.data
            }
            .mapError { $0 as? APIError ?? APIError.unknown($0) }
            .decode(type: ResponseBody.self, decoder: APIClient.decoder)
            .mapError { error in
                if let api = error as? APIError { return api }
                if let dec = error as? DecodingError {
                    print("🚨 Decoding Error: \(dec)")
                    return .decoding(dec)
                }
                return .unknown(error)
            }
            .eraseToAnyPublisher()
    }
}
