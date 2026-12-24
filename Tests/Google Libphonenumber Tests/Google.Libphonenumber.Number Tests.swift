import Google_Libphonenumber
import Testing

@Suite struct `Google.Libphonenumber.Number Tests` {

    typealias Number = Google.Libphonenumber.Number

    @Test func `an extension holds one to twenty digits`() throws {
        let number = try ITU.T.E.`164`.Number("+31201234567")
        #expect(Number(number).extension == nil)
        #expect(try Number(number, extension: "0042").extension == "0042")
        #expect(throws: Number.Error.extension("")) { try Number(number, extension: "") }
        #expect(throws: Number.Error.extension("4a")) { try Number(number, extension: "4a") }
        #expect(throws: Number.Error.extension("123456789012345678901")) {
            try Number(number, extension: "123456789012345678901")
        }
    }
}
