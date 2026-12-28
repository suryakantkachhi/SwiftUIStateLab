import SwiftUI

struct ContentView: View {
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

#Preview {
    ContentView()
}
