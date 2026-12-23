extension Google.Libphonenumber.Number {

    public enum Error: Swift::Error, Sendable, Hashable {

        case notNumber

        case missingRegion

        case countryCode

        case tooShort

        case tooShortAfterInternationalPrefix

        case tooLong

        case `extension`(String)
    }
}
