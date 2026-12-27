extension Google.Libphonenumber.Pattern {

    struct Group: Sendable, Hashable {

        let start: Int

        var end = Int.max
    }
}

extension Google.Libphonenumber.Pattern.Group {

    func part(of digits: [UInt8]) -> ArraySlice<UInt8> { digits.prefix(end).dropFirst(start) }
}
