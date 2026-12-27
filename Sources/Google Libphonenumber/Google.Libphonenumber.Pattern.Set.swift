extension Google.Libphonenumber.Pattern {

    struct Set: Sendable, Hashable {

        var bits: UInt16
    }
}

extension Google.Libphonenumber.Pattern.Set {

    static let all = Self(bits: 0b11_1111_1111)

    func contains(_ byte: UInt8) -> Bool {
        guard let digit = Google.Libphonenumber.Input.value(byte) else { return false }
        return bits & 1 &<< UInt16(digit) != 0
    }

    mutating func insert(_ digits: ClosedRange<UInt8>) {
        for digit in digits {
            bits |= 1 << digit
        }
    }
}
