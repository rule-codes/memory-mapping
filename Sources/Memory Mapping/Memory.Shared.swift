public import Kernel

#if !os(Windows)

    extension Memory.Shared {

        public static func open(
            name: Swift.String,
            mode: Mode
        ) throws(Memory.Error) -> POSIX.Kernel.Descriptor {

            var fd: POSIX.Kernel.Descriptor? = nil
            var openError: Memory.Shared.Error? = nil
            name.withCString { namePtr in
                do throws(Self.Error) {
                    fd = try unsafe Self.open(
                        name: namePtr,
                        access: mode.access,
                        permissions: mode.permissions,
                        options: mode.options
                    )
                } catch {
                    openError = error
                }
            }
            if let fd {
                return fd
            }
            if let openError {
                throw Memory.Error(from: openError)
            }
            preconditionFailure("unreachable: withCString must set fd or openError")
        }

        public static func unlink(name: Swift.String) throws(Memory.Error) {
            var unlinkError: Memory.Shared.Error?
            name.withCString { namePtr in
                do throws(Self.Error) {
                    try unsafe Self.unlink(name: namePtr)
                } catch {
                    unlinkError = error
                }
            }
            if let unlinkError {
                throw Memory.Error(from: unlinkError)
            }
        }
    }

#endif

#if os(Windows)

    extension Memory.Shared {

        public static func open(
            name: Swift.String,
            size: Windows.Kernel.File.Size,
            mode: Mode
        ) throws(Memory.Error) -> Windows.Kernel.Descriptor {
            do throws(Self.Error) {
                return try Self.open(
                    name: name,
                    size: size,
                    access: mode.access,
                    options: mode.options
                )
            } catch {
                throw Memory.Error(from: error)
            }
        }

        public static func open(
            name: Swift.String,
            mode: Mode
        ) throws(Memory.Error) -> Windows.Kernel.Descriptor {
            do throws(Self.Error) {
                return try Self.open(
                    name: name,
                    access: mode.access
                )
            } catch {
                throw Memory.Error(from: error)
            }
        }

        public static func close(
            _ descriptor: consuming Windows.Kernel.Descriptor
        ) throws(Windows.Kernel.Close.Error) {
            try Windows.Kernel.Close.close(descriptor)
        }
    }

#endif
