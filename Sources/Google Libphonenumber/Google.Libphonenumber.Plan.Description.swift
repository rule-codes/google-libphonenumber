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
        guard let shortest = lengths.first, let longest = lengths.last else { return .invalid }
        return count < shortest ? .tooShort : count > longest ? .tooLong : lengths.contains(count) ? .possible : .invalid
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
