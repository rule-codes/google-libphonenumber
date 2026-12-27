extension Google.Libphonenumber.Plan {

    public struct Description: Sendable, Hashable {

        public let pattern: Google.Libphonenumber.Pattern

        public let lengths: [Int]

        public let localLengths: [Int]

        public let example: Google.Libphonenumber.Number?
    }
}

extension Google.Libphonenumber.Plan.Description {

    func holds(_ digits: [UInt8]) -> Bool {
        lengths.contains(digits.count) && pattern.match(digits, whole: true) != nil
    }

    func length(_ count: Int) -> Google.Libphonenumber.Number.Length {
        if localLengths.contains(count) { return .localOnly }
        if lengths.contains(count) { return .possible }
        return lengths.allSatisfy { count < $0 } ? .tooShort : lengths.allSatisfy { count > $0 } ? .tooLong : .invalid
    }

    func union(_ other: Self) -> Self {
        Self(
            pattern: pattern,
            lengths: Set(lengths + other.lengths).sorted(),
            localLengths: Set(localLengths + other.localLengths).sorted(),
            example: example
        )
    }
}
