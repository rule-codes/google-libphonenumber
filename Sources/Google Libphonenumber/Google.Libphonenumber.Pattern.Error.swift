extension Google.Libphonenumber.Pattern {

    public enum Error: Swift::Error, Sendable, Hashable {

        case unexpectedEnd

        case unexpected(Character)

        case range
    }
}
