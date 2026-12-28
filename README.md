# SwiftUI @State: ownership and identity

Daily learning lab — 2026-12-28 (Dubai). Original educational example.

## Run the hosting iOS app

1. Clone this repository on a Mac with Xcode 15 or newer.
2. Open `Demo/StateLab.xcodeproj`.
3. Select the **StateLab** scheme and an iOS 17+ simulator; press Run (⌘R).
4. Switch between the **SwiftUI State** and **Teaching Model** tabs.

The Xcode project references the package root via the local relative path `..` and links its `StateLabUI` library product. Nothing needs to be added manually in Package Dependencies. No remote packages or backend are required. A physical device may require selecting your development team.

```text
Package.swift                 StateIdentityLab package
Sources/StateModel/           Pure Swift teaching model
Sources/StateLabUI/           Public StateLabView and interactive labs
Tests/StateModelTests/        Four model tests
Demo/StateLab.xcodeproj        Hosting iOS app, local package dependency
Demo/StateLabApp.swift         App entry point
Demo/ContentView.swift        Imports StateLabUI and presents StateLabView
```

Dependency flow: StateLab app → StateLabUI → StateModel. The genuine SwiftUI experiment and illustrative model remain distinct; the host only consumes the exported UI.

On macOS:

```sh
swift test
xcodebuild -project Demo/StateLab.xcodeproj -scheme StateLab -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

The Xcode scheme builds/runs the hosting app; model tests run via SwiftPM from the repository root.

## Three experiments

| Action | Expected result | Why |
| --- | --- | --- |
| Increment a counter, then change parent input | Counter remains; its seed label changes | Same child identity retains its owned state |
| Tap Reset identity | Counter initializes from current seed | .id changes explicit identity |
| Hide then show the child | Counter initializes from current seed | Conditional removal ends that child's lifetime |

The app uses @State for parent controls and separate @State for the child counter. Two buttons deliberately distinguish changing an input from changing identity.

## Publicly documented semantics

State is a property wrapper for a value owned by a view hierarchy. SwiftUI manages its storage so that a transient View value can be recreated without necessarily losing the state associated with its identity. An update to state can invalidate dependent views; body can be evaluated again, but that is not equivalent to a full screen redraw or to the creation of every view's backing platform object. SwiftUI determines subsequent work.

A conceptual flow: event → wrapped value write → dependency invalidation → body evaluation where needed → reconciliation/layout/rendering as needed. This is an explanatory model, not a contract about private algorithms, exact scheduling, memory layout, or render counts.

State initialized using State(initialValue:) takes an initial value; changing the parent's seed later does not automatically overwrite retained state. Use explicit synchronization only if that matches the product's ownership rules. Prefer a binding when the parent is the source of truth; pass immutable values for read-only input. For shared observable reference data, choose the appropriate Observation or ObservableObject ownership pattern for the deployment target.

$state is the projected binding: it permits a control to read and write the same source of truth. It does not create a second independent state.

## Lifecycle pitfalls

- Do not assume each body call creates fresh persistent state.
- Avoid deriving owned state from changing input unless it is intentionally a draft initialized once.
- Avoid unstable identifiers, e.g. a newly generated UUID on each body pass.
- Do not reset identity merely to force UI refresh: identity changes can reset focus, state, and other lifetime-associated work.
- Keep transient UI state private and keep durable data in an appropriate model/persistence layer.
- Keep side effects away from body; prefer event handlers or lifecycle/task modifiers with cancellation in mind.

## Illustrative model and tests

The local Swift package contains an **illustrative** state store keyed by identity. It shows retention, explicit removal and independent keys. It is not an implementation, reverse engineering, or simulation of SwiftUI storage internals; no private API is used. SwiftUI itself does not expose this dictionary or these methods.

Run `swift test` from the repository root with Swift 5.9+ to exercise the model. Tests validate the model only, not SwiftUI rendering. To verify the real framework behavior, run the demo and perform the three experiments above.

## Further reading

- Apple Developer Documentation: [State](https://developer.apple.com/documentation/swiftui/state)
- Apple Developer Documentation: [Binding](https://developer.apple.com/documentation/swiftui/binding)
- WWDC21: [Demystify SwiftUI](https://developer.apple.com/videos/play/wwdc2021/10022/)

Validation status for the hosting-app update: source and tests provided; Xcode/iOS simulator and Swift toolchain were not available in the execution environment, so compilation and runtime testing have not been performed.
