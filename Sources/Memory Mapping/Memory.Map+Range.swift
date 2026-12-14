public import Kernel

extension Memory.Map {

    public enum Range: Sendable, Equatable {

        case bytes(offset: POSIX.Kernel.File.Offset, length: POSIX.Kernel.File.Size)

        case whole
    }
}

extension Memory.Map.Range {

    public var offset: POSIX.Kernel.File.Offset {
        switch self {
        case .bytes(let offset, _): return offset
        case .whole: return .zero
        }
    }

    public var length: POSIX.Kernel.File.Size? {
        switch self {
        case .bytes(_, let length): return length
        case .whole: return nil
        }
    }
}
