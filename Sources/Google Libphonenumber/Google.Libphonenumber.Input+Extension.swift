extension Google.Libphonenumber.Input {

    static let words: [[UInt8]] =
        [
            "extension", "extensio", "extn", "ext", "xtension", "xtensio", "xtn", "xt", "anexo",
        ].map { Array($0.utf8) } + [[0x80, 0x81, 0x82]]

    static let parameter = Array(";ext=".utf8)

    static let integer = Array("int".utf8)

    func split() -> (number: Self, `extension`: [UInt8])? {
        let hasHash = bytes.last == UInt8(ascii: "#")
        let text = hasHash ? bytes.dropLast() : bytes[...]
        let head = Self.trimmed(text) { Self.value($0) != nil }
        let digits = text.dropFirst(head.count)
        guard !digits.isEmpty, let cut = Self.unlabelled(head, count: digits.count, hasHash: hasHash) else { return nil }
        let number = Self(bytes: Array(cut))
        return number.isViable ? (number, Array(digits)) : nil
    }

    static func unlabelled(_ head: ArraySlice<UInt8>, count: Int, hasHash: Bool) -> ArraySlice<UInt8>? {
        if count <= 20, !hasHash, let cut = without(parameter, at: head) { return cut }
        let tail = trimmed(head) { isBlank($0) || $0 == UInt8(ascii: ",") || $0 == UInt8(ascii: "-") }
        let hasMark = tail.last == UInt8(ascii: ":") || tail.last == UInt8(ascii: ".")
        let label = hasMark ? tail.dropLast() : tail
        if count <= 20 {
            for text in words {
                if let cut = without(text, at: label) { return trimmed(cut, while: isSeparator) }
            }
        }
        if count <= 9 {
            if let cut = without(integer, at: label) { return trimmed(cut, while: isSeparator) }
            if let mark = label.last, lowered(mark) == UInt8(ascii: "x") || mark == UInt8(ascii: "#") || mark == UInt8(ascii: "~") {
                return trimmed(label.dropLast(), while: isSeparator)
            }
        }
        if count <= 15, label.last == UInt8(ascii: ";") { return trimmed(label.dropLast(), while: isBlank) }
        if let cut = uncommaed(head, after: hasMark ? trimmed(label, while: isSeparator) : tail, count: count) { return cut }
        guard hasHash, count <= 6 else { return nil }
        let cut = trimmed(head) { $0 == UInt8(ascii: "-") || $0 == UInt8(ascii: " ") }
        return cut.count < head.count ? cut : nil
    }

    @inline(__always)
    static func uncommaed(_ head: ArraySlice<UInt8>, after start: ArraySlice<UInt8>, count: Int) -> ArraySlice<UInt8>? {
        let commas = head.dropFirst(start.count).drop { $0 != UInt8(ascii: ",") }
        guard !commas.isEmpty else { return nil }
        let isInLimit = count <= 9 || count <= 15 && commas.dropFirst().first == UInt8(ascii: ",")
        return isInLimit ? trimmed(head.dropLast(commas.count), while: isBlank) : nil
    }

    @inline(__always)
    static func without(_ word: [UInt8], at text: ArraySlice<UInt8>) -> ArraySlice<UInt8>? {
        var end = text.reversed().makeIterator()
        for byte in word.reversed() {
            guard let last = end.next(), lowered(last) == byte else { return nil }
        }
        return text.dropLast(word.count)
    }

    @inline(__always)
    static func trimmed(_ text: ArraySlice<UInt8>, while isIncluded: (UInt8) -> Bool) -> ArraySlice<UInt8> {
        guard let last = text.lastIndex(where: { !isIncluded($0) }) else { return [] }
        return text[...last]
    }

    static func lowered(_ byte: UInt8) -> UInt8 { isLetter(byte) ? byte | 0x20 : byte }

    static func isBlank(_ byte: UInt8) -> Bool { byte == UInt8(ascii: " ") || byte == UInt8(ascii: "\t") }

    static func isSeparator(_ byte: UInt8) -> Bool { isBlank(byte) || byte == UInt8(ascii: ",") }
}
