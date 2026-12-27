import Google_Libphonenumber
import Testing

@Suite struct `Google.Libphonenumber.Number+Plan Tests` {

    typealias Number = Google.Libphonenumber.Number

    @Test func `a number has the region its digits belong to`() throws {
        #expect(try Number("+1 650 253 0000").region == .us)
        #expect(try Number("+1 242 365 1234").region == .bs)
        #expect(try Number("+39 02 3661 8300").region == .it)
        #expect(try Number("+39 06698 12345").region == .va)
        #expect(try Number("+800 1234 5678").region == nil)
        #expect(try Number("+31 6 1234567").region == .nl)
        #expect(try Number("+800 1234 5678").plan?.country.value == 800)
    }

    @Test func `a number is of a kind or not valid`() throws {
        #expect(try Number("+31 6 12345678").kind == .mobile)
        #expect(try Number("+31 20 123 4567").kind == .fixedLine)
        #expect(try Number("+1 650 253 0000").kind == .fixedLineOrMobile)
        #expect(try Number("+800 1234 5678").kind == .tollFree)
        #expect(try Number("+31 6 1234567").kind == nil)
        #expect(try Number("+31 6 12345678").isValid)
        #expect(try !Number("+1 253 0000").isValid)
        #expect(try Number("+1 253 0000").region == nil)
    }

    @Test func `the length of a number says whether it can exist`() throws {
        #expect(try Number("+1 650 253 0000").length == .possible)
        #expect(try Number("+1 253 0000").length == .localOnly)
        #expect(try Number("+1 253 0000").isPossible)
        #expect(try Number("+1 650 253 00000").length == .tooLong)
        #expect(try Number("+1 650 253").length == .tooShort)
        #expect(try !Number("+1 650 253").isPossible)
        #expect(try Number("+31 6 12345678").length(as: .mobile) == .possible)
        #expect(try Number("+31 6 123456").length(as: .mobile) == .tooShort)
        #expect(try Number("+31 6 12345678").length(as: .voicemail) == .invalid)
        #expect(try Number("+800 1234 567").length == .tooShort)
        #expect(try Number("+31 6 123456789").length(as: .mobile) == .invalid)
    }

    @Test func `a number of a code without data is not possible`() throws {
        let number = Number(try ITU.T.E.`164`.Number("+388123456"))
        #expect(number.plan == nil)
        #expect(number.length == .invalid)
        #expect(number.length(as: .mobile) == .invalid)
        #expect(!number.isValid)
    }
}
