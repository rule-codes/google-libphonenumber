extension Google.Libphonenumber.Plan {

    func kind(_ digits: [UInt8]) -> Google.Libphonenumber.Kind? {
        guard general.holds(digits) else { return nil }
        func holds(_ kind: Google.Libphonenumber.Kind) -> Bool { descriptions[kind]?.holds(digits) ?? false }
        guard let kind = Google.Libphonenumber.Kind.allCases.first(where: holds) else { return nil }
        return kind == .fixedLine && holds(.mobile) ? .fixedLineOrMobile : kind
    }

    public func description(of kind: Google.Libphonenumber.Kind) -> Description? {
        guard kind == .fixedLineOrMobile else { return descriptions[kind] }
        guard let fixedLine = descriptions[.fixedLine], let mobile = descriptions[.mobile] else {
            return descriptions[.fixedLine] ?? descriptions[.mobile]
        }
        return fixedLine.union(mobile)
    }

    public func example(of kind: Google.Libphonenumber.Kind) -> Google.Libphonenumber.Number? {
        description(of: kind)?.example
    }
}
