extension Google.Libphonenumber.Pattern {

    struct Compiler {

        var bytes: [UInt8]

        var position = 0

        var groups = 0

        init(_ text: some StringProtocol) {
            self.bytes = Array(text.utf8)
        }
    }
}

extension Google.Libphonenumber.Pattern.Compiler {

    typealias Pattern = Google.Libphonenumber.Pattern

    var next: UInt8? { position < bytes.count ? bytes[position] : nil }

    var unexpected: Pattern.Error {
        next.map { .unexpected(Character(Unicode.Scalar($0))) } ?? .unexpectedEnd
    }

    mutating func take(_ byte: UInt8) -> Bool {
        guard next == byte else { return false }
        position += 1
        return true
    }

    mutating func expect(_ byte: UInt8) throws(Pattern.Error) {
        guard take(byte) else { throw unexpected }
    }

    mutating func compile() throws(Pattern.Error) -> [Pattern.Instruction] {
        let program = try choice()
        guard next == nil else { throw unexpected }
        return program
    }

    mutating func choice() throws(Pattern.Error) -> [Pattern.Instruction] {
        let first = try sequence()
        guard take(UInt8(ascii: "|")) else { return first }
        let rest = try choice()
        return [.split(first.count + 2)] + first + [.jump(rest.count + 1)] + rest
    }

    mutating func sequence() throws(Pattern.Error) -> [Pattern.Instruction] {
        var program: [Pattern.Instruction] = []
        while let byte = next, byte != UInt8(ascii: "|"), byte != UInt8(ascii: ")") {
            program += try repeated(try atom(byte))
        }
        return program
    }

    mutating func atom(_ byte: UInt8) throws(Pattern.Error) -> [Pattern.Instruction] {
        if let digit = Google.Libphonenumber.Input.value(byte) {
            position += 1
            return [.digit(Pattern.Set(bits: 1 << digit))]
        }
        switch byte {
        case UInt8(ascii: "\\"):
            position += 1
            try expect(UInt8(ascii: "d"))
            return [.digit(.all)]

        case UInt8(ascii: "$"):
            position += 1
            return [.end]

        case UInt8(ascii: "["):
            position += 1
            return [.digit(try set())]

        case UInt8(ascii: "("):
            position += 1
            return try group()

        default:
            throw unexpected
        }
    }

    mutating func group() throws(Pattern.Error) -> [Pattern.Instruction] {
        if take(UInt8(ascii: "?")) {
            try expect(UInt8(ascii: ":"))
            let program = try choice()
            try expect(UInt8(ascii: ")"))
            return program
        }
        let index = groups
        groups += 1
        let program = try choice()
        try expect(UInt8(ascii: ")"))
        return [.open(index)] + program + [.close(index)]
    }

    mutating func set() throws(Pattern.Error) -> Pattern.Set {
        var result = Pattern.Set(bits: 0)
        while !take(UInt8(ascii: "]")) {
            let first = try digit()
            let last = take(UInt8(ascii: "-")) ? try digit() : first
            guard first <= last else { throw .range }
            result.insert(first...last)
        }
        return result
    }

    mutating func digit() throws(Pattern.Error) -> UInt8 {
        guard let digit = next.flatMap(Google.Libphonenumber.Input.value) else { throw unexpected }
        position += 1
        return digit
    }

    mutating func number() throws(Pattern.Error) -> Int {
        var result = Int(try digit())
        while let digit = next.flatMap(Google.Libphonenumber.Input.value) {
            position += 1
            result = result * 10 + Int(digit)
            guard result < 100 else { throw .range }
        }
        return result
    }

    mutating func repeated(_ atom: [Pattern.Instruction]) throws(Pattern.Error) -> [Pattern.Instruction] {
        if take(UInt8(ascii: "?")) { return [.split(atom.count + 1)] + atom }
        guard take(UInt8(ascii: "{")) else { return atom }
        let least = try number()
        let most = take(UInt8(ascii: ",")) ? try number() : least
        try expect(UInt8(ascii: "}"))
        guard least <= most else { throw .range }
        var optional: [Pattern.Instruction] = []
        for _ in least..<most {
            optional = [.split(atom.count + optional.count + 1)] + atom + optional
        }
        return Array(repeatElement(atom, count: least).joined()) + optional
    }
}
