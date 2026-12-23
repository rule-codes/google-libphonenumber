extension Google.Libphonenumber.Input {

    static let words: [[UInt8]] =
        [
            "extension", "extensio", "extn", "ext", "xtension", "xtensio", "xtn", "xt", "anexo",
        ].map { Array($0.utf8) } + [[0x80, 0x81, 0x82]]

    func split() -> (number: Self, `extension`: [UInt8])? {
        var end = bytes.endIndex
        let hasHash = bytes.last == UInt8(ascii: "#")
        if hasHash { end -= 1 }
        let start = (bytes[..<end].lastIndex { Self.value($0) == nil } ?? -1) + 1
        guard start < end, let cut = label(before: start, count: end - start, hasHash: hasHash) else { return nil }
        let number = Self(bytes: Array(bytes[..<cut]))
        return number.isViable ? (number, Array(bytes[start..<end])) : nil
    }

    func label(before start: Int, count: Int, hasHash: Bool) -> Int? {
        if count <= 20, !hasHash, let cut = word(Array(";ext=".utf8), before: start) { return cut }
        let tail = back(from: start) { Self.isBlank($0) || $0 == UInt8(ascii: ",") || $0 == UInt8(ascii: "-") }
        let hasMark = tail > 0 && (bytes[tail - 1] == UInt8(ascii: ":") || bytes[tail - 1] == UInt8(ascii: "."))
        let label = hasMark ? tail - 1 : tail
        if count <= 20 {
            for text in Self.words {
                if let cut = word(text, before: label) { return back(from: cut, while: Self.isSeparator) }
            }
        }
        if count <= 9 {
            if let cut = word(Array("int".utf8), before: label) { return back(from: cut, while: Self.isSeparator) }
            if label > 0, [UInt8(ascii: "x"), UInt8(ascii: "#"), UInt8(ascii: "~")].contains(bytes[label - 1] | (Self.isLetter(bytes[label - 1]) ? 0x20 : 0)) {
                return back(from: label - 1, while: Self.isSeparator)
            }
        }
        if count <= 15, label > 0, bytes[label - 1] == UInt8(ascii: ";") {
            return back(from: label - 1, while: Self.isBlank)
        }
        if let cut = commas(before: start, tail: tail, label: label, count: count) { return cut }
        guard hasHash, count <= 6 else { return nil }
        let cut = back(from: start) { $0 == UInt8(ascii: "-") || $0 == UInt8(ascii: " ") }
        return cut < start ? cut : nil
    }

    func commas(before start: Int, tail: Int, label: Int, count: Int) -> Int? {
        let first = label < tail ? back(from: label) { Self.isSeparator($0) } : tail
        guard let comma = bytes[first..<start].firstIndex(of: UInt8(ascii: ",")) else { return nil }
        let isDouble = bytes[(comma + 1)...].first == UInt8(ascii: ",")
        return count <= (isDouble ? 15 : 9) ? back(from: comma, while: Self.isBlank) : nil
    }

    func word(_ text: [UInt8], before index: Int) -> Int? {
        let start = index - text.count
        guard start >= 0 else { return nil }
        let isEqual = zip(text, bytes[start..<index]).allSatisfy { $0 == ($1 < 0x80 ? Self.lowered($1) : $1) }
        return isEqual ? start : nil
    }

    func back(from index: Int, while isIncluded: (UInt8) -> Bool) -> Int {
        (bytes[..<index].lastIndex { !isIncluded($0) } ?? -1) + 1
    }

    static func lowered(_ byte: UInt8) -> UInt8 { isLetter(byte) ? byte | 0x20 : byte }

    static func isBlank(_ byte: UInt8) -> Bool { byte == UInt8(ascii: " ") || byte == UInt8(ascii: "\t") }

    static func isSeparator(_ byte: UInt8) -> Bool { isBlank(byte) || byte == UInt8(ascii: ",") }
}
