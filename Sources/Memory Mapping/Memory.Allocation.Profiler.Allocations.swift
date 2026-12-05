import Synchronization

extension Memory.Allocation.Profiler {

    public struct Allocations: Sendable {
        private let profiler: Memory.Allocation.Profiler

        internal init(_ profiler: Memory.Allocation.Profiler) {
            self.profiler = profiler
        }
    }
}

extension Memory.Allocation.Profiler.Allocations {

    public var mean: Double {
        profiler.measurements.withLock { m in
            guard !m.isEmpty else { return 0 }
            let total = m.reduce(0) { $0 + $1.allocations }
            return Double(total) / Double(m.count)
        }
    }

    public var median: Int {
        percentile(50)
    }

    public func percentile(_ p: some BinaryInteger) -> Int {
        profiler.measurements.withLock { m in
            guard !m.isEmpty else { return 0 }

            let sorted = m.map(\.allocations).sorted()
            let index = Int(Double(sorted.count) * Double(p) / 100.0)
            return sorted[min(index, sorted.endIndex - 1)]
        }
    }
}
