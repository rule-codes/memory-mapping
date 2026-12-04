#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
    internal import Darwin_Memory_Standard
#elseif os(Linux)
    internal import Cardinal
    internal import Linux_Kernel_Memory_Standard
#endif

extension Memory.Allocation {

    public struct Statistics: Sendable, Equatable {
        public let allocations: Int
        public let deallocations: Int
        @usableFromInline
        internal let allocatedBytes: Int
        public let availability: Availability
        public let scope: Scope
        public let instrumentation: Instrumentation

        public init(
            allocations: Int = 0,
            deallocations: Int = 0,
            bytesAllocated: Int = 0,
            availability: Availability = .unavailable,
            scope: Scope = .none,
            instrumentation: Instrumentation = .none
        ) {
            self.allocations = allocations
            self.deallocations = deallocations
            self.allocatedBytes = bytesAllocated
            self.availability = availability
            self.scope = scope
            self.instrumentation = instrumentation
        }
    }
}

extension Memory.Allocation.Statistics {
    @available(*, deprecated, renamed: "bytes.allocated")
    public var bytesAllocated: Int { allocatedBytes }
}

extension Memory.Allocation.Statistics {
    public var bytes: Bytes { Bytes(self) }
    public var net: Net { Net(self) }
}

extension Memory.Allocation.Statistics {

    public static func capture() -> Self {
        #if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
            let statistics = Darwin.Memory.Allocation.Statistics.capture()
            return Self(
                allocations: statistics.blocksInUse,
                deallocations: 0,
                bytesAllocated: statistics.bytesInUse,
                availability: .available,
                scope: .process,
                instrumentation: .snapshot
            )
        #elseif os(Linux)
            let statistics = Linux.Memory.Allocation.Statistics.capture()
            return Self(
                allocations: Int(bitPattern: statistics.allocations),
                deallocations: Int(bitPattern: statistics.deallocations),
                bytesAllocated: Int(bitPattern: statistics.bytesAllocated),
                availability: .available,
                scope: .thread,
                instrumentation: .interposed
            )
        #else
            return Self()
        #endif
    }

    public static func delta(from baseline: Self, to current: Self) -> Self {
        Self(
            allocations: current.allocations - baseline.allocations,
            deallocations: current.deallocations - baseline.deallocations,
            bytesAllocated: current.bytes.allocated - baseline.bytes.allocated,
            availability:
                baseline.availability == .available && current.availability == .available
                ? .available : .unavailable,
            scope: baseline.scope == current.scope ? current.scope : .none,
            instrumentation:
                baseline.instrumentation == current.instrumentation
                ? current.instrumentation : .none
        )
    }

}
