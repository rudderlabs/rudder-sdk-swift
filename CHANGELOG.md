# Changelog

## [2.3.1](https://github.com/rudderlabs/rudder-monorepo-swift/compare/swift-sdk-2.3.0...swift-sdk-2.3.1) (2026-12-16)


### Bug Fixes

* **analytics:** free the write key only after shutdown closes the event store ([#105](https://github.com/rudderlabs/rudder-monorepo-swift/issues/105)) ([d6c6632](https://github.com/rudderlabs/rudder-monorepo-swift/commit/d6c6632f391d8d45f57959e4966f14523e0dfc16))

## [2.3.0](https://github.com/rudderlabs/rudder-monorepo-swift/compare/swift-sdk-2.2.0...swift-sdk-2.3.0) (2026-11-23)


### Features

* log integrations through the instance logger ([#74](https://github.com/rudderlabs/rudder-monorepo-swift/issues/74)) ([d00be0c](https://github.com/rudderlabs/rudder-monorepo-swift/commit/d00be0c2e42dcd4677a0f9285ac14e4e137ddef3))
* **swift-sdk:** mark source config refresh requests with a query parameter ([#77](https://github.com/rudderlabs/rudder-monorepo-swift/issues/77)) ([03990dc](https://github.com/rudderlabs/rudder-monorepo-swift/commit/03990dcd0f0231df6bea6834e50ace8e19f6148a))

## [2.2.0](https://github.com/rudderlabs/rudder-monorepo-swift/compare/swift-sdk-2.1.0...swift-sdk-2.2.0) (2026-11-19)


### Features

* **swift-sdk:** add context.wrapperLibrary for wrapper sdks ([#68](https://github.com/rudderlabs/rudder-monorepo-swift/issues/68)) ([a0a3df0](https://github.com/rudderlabs/rudder-monorepo-swift/commit/a0a3df0fff7b4ee55a67566d043a00ee7a498a34))
* **swift-sdk:** refuse a second instance for a running write key ([#72](https://github.com/rudderlabs/rudder-monorepo-swift/issues/72)) ([0ae70cc](https://github.com/rudderlabs/rudder-monorepo-swift/commit/0ae70cc2c77537dbd28b21e5f56c6942c667c4f9))


### Miscellaneous Chores

* use the MIT license in the integration onboarding skill ([#75](https://github.com/rudderlabs/rudder-monorepo-swift/issues/75)) ([3b2bd4b](https://github.com/rudderlabs/rudder-monorepo-swift/commit/3b2bd4b1d2a842448d1a28fc2b2d74eb1ba7a500))

## [2.1.0](https://github.com/rudderlabs/rudder-monorepo-swift/compare/swift-sdk-2.0.1...swift-sdk-2.1.0) (2026-11-12)


### Features

* **swift-sdk:** refresh the source config while the app is in the foreground ([#53](https://github.com/rudderlabs/rudder-monorepo-swift/issues/53)) ([38d21a7](https://github.com/rudderlabs/rudder-monorepo-swift/commit/38d21a7929e2a7ce32a4c98b274aaafc59afccd1))


### Bug Fixes

* **swift-sdk:** keep one event filter rule per destination ([#52](https://github.com/rudderlabs/rudder-monorepo-swift/issues/52)) ([27e8abf](https://github.com/rudderlabs/rudder-monorepo-swift/commit/27e8abf6157d937fa672eb1bc98fe628d468e190))
* **swift-sdk:** pause uploads on a 404 and flush on re-enable ([#54](https://github.com/rudderlabs/rudder-monorepo-swift/issues/54)) ([c8abe21](https://github.com/rudderlabs/rudder-monorepo-swift/commit/c8abe213cd5b39c3dab16f40f2f700bab4c44d75))

## [2.0.1](https://github.com/rudderlabs/rudder-monorepo-swift/compare/swift-sdk-2.0.0...swift-sdk-2.0.1) (2026-11-06)


### Code Refactoring

* **swift-sdk:** read RSVersion from Version.swift ([#46](https://github.com/rudderlabs/rudder-monorepo-swift/issues/46)) ([ac49b02](https://github.com/rudderlabs/rudder-monorepo-swift/commit/ac49b0214997c40eca839bb3d09c49112330bfc3))

## [2.0.0] - 2026-10-26

### ⚠ Breaking Changes

- start sessions and lifecycle events on the first foreground (#268)
- rename `updateSessionOnBackgroundEvents` to `includeBackgroundEventsInSession` (#268)

### Features

- add lite mode to device-mode integrations (#269)
- answer late ready callbacks with the last result after setup (#270)
- record whether the app was in the foreground when an event was created (#267)

### Bug Fixes

- only send gzip header for compressed event batches (#262)

# [1.4.0](https://github.com/rudderlabs/rudder-sdk-swift/compare/1.3.1...1.4.0) (2026-09-22)


### Bug Fixes

* address release-blocking CI failures ([#264](https://github.com/rudderlabs/rudder-sdk-swift/issues/264)) ([254be85](https://github.com/rudderlabs/rudder-sdk-swift/commit/254be85d93eedaeaa05d8c6c84efc1d52d4887d8))


### Chores

* **readme:** update branding logo with dark-mode support (#260) ([](https://github.com/rudderlabs/rudder-sdk-swift/commit/1ec884c7e80464badb0bb4fb7eed81eb0cb6a3f5)), closes [#260](https://github.com/rudderlabs/rudder-sdk-swift/issues/260)


### Features

* **consent:** add consent configuration and runtime setConsent API ([#254](https://github.com/rudderlabs/rudder-sdk-swift/issues/254)) ([52dcf81](https://github.com/rudderlabs/rudder-sdk-swift/commit/52dcf812d6fb371f14e52d2f39429e43d7c5ecb5))
* **consent:** guard sdk-managed context keys and restamp consent at delivery ([#258](https://github.com/rudderlabs/rudder-sdk-swift/issues/258)) ([6e3e66b](https://github.com/rudderlabs/rudder-sdk-swift/commit/6e3e66b025a7c7a021060316b13e162a0e854957))
* **device-mode:** gate device-mode destinations on user consent ([#257](https://github.com/rudderlabs/rudder-sdk-swift/issues/257)) ([fd06fcb](https://github.com/rudderlabs/rudder-sdk-swift/commit/fd06fcb3c19fc10e0b36acf415ea871b6ea9a107))
* **examples:** add sample consent plugins to swiftui and objc examples ([#261](https://github.com/rudderlabs/rudder-sdk-swift/issues/261)) ([e52649a](https://github.com/rudderlabs/rudder-sdk-swift/commit/e52649a972ef35060582c80f1bb4c3b8df27c19d))
* **plugins:** add consent management stamping plugin ([#255](https://github.com/rudderlabs/rudder-sdk-swift/issues/255)) ([11884d4](https://github.com/rudderlabs/rudder-sdk-swift/commit/11884d43cbdad26c808251b698537775facf3b3a))



## [1.3.1] - 2026-08-10

### Bug Fixes

- apply event filtering for late-subscribing plugins (#249)
- cancel NWPathMonitor in deinit to prevent resource leak (#244)
- make publish release tag creation idempotent (#251)

## [1.3.0] - 2026-06-02

### Features

- implement per-instance logging via `AnalyticsLogger` (#232)
- add option to skip session activity updates for background events (#234)

### Bug Fixes

- correct logLevel filtering and clean up PermissionManager corruption (#241)

## [1.2.1] - 2026-03-10

### Bug Fixes

- resolve data race crash in network monitor during network path changes (#217)

## [1.2.0] - 2026-03-03

### Features

- add dedicated timeout error handling and improve SSL error categorization (#205)
- add retry headers for event batch upload requests (#208)
- use system time in session management (#213)

### Bug Fixes

- ensure EventUploader stops processing when upload channel is closed (#212)
- resolve CI-specific test case failures (#211)
- ensure consistent session ID on foreground after timeout (#214)

## [1.1.0] - 2026-02-17

### Features

- add persistence migration utility for legacy V1 SDK compatibility (#194)
- add persistence migration utility for legacy V2 SDK compatibility (#198)
- update event filtering plugin (#201)

### Bug Fixes

- remove nil-coalescing fallback in ObjC integration plugins intercept method (#202)
- refactor test classes to use mock implementations (#203)
- add missing analytics propagation to ObjC integration plugins (#204)

## [1.0.1] - 2025-12-23

### Bug Fixes

- ensure lifecycle observer registration for existing automatic sessions (#193)

## [1.0.0] - 2025-12-16

### Features

- add iOS app extension example with Swift SDK integration (#160)
- add integration plugin protocol (#159)
- add IntegrationsController and update IntegrationsManagementPlugin implementation (#162)
- add IntegrationOptionsPlugin (#165)
- add event filtering plugin (#163)
- add E-commerce helpers and public StandardIntegration protocol (#176)
- add Objective-C compatibility layer for device mode integrations (#182)

### Bug Fixes

- handle Date, URL, and NSNull types in analytics events (#190)

## [1.0.0-beta.1] - 2025-09-30

### Features

- update visibility of Event subclasses to public
- implement retry logic with exponential backoff for batch API uploads
- add user agent plugin examples with dynamic and static implementations
- Implement SourceConfig logic for successful server responses
- implement overloaded reset method with selective data clearing options
- implement overloaded reset method with selective data clearing options (#143)
- implement event batching based on anonymousId with automatic rollover (#144)
- implement sourceconfig logic when response is unsuccessful (#147)
- update network header based on the updated anonymousId (#149)
- implement source configuration disabling for 404 error (#150)
- add build version query parameter for source config requests (#151)
- add writeKey query param for sourceConfig request

### Bug Fixes

- allow zero milliseconds for session timeout in Objective-C configuration (#113)
- resolve shutdown implementation issues
- enhanced MockHelper to search multiple bundles
- resolve failing test cases (#154)
- resolve the optional unwrapping value (#155)

## [1.0.0-alpha.1] - 2025-07-07

### Features

- add xcworkspace file
- add Analytics framework and AnalyticsApp iOS project
- add swift file for public functions
- add storage interface
- httpclient implementation
- rudderstackdataplane plugin implementation (#5)
- post events to dataplane implementation (#6)
- flush policy implementation (#7)
- events payload implementation (#8)
- flush event implementation (#12)
- device info plugin implementation
- add locale os screen timezone plugins implementation (#15)
- add app library plugin implementation
- add network info plugin and implementation (#17)
- update plugin and message protocols to public
- update SDK compatible with iOS 15.0 and above
- add state management base classes (#23)
- implement useridentity class
- implement business logic of state in user identity
- advertising id external plugin implementation
- identify event implementation
- alias event implementation
- reset api implementation
- integrate swiftlint and apply the rules
- allow all events to set external ids
- integrate event processing channel
- manual session implementation
- implement lifecycle tracking plugin with observable session tracking events
- shut down api implementation
- rudder option plugin implementation
- add uikit swift sample app
- implement automatic screen tracking plugin
- add objective c based sample app
- add deep link tracking implementation
- add Objective-C compatibility
- add macOS compatibility
- add watchOS compatibility
- add tvOS compatibility
- remove clearAnonymousId flag from the reset api (#71)
- add remove api
- remove setAnonymousId functionality (#75)
- implement direct update mechanism for event payload
- add setpushtokenplugin external plugin
- add remove api in ObjCAnalytics
- call the reset api when userId changes in the identify event (#77)
- add URL support to AnyCodable
- move all logger-related components to LoggerAnalytics
- expose deep-link tracking api to Objective-C
- reorganize project structure
- add Swift Package Manager support
- add Apple Privacy Manifest file to comply with App Store requirements

### Bug Fixes

- update bluetooth classes initialization logic to avoid crash
- issue with automatic session reset
- prevent triggering duplicate Application Opened events (#69)
- ensure thread safety in SwiftUI app discovery
- duplicate tracking of Application Opened event
- update temporary file storage location for test cases
- replace AsyncChannel with DispatchQueue to resolve event ordering issue
- resolve broken test cases in CountFlushPolicy test cases
- optimize zombie memory consumption
- improve integration override behavior and flush policy validation
