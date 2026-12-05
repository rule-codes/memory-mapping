#if Benchmark
    public import Benchmark
    public import Memory_Mapping

    extension Benchmark.Probe
    where
        State == Memory.Allocation.Count,
        Observation == Memory.Allocation.Count,
        Failure == Memory.Allocation.Count.Error
    {
        /// The allocation calls each measured batch makes, on the thread that runs it: a benchmark states an absolute
        /// number for a named call ("`SHA1.digest` makes 0 allocations"). The warm-up of `Benchmark.run` is not
        /// counted, nor the workload's setup and teardown.
        public static var allocations: Self {
            .init(
                start: {
                    Result { () throws(Failure) -> State in try Memory.Allocation.Count.capture() }
                },
                stop: { start in
                    Result { () throws(Failure) -> Observation in try Memory.Allocation.Count.capture().since(start) }
                }
            )
        }
    }
#endif
