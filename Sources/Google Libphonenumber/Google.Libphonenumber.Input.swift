extension Google.Libphonenumber {

    struct Input {

        var bytes: [UInt8]
    }
}

extension Google.Libphonenumber.Input {

    static let letter: UInt8 = 0xFE

    static let symbol: UInt8 = 0xFF

    init(_ text: some StringProtocol) {
        self.bytes = []
        bytes.reserveCapacity(text.utf8.count)
        var iterator = text.utf8.makeIterator()
        var decoder = UTF8()
        while case .scalarValue(let scalar) = decoder.decode(&iterator) {
            if let byte = Self.fold(scalar) { bytes.append(byte) }
        }
    }

    static func value(_ byte: UInt8) -> UInt8? {
        let digit = byte &- UInt8(ascii: "0")
        return digit < 10 ? digit : nil
    }

    static func fold(_ scalar: Unicode.Scalar) -> UInt8? {
        switch scalar.value {
        case 0x00..<0x80: UInt8(truncatingIfNeeded: scalar.value)
        case 0x301, 0xAD, 0x200B, 0x2060: nil
        case 0xA0, 0x3000: UInt8(ascii: " ")
        case 0xD3, 0xF3: UInt8(ascii: "o")
        case 0x2010...0x2015, 0x2212, 0x30FC: UInt8(ascii: "-")
        case 0x2053, 0x223C: UInt8(ascii: "~")
        case 0xFF01...0xFF5E: UInt8(truncatingIfNeeded: scalar.value &- 0xFEE0)
        case 0x434: 0x80
        case 0x43E: 0x81
        case 0x431: 0x82
        default: other(scalar)
        }
    }

    static func other(_ scalar: Unicode.Scalar) -> UInt8 {
        if scalar.properties.numericType == .decimal, let digit = scalar.properties.numericValue.flatMap(UInt8.init(exactly:)) {
            return UInt8(ascii: "0") | digit
        }
        return scalar.properties.isAlphabetic || scalar.properties.numericType != nil ? letter : symbol
    }
}

extension Google.Libphonenumber.Input {

    static func isLetter(_ byte: UInt8) -> Bool {
        (byte | 0x20) &- UInt8(ascii: "a") < 26
    }

    static func isPunctuation(_ byte: UInt8) -> Bool {
        switch byte {
        case UInt8(ascii: "-"), UInt8(ascii: " "), UInt8(ascii: "("), UInt8(ascii: ")"), UInt8(ascii: "["), UInt8(ascii: "]"),
            UInt8(ascii: "."), UInt8(ascii: "/"), UInt8(ascii: "~"), UInt8(ascii: "*"), UInt8(ascii: "x"):
            true

        default: false
        }
    }

    static func isKept(_ byte: UInt8) -> Bool {
        value(byte) != nil || isLetter(byte) || byte == UInt8(ascii: "#") || 0x80...0x82 ~= byte || byte == letter
    }

    static func keypad(_ letter: UInt8) -> UInt8 {
        switch letter | 0x20 {
        case UInt8(ascii: "a")...UInt8(ascii: "c"): UInt8(ascii: "2")
        case UInt8(ascii: "d")...UInt8(ascii: "f"): UInt8(ascii: "3")
        case UInt8(ascii: "g")...UInt8(ascii: "i"): UInt8(ascii: "4")
        case UInt8(ascii: "j")...UInt8(ascii: "l"): UInt8(ascii: "5")
        case UInt8(ascii: "m")...UInt8(ascii: "o"): UInt8(ascii: "6")
        case UInt8(ascii: "p")...UInt8(ascii: "s"): UInt8(ascii: "7")
        case UInt8(ascii: "t")...UInt8(ascii: "v"): UInt8(ascii: "8")
        default: UInt8(ascii: "9")
        }
    }
}

extension Google.Libphonenumber.Input {

    var candidate: Self {
        func isSlash(_ byte: UInt8) -> Bool { byte == UInt8(ascii: "/") || byte == UInt8(ascii: "\\") }
        let start = bytes.drop { $0 != UInt8(ascii: "+") && Self.value($0) == nil }
        let kept = Self.trimmed(start) { !Self.isKept($0) }
        var rest = kept.drop { !isSlash($0) }
        while !rest.isEmpty {
            let after = rest.dropFirst()
            if after.first(where: { $0 != UInt8(ascii: " ") }) == UInt8(ascii: "x") {
                return Self(bytes: Array(kept.dropLast(rest.count)))
            }
            rest = after.drop { !isSlash($0) }
        }
        return Self(bytes: Array(kept))
    }

    var isViable: Bool {
        bytes.count == 2 && bytes.allSatisfy { Self.value($0) != nil } || holdsThreeDigits
    }

    var holdsThreeDigits: Bool {
        var digits = 0
        for byte in bytes.drop(while: { $0 == UInt8(ascii: "+") }) {
            if Self.value(byte) != nil {
                digits += 1
            } else {
                guard Self.isPunctuation(byte) || digits >= 3 && Self.isLetter(byte) else { return false }
            }
        }
        return digits >= 3
    }

    var hasPlus: Bool { bytes.first == UInt8(ascii: "+") }

    var normalized: [UInt8] {
        let isVanity = bytes.lazy.filter(Self.isLetter).count >= 3
        return bytes.compactMap { byte in
            Self.value(byte) != nil ? byte : isVanity && Self.isLetter(byte) ? Self.keypad(byte) : nil
        }
    }
}
