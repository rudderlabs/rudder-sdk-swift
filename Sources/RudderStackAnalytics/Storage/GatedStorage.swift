//
//  GatedStorage.swift
//  RudderStackAnalytics
//

import Foundation

// MARK: - GatedStorage
/**
 A `Storage` whose event writes, removals, and rollovers wait until the store is free. Reads do not wait.
 */
final class GatedStorage: Storage {

    private let storage: Storage
    private let storeFree: StoreSignal

    init(storage: Storage, storeFree: StoreSignal) {
        self.storage = storage
        self.storeFree = storeFree
    }

    var eventStorageMode: StorageMode { self.storage.eventStorageMode }

    func write(event: String) async {
        await self.storeFree.wait()
        await self.storage.write(event: event)
    }

    func read() async -> EventDataResult {
        await self.storage.read()
    }

    func remove(batchReference: String) async -> Bool {
        await self.storeFree.wait()
        return await self.storage.remove(batchReference: batchReference)
    }

    func rollover() async {
        await self.storeFree.wait()
        await self.storage.rollover()
    }

    func resolveBatchId(batchReference: String) -> Int {
        self.storage.resolveBatchId(batchReference: batchReference)
    }

    func removeAllEvents() async {
        await self.storeFree.wait()
        await self.storage.removeAllEvents()
    }

    // Key-value calls do not wait: they are synchronous, and the new instance writes the event-store keys only after a gated call.
    func write<T: Codable>(value: T, key: String) {
        self.storage.write(value: value, key: key)
    }

    func read<T: Codable>(key: String) -> T? {
        self.storage.read(key: key)
    }

    func remove(key: String) {
        self.storage.remove(key: key)
    }

    func removeAllValues() {
        self.storage.removeAllValues()
    }
}

// MARK: - StoreSignal
/**
 A signal that completes one time. A wait that starts after the completion returns at once.
 */
final class StoreSignal {

    private let lock = NSLock()
    private var done = false
    private var waiters: [CheckedContinuation<Void, Never>] = []

    static var completed: StoreSignal {
        let signal = StoreSignal()
        signal.complete()
        return signal
    }

    var isComplete: Bool {
        lock.withLock { done }
    }

    func wait() async {
        guard !self.isComplete else { return }
        await withCheckedContinuation { continuation in
            let resumeNow = lock.withLock {
                if !done { waiters.append(continuation) }
                return done
            }
            if resumeNow { continuation.resume() }
        }
    }

    func complete() {
        let resumed: [CheckedContinuation<Void, Never>] = lock.withLock {
            guard !done else { return [] }
            done = true
            defer { waiters = [] }
            return waiters
        }
        resumed.forEach { $0.resume() }
    }
}
