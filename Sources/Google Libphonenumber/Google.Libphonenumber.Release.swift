extension Google.Libphonenumber {

    public struct Release: Sendable, Hashable {

        public let major: Int

        public let minor: Int

        public let patch: Int
    }
}

extension Google.Libphonenumber.Release: CustomStringConvertible {

    public var description: String { "\(major).\(minor).\(patch)" }
}
