extension Memory.Allocation.Count {
    public enum Error: Swift::Error, Sendable, Hashable {
        /// The platform cannot count allocation calls.
        case unavailable
    }
}
