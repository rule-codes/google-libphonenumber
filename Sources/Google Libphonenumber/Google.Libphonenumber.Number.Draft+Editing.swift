extension Google.Libphonenumber.Number.Draft {

    public mutating func append(_ addition: some StringProtocol) {
        replace(text.count..<text.count, with: addition)
    }

    public mutating func removeBackward() {
        guard cursor > 0 else { return }
        replace((cursor - 1)..<cursor, with: "")
    }

    public mutating func replace(_ range: Range<Int>, with replacement: some StringProtocol) {
        let range = range.clamped(to: 0..<text.count)
        let replacement = String(replacement)
        let isAsTyped = text == typed
        var lower = Self.count(in: text.prefix(range.lowerBound))
        let upper = Self.count(in: text.prefix(range.upperBound))
        if !isAsTyped, replacement.isEmpty, lower == upper, !range.isEmpty, lower > 0 { lower -= 1 }
        let start = isAsTyped ? range.lowerBound : Self.offset(after: lower, in: typed)
        let end = isAsTyped ? range.upperBound : max(start, Self.offset(after: upper, in: typed))
        typed = String(typed.prefix(start)) + replacement + String(typed.dropFirst(end))
        text = Self.shape(typed, from: region) ?? typed
        cursor =
            text == typed
            ? start + replacement.count
            : Self.offset(after: lower + Self.count(in: replacement), in: text)
    }

    static func isSignificant(_ character: Character) -> Bool {
        guard let byte = Google.Libphonenumber.Input(String(character)).bytes.first else { return false }
        return byte == UInt8(ascii: "+") || Google.Libphonenumber.Input.value(byte) != nil
    }

    static func count(in text: some StringProtocol) -> Int {
        text.count(where: isSignificant)
    }

    static func offset(after count: Int, in text: String) -> Int {
        guard count > 0 else { return 0 }
        var seen = 0
        for (offset, character) in text.enumerated() where isSignificant(character) {
            seen += 1
            if seen == count { return offset + 1 }
        }
        return text.count
    }
}
