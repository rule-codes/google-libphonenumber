extension Google.Libphonenumber.Pattern {

    public enum Error: Swift::Error, Hashable {

        case unexpectedEnd

        case unexpected(Character)

        case range
    }
}
