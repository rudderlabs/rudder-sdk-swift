//
//  EventQueue.swift
//  RudderStackAnalytics
//
//  Created by Satheesh Kannan on 19/08/25.
//

import Foundation
import Combine

// MARK: - EventQueue
/**
 EventQueue manages the analytics event pipeline.
*/
final class EventQueue {
    private let analytics: Analytics
    private var eventWriter: EventWriter?
    private var eventUploader: EventUploader?
    
    /** Centralized channel management */
    private let writeChannel: AsyncChannel<ProcessingEvent>
    private let uploadChannel: AsyncChannel<String>
    
    /** To hold Combine subscriptions */
    private var cancellables = Set<AnyCancellable>()

    @Synchronized private var isStopped = false
    
    init(analytics: Analytics) {
        self.analytics = analytics
        
        // Create channels centrally for coordinated communication
        self.writeChannel = AsyncChannel()
        self.uploadChannel = AsyncChannel()
        
        // Pass channels to respective classes for decoupled communication
        self.eventWriter = EventWriter(analytics: analytics, writeChannel: self.writeChannel, uploadChannel: self.uploadChannel)
        self.eventUploader = EventUploader(analytics: analytics, uploadChannel: self.uploadChannel)
        
        self.start()
    }
    
    deinit {
        self.stop()
    }
}

// MARK: - Operations
extension EventQueue {
    
    func start() {
        self.eventUploader?.start()
        
        self.observeConfigAndUpdateSchedule()
        self.eventWriter?.start()
    }
    
    func put(_ event: Event) {
        self.eventWriter?.put(event)
    }
    
    func flush() {
        self.eventWriter?.flush()
    }
    
    /**
     Stops the event management system by canceling flush policies and closing channels.
     */
    func stop() {
        // Runs once: a later call, such as the one in deinit, would cancel the timer of a newer instance that shares the flush policies.
        var wasStopped = false
        self.$isStopped.modify { isStopped in
            wasStopped = isStopped
            isStopped = true
        }
        guard !wasStopped else { return }

        // Cancel flush policy first to prevent new uploads from being triggered
        self.eventWriter?.cancelSchedule()
        
        // Close upload channel first to signal uploader to stop receiving
        self.eventUploader?.stop()
        
        // Close write channel to signal processor to stop receiving
        self.eventWriter?.stop()
        
        // Clear any Combine subscriptions
        self.cancellables.removeAll()
    }

    /**
     Stops the queue, and returns after the writer stores the events that it holds and the cancelled uploader ends.
     */
    func stopAndWait() async {
        self.stop()
        await self.eventWriter?.waitUntilStopped()
        await self.eventUploader?.waitUntilStopped()
    }
    
    func observeConfigAndUpdateSchedule() {
        // Observes the raw publisher (initial value included) so that the flush schedule starts
        // from the default enabled state before any source config has been dispatched.
        self.analytics.sourceConfigState.publisher
            .map { (config: SourceConfig) -> Bool in
                config.source.isSourceEnabled
            }
            .removeDuplicates()
            // The seed counts as enabled, so the first value never flushes.
            .scan((wasDisabled: false, isEnabled: true)) { last, isEnabled in
                (wasDisabled: !last.isEnabled, isEnabled: isEnabled)
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                
                guard let self else { return }
                
                if state.isEnabled {
                    // Under the stop flag, so a stop() on another thread cannot cancel the timer before it starts.
                    self.$isStopped.modify { isStopped in
                        guard !isStopped else { return }
                        self.eventWriter?.startSchedule()
                    }
                    if state.wasDisabled { self.flush() }
                } else {
                    self.eventWriter?.cancelSchedule()
                }
            }
            .store(in: &cancellables)
    }
}
