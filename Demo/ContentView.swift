import SwiftUI
import StateLabUI

// The hosting app consumes the package's public SwiftUI entry point.
// All experiments and their state live inside the local package.
struct ContentView: View {
    var body: some View {
        StateLabView()
    }
}

#Preview {
    ContentView()
}
