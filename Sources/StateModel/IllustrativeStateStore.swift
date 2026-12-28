/// A tiny teaching model for identity-associated state.
/// This is NOT SwiftUI's internal storage implementation.
public struct IllustrativeStateStore<Key: Hashable, Value> {
    private var values: [Key: Value] = [:]

    public init() {}

    /// Supply an initial value only when the key is absent.
    public mutating func value(for key: Key, initial: @autoclosure () -> Value) -> Value {
        if let existing = values[key] {
            return existing
        }
        let newValue = initial()
        values.updateValue(newValue, forKey: key)
        return newValue
    }

    public mutating func set(_ value: Value, for key: Key) {
        values.updateValue(value, forKey: key)
    }

    public mutating func remove(_ key: Key) {
        values.removeValue(forKey: key)
    }
}
