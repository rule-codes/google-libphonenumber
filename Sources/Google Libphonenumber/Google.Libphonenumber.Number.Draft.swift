extension Google.Libphonenumber.Number {

    public struct Draft: Sendable, Hashable {

        public let region: Google.Libphonenumber.Region?

        public internal(set) var typed: String

        public internal(set) var text: String

        public internal(set) var cursor: Int

        public init(from region: Google.Libphonenumber.Region? = nil) {
            self.region = region
            self.typed = ""
            self.text = ""
            self.cursor = 0
        }
    }
}
