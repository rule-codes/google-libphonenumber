extension Google.Libphonenumber {

    public struct Pattern: Sendable, Hashable, CustomStringConvertible {

        public let description: String

        let program: [Instruction]

        let groups: Int

        public init(_ text: some StringProtocol) throws(Google.Libphonenumber.Pattern.Error) {
            var compiler = Compiler(text)
            self.program = try compiler.compile()
            self.groups = compiler.groups
            self.description = String(text)
        }
    }
}

extension Google.Libphonenumber.Pattern {

    init(table text: some StringProtocol) {
        do throws(Google.Libphonenumber.Pattern.Error) {
            try self.init(text)
        } catch {
            preconditionFailure("The generated table holds the pattern \(text), which cannot be read: \(error)")
        }
    }

    public func matches(_ digits: some StringProtocol) -> Bool {
        match(Array(digits.utf8), whole: true) != nil
    }

    public func starts(_ digits: some StringProtocol) -> Bool {
        match(Array(digits.utf8), whole: false) != nil
    }
}
