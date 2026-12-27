import Google_Libphonenumber
import Testing

@Suite struct `Google.Libphonenumber.Pattern.Match Tests` {

    typealias Pattern = Google.Libphonenumber.Pattern

    @Test func `a match of a whole number gives its groups and fills a template with them`() throws {
        let match = try #require(try Pattern(#"(\d{2})(\d{3,4})"#).wholeMatch(of: "301234"))
        #expect(match.text == "301234")
        #expect(match.groups == ["30", "1234"])
        #expect(match.filled("(0$1) $2-") == "(030) 1234-")
        #expect(try Pattern(#"(\d{2})(\d{3,4})"#).wholeMatch(of: "3012345") == nil)
    }

    @Test func `a match of the start leaves out what follows`() throws {
        let match = try #require(try Pattern(#"0(1\d)?"#).prefixMatch(of: "01234"))
        #expect(match.text == "012")
        #expect(match.groups == ["12"])
        #expect(match.filled("9$1") == "912")
        #expect(try Pattern(#"0(1\d)?"#).prefixMatch(of: "123") == nil)
    }

    @Test func `a group that took no part is nil and fills nothing`() throws {
        let match = try #require(try Pattern(#"([457]\d{6})$|1"#).prefixMatch(of: "12684601234"))
        #expect(match.text == "1")
        #expect(match.groups == [nil])
        #expect(match.filled("268$1") == "268")
    }

    @Test func `a dollar sign refers to a group only with the number of one behind it`() throws {
        let match = try #require(try Pattern(#"(\d{2})(\d)"#).wholeMatch(of: "301"))
        #expect(match.filled("$1$2") == "301")
        #expect(match.filled("$31") == "31")
        #expect(match.filled("$a1") == "a1")
        #expect(match.filled("$02") == "02")
    }

    @Test func `a set without digits matches nothing`() throws {
        let pattern = try Pattern(#"([]\d{6})$|1"#)
        #expect(pattern.prefixMatch(of: "4601234") == nil)
        #expect(pattern.prefixMatch(of: "1460")?.text == "1")
    }
}
