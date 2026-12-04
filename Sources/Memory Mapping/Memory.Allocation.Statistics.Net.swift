#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
    internal import Darwin_Memory_Standard
#elseif os(Linux)
    internal import Cardinal
    internal import Linux_Kernel_Memory_Standard
#endif

extension Memory.Allocation.Statistics {

    public struct Net: Sendable {
        private let stats: Memory.Allocation.Statistics
        init(_ stats: Memory.Allocation.Statistics) { self.stats = stats }
    }
}

extension Memory.Allocation.Statistics.Net {
    public var allocations: Int { stats.allocations - stats.deallocations }
}
