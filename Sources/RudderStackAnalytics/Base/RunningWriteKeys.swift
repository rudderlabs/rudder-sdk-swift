//
//  RunningWriteKeys.swift
//  RudderStackAnalytics
//

import Foundation

// MARK: - RunningWriteKeys
/**
 The write keys that a running instance in this process holds.

 Two instances for one write key share one store, and break each other's uploads.
 So one write key has at most one running instance.
 The map holds a weak reference, so it does not keep an instance in memory.
 */
@_spi(RudderStackWrapper)
public enum RunningWriteKeys {

    @Synchronized private static var instances: [String: WeakAnalytics] = [:]

    /**
     Returns the running instance for `writeKey` after its start completes, or `nil`. A wrapper SDK uses it to share a native instance.
     */
    public static func find(_ writeKey: String) -> Analytics? {
        guard let holder = instances[writeKey], holder.started, let analytics = holder.analytics, !analytics.isAnalyticsShutdown else { return nil }
        return analytics
    }

    /**
     Lets `find` return `analytics`. The instance calls it at the end of its start.
     */
    static func markStarted(_ analytics: Analytics) {
        let writeKey = analytics.configuration.writeKey
        $instances.modify { instances in
            if instances[writeKey]?.analytics === analytics {
                instances[writeKey]?.started = true
            }
        }
    }

    /**
     Records `analytics` for its write key. Returns a signal that completes when the store is free,
     or `nil` when another running instance holds the write key.
     */
    static func claim(_ analytics: Analytics) -> StoreSignal? {
        let writeKey = analytics.configuration.writeKey
        var storeFree: StoreSignal?
        $instances.modify { instances in
            let previous = instances[writeKey]?.analytics
            guard previous == nil || previous?.isAnalyticsShutdown == true else { return }
            instances[writeKey] = WeakAnalytics(analytics: analytics)
            storeFree = previous?.storeClosed ?? .completed
        }
        return storeFree
    }

    /**
     Runs `body` when `analytics` still holds its write key. No instance can claim the write key while `body` runs.
     */
    static func whileHeld(by analytics: Analytics, _ body: () -> Void) {
        let writeKey = analytics.configuration.writeKey
        $instances.modify { instances in
            guard instances[writeKey]?.analytics === analytics else { return }
            body()
        }
    }

    /**
     Frees the write key of `analytics`, when `analytics` holds it. The instance calls it after it closes its store.
     */
    static func release(_ analytics: Analytics) {
        let writeKey = analytics.configuration.writeKey
        $instances.modify { instances in
            if instances[writeKey]?.analytics === analytics {
                instances[writeKey] = nil
            }
        }
    }
}

private struct WeakAnalytics {
    weak var analytics: Analytics?
    var started = false
}
