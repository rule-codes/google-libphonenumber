extension Google.Libphonenumber.Number {

    public enum Length: Sendable, Hashable, CaseIterable {

        case possible

        case localOnly

        case tooShort

        case tooLong

        case invalid
    }
}
