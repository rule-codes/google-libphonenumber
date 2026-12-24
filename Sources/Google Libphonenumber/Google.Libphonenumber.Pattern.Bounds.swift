extension Google.Libphonenumber.Pattern {

    struct Bounds: Sendable, Hashable {

        var end: Int

        var groups: [Range<Int>?]
    }
}

extension Google.Libphonenumber.Pattern.Bounds {

    func expand(_ template: String, over digits: [UInt8]) -> [UInt8] {
        var result: [UInt8] = []
        result.reserveCapacity(template.utf8.count + digits.count)
        var isReference = false
        for byte in template.utf8 {
            if isReference, let number = Google.Libphonenumber.Input.value(byte), number > 0, number <= groups.count {
                if let range = groups[Int(number) - 1] { result += digits[range] }
                isReference = false
            } else if byte == UInt8(ascii: "$") {
                isReference = true
            } else {
                result.append(byte)
            }
        }
        return result
    }
}

extension Google.Libphonenumber.Pattern.Bounds {

    func closed(at end: Int) -> Self {
        Self(end: end, groups: groups.map { $0.map { $0.lowerBound..<min($0.upperBound, end) } })
    }

    func opening(_ template: String, over digits: [UInt8]) -> [UInt8] {
        var result: [UInt8] = []
        var literals: [UInt8] = []
        var isReference = false
        for byte in template.utf8 {
            if isReference, let number = Google.Libphonenumber.Input.value(byte), number > 0, number <= groups.count {
                guard let range = groups[Int(number) - 1], !range.isEmpty else { return result }
                result += literals
                result += digits[range]
                literals = []
                isReference = false
            } else if byte == UInt8(ascii: "$") {
                isReference = true
            } else {
                literals.append(byte)
            }
        }
        return result
    }
}
