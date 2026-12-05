#if Benchmark && (os(macOS) || os(Linux))
    import Benchmark
    import Cardinal
    import Memory_Mapping
    import Memory_Mapping_Benchmark
    import Testing

    #if canImport(Darwin)
        import Darwin
    #elseif canImport(Glibc)
        import Glibc
    #endif

    enum `Benchmark.Probe+Allocations Tests` {}

    extension `Benchmark.Probe+Allocations Tests` {
        @Suite
        struct Test {
            @Suite struct Unit {}
        }
    }

    extension `Benchmark.Probe+Allocations Tests` {
        /// The allocation calls of each measurement of `operation`, run 4 times a batch over 3 measurements.
        static func calls(_ operation: @escaping @Sendable (inout Cardinal) -> Void) throws -> [UInt] {
            let plan = try Benchmark.Plan(warmup: 1, measurements: 3, batch: 4)
            let workload = Benchmark.Workload<Cardinal, Never>(
                setup: { .zero },
                operation: operation,
                teardown: { _ in }
            )
            let receipt = try Benchmark.run(plan: plan, workload: workload, probe: .allocations)
            return receipt.measurement.values.map(\.calls.rawValue)
        }
    }

    extension `Benchmark.Probe+Allocations Tests`.Test.Unit {
        /// The harness itself may allocate in a debug build, the same for both workloads, so the test compares them.
        @Test
        func `each measurement counts the allocation calls of its batch`() throws {
            let idle = try `Benchmark.Probe+Allocations Tests`.calls { count in count = Cardinal(count.rawValue &+ 1) }
            let allocating = try `Benchmark.Probe+Allocations Tests`.calls { _ in unsafe free(malloc(16)) }
            #expect(zip(allocating, idle).map { $0 - $1 } == [4, 4, 4])
            #expect(Set(idle).count == 1)
        }
    }
#endif
