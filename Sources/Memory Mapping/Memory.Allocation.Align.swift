public import Kernel
import Memory
public import Memory_Allocation

extension Memory.Allocation {

    public enum Align {}
}

extension Memory.Allocation.Align {

    @inlinable
    public static func down(_ offset: POSIX.Kernel.File.Offset) -> POSIX.Kernel.File.Offset {
        let magnitude: Int64 = Memory.Allocation.alignment.magnitude()
        let aligned = offset.underlying & ~(magnitude - 1)
        return POSIX.Kernel.File.Offset(aligned)
    }

    @inlinable
    public static func up(_ offset: POSIX.Kernel.File.Offset) -> POSIX.Kernel.File.Offset {
        let magnitude: Int64 = Memory.Allocation.alignment.magnitude()
        let aligned = (offset.underlying + magnitude - 1) & ~(magnitude - 1)
        return POSIX.Kernel.File.Offset(aligned)
    }

    @inlinable
    public static func down(_ size: POSIX.Kernel.File.Size) -> POSIX.Kernel.File.Size {
        size.alignedDown(to: Memory.Allocation.alignment)
    }

    @inlinable
    public static func up(_ size: POSIX.Kernel.File.Size) -> POSIX.Kernel.File.Size {
        size.alignedUp(to: Memory.Allocation.alignment)
    }
}
