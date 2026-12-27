extension Google.Libphonenumber.Plan {

    func withoutNationalPrefix(_ digits: [UInt8]) -> [UInt8] {
        guard let match = nationalPrefixForParsing?.match(digits, whole: false) else { return digits }
        let rest = match.rest(of: digits)
        let stripped =
            if let nationalPrefixTransform, match.groups.last != .some(nil) {
                match.expand(nationalPrefixTransform, over: digits) + rest
            } else {
                Array(rest)
            }
        let losesValidity =
            general.pattern.match(digits, whole: true) != nil && general.pattern.match(stripped, whole: true) == nil
        return losesValidity ? digits : stripped
    }

    func withoutInternationalPrefix(_ digits: [UInt8]) -> [UInt8]? {
        guard let match = internationalPrefix?.match(digits, whole: false) else { return nil }
        let rest = match.rest(of: digits)
        return rest.first == UInt8(ascii: "0") ? nil : Array(rest)
    }
}
