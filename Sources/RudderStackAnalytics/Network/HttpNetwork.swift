//
//  HttpNetwork.swift
//  Analytics
//
//  Created by Satheesh Kannan on 24/09/24.
//

import Foundation

// MARK: - HttpNetworkError
/**
 Enum for basic network error states.
 */
enum HttpNetworkError: Error, Equatable {
    case requestFailed(Int)
    case invalidResponse
    case networkUnavailable
    case timeout
    case unknown
}

// MARK: - HttpNetwork
/**
 This class handles all network calls, returning either response data or an error.
 */
final class HttpNetwork: TypeIdentifiable {
    
    private init() {
        /* Prevent instantiation (no-op) */
    }
    
    static var session: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        return URLSession(configuration: configuration)
    }()
    
    static func perform(request: URLRequest, logger: Logger, session: URLSession = HttpNetwork.session) async -> Result<Data, Error> {
        logger.debug(log: "\(HttpNetwork.className): Request URL: \(request.url?.absoluteString ?? "No URL")")

        let responseRecorder = ResponseRecorder()
        do {
            let (data, response) = try await session.data(for: request, delegate: responseRecorder)

            guard let httpResponse = response as? HTTPURLResponse else {
                return .failure(HttpNetworkError.invalidResponse)
            }

            let statusCode = httpResponse.statusCode

            logger.debug(log: "\(HttpNetwork.className): Response Status Code: \(statusCode)")
            logger.debug(log: "\(HttpNetwork.className): Response Data: \(data.jsonString ?? "No Data")")

            guard (HttpStateCode.success200...HttpStateCode.success299).contains(statusCode) else {
                return .failure(HttpNetworkError.requestFailed(statusCode))
            }

            return .success(data)
        } catch {
            // A task cancel can cut the body short after the status arrived. The server's answer then stands.
            if Task.isCancelled, let statusCode = responseRecorder.statusCode {
                return (HttpStateCode.success200...HttpStateCode.success299).contains(statusCode) ? .success(Data()) : .failure(HttpNetworkError.requestFailed(statusCode))
            }
            logger.error(log: "\(HttpNetwork.className): Network error for \(request.url?.absoluteString ?? "unknown URL"): \(error.localizedDescription)", error: error)

            // Check if the error is network-related
            if let urlError = error as? URLError {
                switch urlError.code {
                case .timedOut:
                    return .failure(HttpNetworkError.timeout)
                case .notConnectedToInternet, .networkConnectionLost, .cannotConnectToHost,
                        .dnsLookupFailed, .cannotFindHost, .dataNotAllowed,
                        .serverCertificateUntrusted, .serverCertificateHasBadDate,
                        .serverCertificateNotYetValid, .serverCertificateHasUnknownRoot,
                        .clientCertificateRejected, .clientCertificateRequired,
                        .secureConnectionFailed:
                    return .failure(HttpNetworkError.networkUnavailable)
                default:
                    break
                }
            }
            
            // Return the original error if it's already an HttpNetworkError
            if let httpNetworkError = error as? HttpNetworkError {
                return .failure(httpNetworkError)
            }
            
            // For any other errors, return unknownError
            return .failure(HttpNetworkError.unknown)
        }
    }
}

// MARK: - ResponseRecorder
/**
 Records the status of the response that a task received. URLSession reports the metrics before the task fails, also when a cancel ends it.
 */
private final class ResponseRecorder: NSObject, URLSessionTaskDelegate {
    private let lock = NSLock()
    private var receivedStatusCode: Int?

    var statusCode: Int? {
        lock.withLock { receivedStatusCode }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didFinishCollecting metrics: URLSessionTaskMetrics) {
        let statusCode = (metrics.transactionMetrics.last?.response as? HTTPURLResponse)?.statusCode
        lock.withLock { receivedStatusCode = statusCode }
    }
}

// MARK: - HttpStateCode
/**
 Struct representing common HTTP status codes.
 */
struct HttpStateCode {
    
    private init() {
        /* Prevent instantiation (no-op) */
    }
    
    static let success200 = 200
    static let success299 = 299
}
