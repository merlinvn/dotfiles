import Foundation
import Darwin

func cpuTicks() -> (UInt64, UInt64)? {
    var info: processor_info_array_t?
    var count: mach_msg_type_number_t = 0
    var processors: natural_t = 0

    let result = host_processor_info(
        mach_host_self(),
        PROCESSOR_CPU_LOAD_INFO,
        &processors,
        &info,
        &count
    )

    guard result == KERN_SUCCESS, let info = info else {
        return nil
    }

    defer {
        vm_deallocate(
            mach_task_self_,
            vm_address_t(bitPattern: info),
            vm_size_t(count) * vm_size_t(MemoryLayout<integer_t>.size)
        )
    }

    var idle: UInt64 = 0
    var total: UInt64 = 0

    for i in 0..<Int(processors) {
        let offset = i * Int(CPU_STATE_MAX)
        for state in 0..<Int(CPU_STATE_MAX) {
            let ticks = UInt64(UInt32(bitPattern: info[offset + state]))
            total += ticks
            if state == Int(CPU_STATE_IDLE) {
                idle += ticks
            }
        }
    }

    return (idle, total)
}

guard let (idle1, total1) = cpuTicks() else { exit(1) }
Thread.sleep(forTimeInterval: 0.5)
guard let (idle2, total2) = cpuTicks() else { exit(1) }

let deltaTotal = total2 >= total1 ? total2 - total1 : 0
let deltaIdle = idle2 >= idle1 ? idle2 - idle1 : 0

let usage = deltaTotal > 0
    ? Int((Double(deltaTotal - min(deltaIdle, deltaTotal)) / Double(deltaTotal) * 100).rounded())
    : 0

print(usage)
