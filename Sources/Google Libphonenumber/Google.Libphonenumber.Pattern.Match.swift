extension Google.Libphonenumber.Pattern {

    public struct Match: Sendable, Hashable {

        let digits: [UInt8]

        let bounds: Bounds
    }
}

extension Google.Libphonenumber.Pattern.Match {

    public var text: String { String(decoding: digits.dropLast(bounds.rest(of: digits).count), as: UTF8.self) }

    public var groups: [String?] {
        bounds.groups.map { $0.map { String(decoding: $0.part(of: digits), as: UTF8.self) } }
    }

    public func filled(_ template: some StringProtocol) -> String {
        String(decoding: bounds.expand(String(template), over: digits), as: UTF8.self)
    }
}

extension Google.Libphonenumber.Pattern {

    public func wholeMatch(of digits: some StringProtocol) -> Match? {
        let digits = Array(digits.utf8)
        return match(digits, whole: true).map { Match(digits: digits, bounds: $0) }
    }

    public func prefixMatch(of digits: some StringProtocol) -> Match? {
        let digits = Array(digits.utf8)
        return match(digits, whole: false).map { Match(digits: digits, bounds: $0) }
    }
}
