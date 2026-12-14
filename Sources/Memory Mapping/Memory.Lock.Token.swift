public import Kernel

extension Memory.Lock.Token {

    public static func acquire(
        descriptor: borrowing POSIX.Kernel.Descriptor,
        range: POSIX.Kernel.Lock.Range,
        kind: Memory.Lock.Kind
    ) throws(POSIX.Kernel.Lock.Error) -> Memory.Lock.Token {

        let duped: POSIX.Kernel.Descriptor
        do throws(POSIX.Kernel.Descriptor.Duplicate.Error) {
            duped = try POSIX.Kernel.Descriptor.Duplicate.duplicate(descriptor)
        } catch {
            throw .unavailable
        }

        let kernelKind: POSIX.Kernel.Lock.Kind
        switch kind {
        case .shared: kernelKind = .shared
        case .exclusive: kernelKind = .exclusive
        }

        do throws(POSIX.Kernel.Lock.Error) {
            try POSIX.Kernel.Lock.lock(duped, range: range, kind: kernelKind)
        } catch {

            do throws(POSIX.Kernel.Close.Error) {
                try POSIX.Kernel.Close.close(consume duped)
            } catch {}
            throw error
        }

        var ownedFd: POSIX.Kernel.Descriptor? = consume duped
        return Memory.Lock.Token(release: {
            guard let fd = ownedFd.take() else { return }
            do throws(POSIX.Kernel.Lock.Error) {
                try POSIX.Kernel.Lock.unlock(fd, range: range)
            } catch {}
            do throws(POSIX.Kernel.Close.Error) {
                try POSIX.Kernel.Close.close(consume fd)
            } catch {}
        })
    }
}
