public import Kernel

extension Memory.Map {

    /// When `sync(completion:)` returns: once the pages are written, or once their write is scheduled.
    public enum Completion: Sendable, Equatable, Hashable {
        case awaited
        case scheduled
    }
}
