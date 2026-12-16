//
//  EventUploader.swift
//  RudderStackAnalytics
//
//  Created by Satheesh Kannan on 19/08/25.
//

import Foundation

// MARK: - EventUploader
/**
 EventUploader is responsible for uploading analytics events to the RudderStack data plane.
 */
final class EventUploader {
    private let analytics: Analytics
    private let httpClient: HttpClient
    private let uploadChannel: AsyncChannel<String>
    private let backoff: BackoffPolicyHandler
    private let retryHeadersProvider: RetryHeadersProvider
    private var lastBatchAnonymousId: String = ""
    @Synchronized private var uploadTask: Task<Void, Never>?
    
    private var storage: Storage {
        return self.analytics.storage
    }
    
    init(analytics: Analytics, uploadChannel: AsyncChannel<String>, retryHeadersProvider: RetryHeadersProvider? = nil) {
        self.analytics = analytics
        self.httpClient = HttpClient(analytics: analytics)
        self.uploadChannel = uploadChannel
        self.backoff = BackoffPolicyHandler(logger: analytics.logger)
        self.retryHeadersProvider = retryHeadersProvider ?? PrimaryRetryHeadersProvider(storage: analytics.storage, logger: analytics.logger)
    }
    
    func start() {
        self.uploadTask = Task { [weak self] in
            guard let self else { return }
            
            for await _ in self.uploadChannel.receive() {
                
                // Read all available batched events from storage
                let dataItems = await self.storage.read().dataItems
                for item in dataItems {
                    // Check shutdown conditions before processing each item
                    if self.analytics.isAnalyticsShutdown || self.uploadChannel.isClosed { break }
                    guard self.isSourceEnabled else {
                        analytics.logger.debug(log: "\(className): Source is disabled. Keeping the remaining batches for later")
                        break
                    }
                    
                    // Read the event batch from storage
                    let batch = self.analytics.storage.eventStorageMode == .memory ? item.batch : (FileManager.contentsOf(file: item.reference) ?? .empty)
                    guard !batch.isEmpty else {
                        analytics.logger.debug(log: "\(className): No batch found for reference: \(item.reference)")
                        
                        // Remove empty batch from storage
                        await self.deleteBatchFile(item.reference)
                        continue
                    }
                    
                    // Update anonymousId header if needed
                    self.updateAnonymousIdHeaderIfNeeded(batch)
                    
                    // A later batch must not upload first: its success would clear the paused batch's retry headers.
                    guard await self.uploadBatch(batch, reference: item.reference) == .done else {
                        analytics.logger.debug(log: "\(className): Upload paused. Keeping the remaining batches for later")
                        break
                    }
                }
            }
        }
    }
    
    /**
     Stops the uploader at once. The cancel ends an upload or a backoff wait in flight, and the batch stays in storage for the next instance.
     */
    func stop() {
        self.uploadChannel.close()
        self.uploadTask?.cancel()
    }

    /**
     Returns after the upload task ends. `stop()` cancels the task, so this returns soon after `stop()`.
     */
    func waitUntilStopped() async {
        await self.uploadTask?.value
    }
}

// MARK: - Batch Upload
extension EventUploader {
    /// The result of one batch upload. A paused batch stays in storage with its retry headers.
    enum BatchOutcome {
        case done
        case paused
    }

    @discardableResult
    func uploadBatch(_ batch: String, reference: String) async -> BatchOutcome {
        var shouldRetry = false
        var isSourceNotFound = false
        let batchId = self.storage.resolveBatchId(batchReference: reference)
        
        repeat {
            analytics.logger.debug(log: "\(className): Upload started: \(reference)")
            // Process the batch by replacing timestamp placeholder with current time
            let processed = batch.replacingOccurrences(of: Constants.payload.sentAtPlaceholder, with: Date().iso8601TimeStamp)
            analytics.logger.debug(log: "Uploading (processed): \(processed)")
            
            // Prepare retry headers
            let currentTimestampInMillis = self.currentTimeInMillis
            let retryHeaders = self.retryHeadersProvider.prepareHeaders(batchId: batchId, currentTimestampInMillis: currentTimestampInMillis)
            
            // Send the batch to the data plane
            let responseResult = await self.httpClient.postBatchEvents(processed, additionalHeaders: retryHeaders)
            
            // Handle the response and determine if retry is needed
            switch responseResult {
            case .success(let data):
                analytics.logger.debug(log: "\(className): Upload response: \(data.jsonString ?? "No response")")
                await self.handleBatchUploadResponse(data, reference: reference)
                shouldRetry = false
                
            case .failure(let error):
                // A request that stop() cancelled is no failed attempt. A server answer that arrives with the cancel is still handled.
                if Task.isCancelled, error is RetryableEventUploadError { return .paused }
                await self.handleBatchUploadFailure(error, reference: reference, batchId: batchId, timestampInMillis: currentTimestampInMillis)
                shouldRetry = error is RetryableEventUploadError
                isSourceNotFound = (error as? NonRetryableEventUploadError) == .error404
            }
        } while shouldRetry && self.isSourceEnabled && !self.analytics.isAnalyticsShutdown && !Task.isCancelled

        // The source became disabled, the instance shut down, or the uploader stopped during the retries; the retry headers stay for the next attempt.
        if shouldRetry {
            await self.backoff.reset()
            return .paused
        }
        return isSourceNotFound ? .paused : .done
    }
    
    private func handleBatchUploadResponse(_ data: Data, reference: String) async {
        // Remove successfully uploaded batch from storage
        await self.resetRetryState()
        await self.deleteBatchFile(reference)
        analytics.logger.debug(log: "\(className): Upload completed: \(reference)")
    }
    
    private func handleBatchUploadFailure(_ error: EventUploadError, reference: String, batchId: Int, timestampInMillis: UInt64) async {
        analytics.logger.error(log: "\(className): Upload failed: \(reference)", error: error)
        
        // Handle non-retryable errors
        if let nonRetryableError = error as? NonRetryableEventUploadError {
            await self.resetRetryState()
            await self.handleNonRetryableError(nonRetryableError, reference: reference)
        }
        
        // Record failure and Apply backoff for retryable errors
        if let retryableError = error as? RetryableEventUploadError {
            self.retryHeadersProvider.recordFailure(batchId: batchId, timestampInMillis: timestampInMillis, error: retryableError)
            await self.backoff.waitWithBackoff()
        }
    }
    
    private func resetRetryState() async {
        self.retryHeadersProvider.clear()
        await backoff.reset()
    }
}

// MARK: - Error Handlers
extension EventUploader: TypeIdentifiable {
    private func handleNonRetryableError(_ error: NonRetryableEventUploadError, reference: String) async {
        switch error {
        case .error400:
            analytics.logger.error(log: "\(className): \(error.formatStatusCodeMessage). Invalid request: Missing or malformed body. " + "Ensure the payload is a valid JSON and includes either 'anonymousId' or 'userId' properties.", error: nil)
            await self.deleteBatchFile(reference)
            
        case .error401:
            analytics.logger.error(log: "\(className): \(error.formatStatusCodeMessage). " + "Invalid write key. Ensure the write key is valid.", error: nil)
            self.stop()
            self.analytics.handleInvalidWriteKey()
            
        case .error404:
            analytics.logger.error(log: "\(className): \(error.formatStatusCodeMessage). " + "Source is disabled. Keeping the stored events until the source is enabled again.", error: nil)
            self.analytics.sourceConfigState.dispatch(action: DisableSourceConfigAction())
            
        case .error413:
            analytics.logger.error(log: "\(className): \(error.formatStatusCodeMessage). " + "Request failed: Payload size exceeds the maximum allowed limit.", error: nil)
            await self.deleteBatchFile(reference)
        }
    }
}

// MARK: - Helpers
extension EventUploader {
    private func deleteBatchFile(_ reference: String) async {
        await self.storage.remove(batchReference: reference)
    }
    
    private func updateAnonymousIdHeaderIfNeeded(_ batch: String) {
        guard let anonymousId = self.extractAnonymousIdFromBatch(batch) else {
            return // No anonymousId found, don't update header
        }
        
        if anonymousId != lastBatchAnonymousId {
            self.httpClient.updateAnonymousIdHeader(anonymousId)
            self.lastBatchAnonymousId = anonymousId
        }
    }
    
    func extractAnonymousIdFromBatch(_ batch: String) -> String? {
        do {
            let anonymousIdRegex = try NSRegularExpression(pattern: "\"anonymousId\"\\s*:\\s*\"([^\"]+)\"")
            let range = NSRange(location: 0, length: batch.utf16.count)
            
            guard let match = anonymousIdRegex.firstMatch(in: batch, options: [], range: range),
                  let anonymousIdRange = Range(match.range(at: 1), in: batch) else {
                return nil
            }
            
            return String(batch[anonymousIdRange])
        } catch {
            analytics.logger.error(log: "Failed to create regex for anonymousId extraction: \(error)", error: error)
            return nil
        }
    }
    
    private var isSourceEnabled: Bool {
        return self.analytics.sourceConfigState.value.source.isSourceEnabled
    }

    private var currentTimeInMillis: UInt64 {
        let millisecondsPerSecond: Double = 1_000
        return UInt64(Date().timeIntervalSince1970 * millisecondsPerSecond)
    }
}
