# SwiftUI @State: ownership and identity

Daily learning lab — 2026-12-28 (Dubai). Original educational example.

## Run the iOS demo

1. Clone this repository on a Mac with Xcode 15 or newer.
2. In Xcode, create an iOS App project named StateLab, with SwiftUI and Swift, minimum deployment iOS 17.
3. Replace the generated app entry point and ContentView with the two files in Demo/ (remove the generated files to avoid duplicate @main declarations).
4. Choose an iOS 17+ simulator and run. No credentials, dependencies or backend are needed.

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

The separate Swift package contains an **illustrative** state store keyed by identity. It shows retention, explicit removal and independent keys. It is not an implementation, reverse engineering, or simulation of SwiftUI storage internals; no private API is used. SwiftUI itself does not expose this dictionary or these methods.

Run `swift test` from the repository root with Swift 5.9+ to exercise the model. Tests validate the model only, not SwiftUI rendering. To verify the real framework behavior, run the demo and perform the three experiments above.

## Further reading

- Apple Developer Documentation: [State](https://developer.apple.com/documentation/swiftui/state)
- Apple Developer Documentation: [Binding](https://developer.apple.com/documentation/swiftui/binding)
- WWDC21: [Demystify SwiftUI](https://developer.apple.com/videos/play/wwdc2021/10022/)

Validation status at publication: source and tests provided; Xcode/iOS simulator and Swift toolchain were not available in the execution environment, so compilation and runtime testing have not been performed.
