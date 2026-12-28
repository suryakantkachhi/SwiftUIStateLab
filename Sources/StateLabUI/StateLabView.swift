#if canImport(SwiftUI)
import SwiftUI
import StateModel

/// Public entry point for an app that links the StateLabUI library.
public struct StateLabView: View {
    public init() {}

    public var body: some View {
        TabView {
            StateExperimentView()
                .tabItem { Label("SwiftUI State", systemImage: "arrow.triangle.2.circlepath") }
            ModelExperimentView()
                .tabItem { Label("Teaching Model", systemImage: "square.stack.3d.up") }
        }
    }
}

private struct StateExperimentView: View {
    @State private var seed = 0
    @State private var identity = 0
    @State private var showCounter = true

    var body: some View {
        NavigationStack {
            Form {
                Section("Parent controls") {
                    Stepper("Initial seed: \(seed)", value: $seed, in: 0...10)
                    Button("Reset identity") { identity += 1 }
                    Toggle("Show counter", isOn: $showCounter)
                }
                Section("Child state") {
                    if showCounter {
                        // Stable identity preserves state; change identity to reset.
                        CounterCard(seed: seed)
                            .id(identity)
                    } else {
                        Text("Child removed from hierarchy")
                    }
                }
                Section("Try it") {
                    Text("Increment the child, change the seed, then reset identity. Compare the counter before and after each action.")
                }
            }
            .navigationTitle("State Lab")
        }
    }
}

private struct CounterCard: View {
    let seed: Int
    @State private var count: Int

    init(seed: Int) {
        self.seed = seed
        // An initial value, not a synchronization mechanism.
        _count = State(initialValue: seed)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Parent seed: \(seed)")
                .foregroundStyle(.secondary)
            Text("Child count: \(count)")
                .font(.title2.monospacedDigit())
                .accessibilityIdentifier("childCount")
            Button("Increment child") { count += 1 }
            Button("Set count to current seed") { count = seed }
        }
        .buttonStyle(.borderless)
    }
}


/// An independent teaching model; its storage is not SwiftUI's storage.
private struct ModelExperimentView: View {
    @State private var store = IllustrativeStateStore<Int, Int>()
    @State private var identity = 0
    @State private var seed = 0
    @State private var count = 0

    var body: some View {
        NavigationStack {
            Form {
                Section("Explicit store") {
                    Text("Identity: \(identity)")
                    Stepper("Seed: \(seed)", value: $seed, in: 0...10)
                    Text("Stored value: \(count)")
                    Button("Read current identity") {
                        count = store.value(for: identity, initial: seed)
                    }
                    Button("Increment stored value") {
                        let value = store.value(for: identity, initial: seed) + 1
                        store.set(value, for: identity)
                        count = value
                    }
                    Button("Use next identity") {
                        identity += 1
                        count = store.value(for: identity, initial: seed)
                    }
                    Button("Remove current identity") {
                        store.remove(identity)
                        count = store.value(for: identity, initial: seed)
                    }
                }
                Section("Interpretation") {
                    Text("The dictionary is an illustrative identity model, not an implementation of SwiftUI internals. Compare its explicit storage operations with the real State experiment.")
                }
            }
            .navigationTitle("Teaching Model")
        }
    }
}

#Preview {
    StateLabView()
}
#endif
