extension Google.Libphonenumber.Plan {

    public struct Format: Sendable, Hashable {

        public let pattern: Google.Libphonenumber.Pattern

        public let leadingDigits: [Google.Libphonenumber.Pattern]

        public let national: String

        public let international: String?

        public let nationalPrefixRule: String?

        public let carrierRule: String?

        public let isNationalPrefixOptional: Bool
    }
}

extension Google.Libphonenumber.Plan.Format {

    var nationalTemplate: String {
        guard let nationalPrefixRule, let dollar = national.firstIndex(of: "$") else { return national }
        let group = national[dollar...].prefix(2)
        let parts = nationalPrefixRule.split(separator: "$1", maxSplits: 1, omittingEmptySubsequences: false)
        return String(national[..<dollar]) + parts.joined(separator: group) + national[dollar...].dropFirst(2)
    }

    func apply(_ template: String, to digits: [UInt8]) -> String? {
        if let last = leadingDigits.last, last.match(digits, whole: false) == nil { return nil }
        return pattern.match(digits, whole: true).map { String(decoding: $0.expand(template, over: digits), as: UTF8.self) }
    }
}
