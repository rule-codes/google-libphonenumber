public import ITU_T_E_164

extension Google.Libphonenumber.Number {

    public enum Error: Swift::Error, Sendable, Hashable {

        case notNumber

        case missingRegion

        case countryCode

        case tooShort

        case tooShortAfterInternationalPrefix

        case tooLong

        case `extension`(String)

        case number(ITU.T.E164.Number.Error)
    }
}
