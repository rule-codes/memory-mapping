extension Memory.Allocation.Leak {

    public final class Detector: Sendable {
        internal let baseline: Memory.Allocation.Statistics

        public init() {
            self.baseline = Memory.Allocation.Statistics.capture()
        }
    }
}

extension Memory.Allocation.Leak.Detector {

    public var detected: Bool {
        net.allocations > 0
    }

    /// Throws `Memory.Allocation.Leak.Error.detected` when more allocations are live than at the baseline.
    public func check(
        file: StaticString = #file,
        line: UInt = #line
    ) throws(Memory.Allocation.Leak.Error) {
        let netAllocs = net.allocations
        guard netAllocs == 0 else {
            throw .detected(
                allocations: netAllocs,
                bytes: delta().bytes.allocated,
                file: file,
                line: line
            )
        }
    }
}

extension Memory.Allocation.Leak.Detector {

    @available(*, deprecated, renamed: "check(file:line:)")
    public func assertNone(
        file: StaticString = #file,
        line: UInt = #line
    ) throws(Memory.Allocation.Leak.Error) {
        try check(file: file, line: line)
    }
}

extension Memory.Allocation.Leak.Detector {

    public var net: Net { Net(self) }
}

extension Memory.Allocation.Leak.Detector {

    public func delta() -> Memory.Allocation.Statistics {
        let current = Memory.Allocation.Statistics.capture()
        return Memory.Allocation.Statistics.delta(from: baseline, to: current)
    }
}
