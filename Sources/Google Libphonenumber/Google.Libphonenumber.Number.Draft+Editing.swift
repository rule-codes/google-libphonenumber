extension Google.Libphonenumber.Number.Draft {

    public mutating func append(_ addition: some StringProtocol) {
        replace(text.count..<text.count, with: addition)
    }

    public mutating func removeBackward() {
        guard cursor > 0 else { return }
        edit(from: text.prefix(cursor).dropLast(), to: text.prefix(cursor), with: "")
    }

    public mutating func replace(_ range: Range<Int>, with replacement: some StringProtocol) {
        edit(from: text.prefix(max(0, range.lowerBound)), to: text.prefix(max(0, range.upperBound)), with: String(replacement))
    }

    mutating func edit(from start: Substring, to end: Substring, with replacement: String) {
        let isAsTyped = text == typed
        var lower = Self.count(in: start)
        let upper = Self.count(in: end)
        if !isAsTyped, replacement.isEmpty, lower == upper, start.count < end.count, lower > 0 { lower -= 1 }
        let head = isAsTyped ? start : Self.prefix(of: typed, holding: lower)
        let tail = typed.dropFirst(isAsTyped ? end.count : Self.prefix(of: typed, holding: upper).count)
        let edited = String(head) + replacement
        typed = edited + tail
        text = Self.shape(typed, from: region) ?? typed
        cursor = text == typed ? edited.count : Self.prefix(of: text, holding: Self.count(in: edited)).count
    }

    static func isSignificant(_ character: Character) -> Bool {
        guard let byte = Google.Libphonenumber.Input(String(character)).bytes.first else { return false }
        return byte == UInt8(ascii: "+") || Google.Libphonenumber.Input.value(byte) != nil
    }

    static func count(in text: some StringProtocol) -> Int {
        text.count(where: isSignificant)
    }

    static func prefix(of text: String, holding count: Int) -> Substring {
        var seen = 0
        var rest = text[...]
        while seen < count, let character = rest.popFirst() {
            if isSignificant(character) { seen += 1 }
        }
        return text.dropLast(rest.count)
    }
}
