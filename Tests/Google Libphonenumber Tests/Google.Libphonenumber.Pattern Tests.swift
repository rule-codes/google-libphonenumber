import Google_Libphonenumber
import Testing

@Suite struct `Google.Libphonenumber.Pattern Tests` {

    typealias Pattern = Google.Libphonenumber.Pattern

    @Test func `a pattern matches whole numbers and starts of numbers`() throws {
        let pattern = try Pattern(#"(?:1|6\d)\d{3}|[135-9]\d{2,4}"#)
        #expect(pattern.matches("1234"))
        #expect(pattern.matches("61234"))
        #expect(pattern.matches("512"))
        #expect(!pattern.matches("51"))
        #expect(!pattern.matches("2345"))
        #expect(!pattern.matches("1234567"))
        #expect(pattern.starts("1234567"))
        #expect(!pattern.starts("41"))
        #expect(!pattern.matches("12a4"))
        #expect(pattern.description == #"(?:1|6\d)\d{3}|[135-9]\d{2,4}"#)
    }

    @Test func `an optional part and the end of a number are read`() throws {
        let pattern = try Pattern(#"([2-9]\d{2})$|10?"#)
        #expect(pattern.starts("234"))
        #expect(!pattern.starts("2345"))
        #expect(pattern.matches("1"))
        #expect(pattern.matches("10"))
        #expect(!pattern.matches("11"))
    }

    @Test func `a part is repeated as often as is said`() throws {
        let pattern = try Pattern(#"1{99}(?:23){0,2}"#)
        let ones = String(repeating: "1", count: 99)
        #expect(pattern.matches(ones))
        #expect(pattern.matches(ones + "2323"))
        #expect(!pattern.matches(ones + "232323"))
        #expect(!pattern.matches(ones + "1"))
        #expect(!pattern.matches(String(ones.dropLast())))
        #expect(try Pattern("1{0}2").matches("2"))
    }

    @Test(arguments: [
        ("(1", Pattern.Error.unexpectedEnd),
        ("1)", .unexpected(")")),
        ("a", .unexpected("a")),
        (#"\w"#, .unexpected("w")),
        ("[9-1]", .range),
        ("1{3,2}", .range),
        ("1{100}", .range),
        ("(?=1)", .unexpected("=")),
        ("1{a}", .unexpected("a")),
        ("[1", .unexpectedEnd),
    ])
    func `a text that is no pattern is refused`(text: String, error: Pattern.Error) {
        #expect(throws: error) { try Pattern(text) }
    }
}
