public import Cardinal
import Synchronization

extension Memory.Allocation {

    public final class Profiler: Sendable {
        internal let measurements: Mutex<[Memory.Allocation.Statistics]>

        public init() {
            self.measurements = Mutex([])
        }
    }
}

extension Memory.Allocation.Profiler {

    @discardableResult
    public func profile<T, E: Swift.Error>(
        _ operation: () throws(E) -> T
    ) throws(E) -> T {
        let (result, stats) = try Memory.Allocation.Tracker.measure(operation)

        measurements.withLock { m in
            m.append(stats)
        }

        return result
    }

    @discardableResult
    nonisolated(nonsending)
        public func profile<T, E: Swift.Error>(
            _ operation: nonisolated(nonsending) () async throws(E) -> T
        ) async throws(E) -> T
    {
        let (result, stats) = try await Memory.Allocation.Tracker.measure(operation)

        measurements.withLock { m in
            m.append(stats)
        }

        return result
    }
}

extension Memory.Allocation.Profiler {

    public var count: Int {
        measurements.withLock { $0.count }
    }

    public var all: [Memory.Allocation.Statistics] {
        measurements.withLock { $0 }
    }

    public func reset() {
        measurements.withLock { m in
            m.removeAll()
        }
    }
}

extension Memory.Allocation.Profiler {

    public var bytes: Bytes { Bytes(self) }

    public var allocations: Allocations { Allocations(self) }
}

extension Memory.Allocation.Profiler {

    public func histogram(buckets: Cardinal = 10) -> Memory.Allocation.Histogram {
        measurements.withLock { m in
            let bytes = m.map(\.bytes.allocated)
            return Memory.Allocation.Histogram(values: bytes, buckets: buckets)
        }
    }

    @available(*, deprecated, message: "rewrite: histogram(buckets: Cardinal(UInt(clamping: $0)))")
    @_disfavoredOverload
    public func histogram(buckets: Int) -> Memory.Allocation.Histogram {
        histogram(buckets: Cardinal(UInt(clamping: buckets)))
    }
}
