public import Cardinal

#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
    internal import Apple_Darwin_Memory
#elseif os(Linux)
    internal import Linux_Kernel_Memory_Standard
#endif

extension Memory.Allocation {

    /// A running count of the allocation calls the calling thread made, on the platforms that can count them
    /// (Darwin and Linux): every allocation call, a block that is freed again included. Work on other threads is
    /// not in it.
    public struct Count: Sendable, Hashable {

        /// The number of allocation calls.
        public let calls: Cardinal

        public init(calls: Cardinal = .zero) {
            self.calls = calls
        }
    }
}

extension Memory.Allocation.Count {

    /// The calling thread's count, or `.unavailable` on a platform that cannot count allocation calls.
    public static func capture() throws(Error) -> Self {
        #if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
            Self(calls: Darwin.Memory.Allocation.Count.capture().calls)
        #elseif os(Linux)
            Self(calls: Linux.Memory.Allocation.Count.capture().calls)
        #else
            throw .unavailable
        #endif
    }

    /// The count from `earlier` to `self`.
    public func since(_ earlier: Self) -> Self {
        Self(calls: Cardinal(calls.rawValue - earlier.calls.rawValue))
    }
}
