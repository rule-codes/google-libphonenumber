extension Google.Libphonenumber.Pattern {

    struct Bounds: Sendable, Hashable {

        var end = 0

        var groups: [Group?]
    }
}

extension Google.Libphonenumber.Pattern.Bounds {

    func rest(of digits: [UInt8]) -> ArraySlice<UInt8> { digits.dropFirst(end) }

    func expand(_ template: String, over digits: [UInt8]) -> [UInt8] {
        var result: [UInt8] = []
        result.reserveCapacity(template.utf8.count + digits.count)
        var isReference = false
        for byte in template.utf8 {
            if isReference, let group = group(byte) {
                if let group { result += group.part(of: digits) }
                isReference = false
            } else {
                isReference = byte == UInt8(ascii: "$")
                if !isReference { result.append(byte) }
            }
        }
        return result
    }

    func opening(_ template: String, over digits: [UInt8]) -> [UInt8] {
        var result: [UInt8] = []
        var literals: [UInt8] = []
        var isReference = false
        for byte in template.utf8 {
            if isReference, let group = group(byte) {
                guard let part = group?.part(of: digits), !part.isEmpty else { return result }
                result += literals
                result += part
                literals = []
                isReference = false
            } else {
                isReference = byte == UInt8(ascii: "$")
                if !isReference { literals.append(byte) }
            }
        }
        return result
    }

    func group(_ byte: UInt8) -> Google.Libphonenumber.Pattern.Group?? {
        guard let number = Google.Libphonenumber.Input.value(byte), number > 0 else { return nil }
        return groups.dropFirst(Int(number) - 1).first
    }
}
