import Foundation
import SwiftData

// Compatibility shim: the original source references
// `persistentModelID.hashValueAsUUID`, which is not defined anywhere
// in the original files. This extension only supplies that missing
// member so the unmodified source can compile; it does not change
// any original file.
extension PersistentIdentifier {
    var hashValueAsUUID: UUID {
        var hasher = Hasher()
        hash(into: &hasher)
        let value = UInt64(bitPattern: Int64(hasher.finalize()))
        let bytes: [UInt8] = (0..<16).map { index in
            UInt8((value >> UInt64((index % 8) * 8)) & 0xff)
        }
        return UUID(uuid: (
            bytes[0], bytes[1], bytes[2], bytes[3],
            bytes[4], bytes[5], bytes[6], bytes[7],
            bytes[8], bytes[9], bytes[10], bytes[11],
            bytes[12], bytes[13], bytes[14], bytes[15]
        ))
    }
}
