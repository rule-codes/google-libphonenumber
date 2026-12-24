public import ITU_T_E_164

extension Google.Libphonenumber {

    public struct Number: Sendable, Hashable {

        public let number: ITU.T.E.`164`.Number

        public let `extension`: String?

        public init(_ number: ITU.T.E.`164`.Number) {
            self.number = number
            self.extension = nil
        }

        public init(
            _ number: ITU.T.E.`164`.Number,
            extension: some StringProtocol
        ) throws(Google.Libphonenumber.Number.Error) {
            guard 1...20 ~= `extension`.utf8.count, `extension`.utf8.allSatisfy({ Input.value($0) != nil }) else {
                throw .extension(String(`extension`))
            }
            self.number = number
            self.extension = String(`extension`)
        }
    }
}
