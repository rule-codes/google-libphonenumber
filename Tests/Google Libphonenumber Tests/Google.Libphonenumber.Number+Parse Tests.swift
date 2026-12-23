import Google_Libphonenumber
import Testing

@Suite struct `Google.Libphonenumber.Number+Parse Tests` {

    typealias Number = Google.Libphonenumber.Number

    typealias Region = Google.Libphonenumber.Region

    @Test(arguments: [
        ("020 123 4567", Region.nl, "+31201234567"),
        ("+31 (0)20 123 4567", .us, "+31201234567"),
        ("0031 20 123 4567", .nl, "+31201234567"),
        ("31 20 123 4567", .nl, "+31201234567"),
        ("011 31 20 123 4567", .us, "+31201234567"),
        ("(650) 253-0000", .us, "+16502530000"),
        ("1-650-253-0000", .us, "+16502530000"),
        ("1 800 FLOWERS", .us, "+18003569377"),
        ("02 3661 8300", .it, "+390236618300"),
        ("011 15 8765-4321", .ar, "+5491187654321"),
        ("0 15 11 96123-4567", .br, "+5511961234567"),
        ("＋３１ ２０ １２３ ４５６７", .us, "+31201234567"),
        ("٠٢٠ ١٢٣ ٤٥٦٧", .nl, "+31201234567"),
        ("Tel: 020‑123‑4567.", .nl, "+31201234567"),
        ("020 123 4567 / x 020 765 4321", .nl, "+31201234567"),
        ("365 1234", .bs, "+12423651234"),
        ("+316 12345678", .nl, "+31612345678"),
    ])
    func `a typed number is read from the region it is dialled from`(text: String, region: Region, expected: String) throws {
        #expect(try Number(text, from: region).formatted(.e164) == expected)
    }

    @Test(arguments: [
        ("020 123 4567 ext. 42", "42"),
        ("020 123 4567 extension 42", "42"),
        ("020 123 4567 extensión 42", "42"),
        ("020 123 4567 EXT:42", "42"),
        ("020 123 4567 x42", "42"),
        ("020 123 4567 int 42", "42"),
        ("020 123 4567 anexo 42", "42"),
        ("020 123 4567 доб. 42", "42"),
        ("020 123 4567 #42", "42"),
        ("020 123 4567 ～ 42", "42"),
        ("020 123 4567,,42", "42"),
        ("020 123 4567, 42", "42"),
        ("020 123 4567; 42", "42"),
        ("020 123 4567 - 42#", "42"),
        ("020 123 4567;ext=0042", "0042"),
        ("020 123 4567 ext 12345678901234567890", "12345678901234567890"),
        ("020 123 4567", nil),
    ])
    func `an extension is read beside the number`(text: String, expected: String?) throws {
        let number = try Number(text, from: .nl)
        #expect(number.formatted(.e164) == "+31201234567")
        #expect(number.extension == expected)
    }

    @Test func `a tel URI is read, local or global`() throws {
        #expect(try Number("tel:+31-20-123-4567;ext=4-2").extension == "42")
        #expect(try Number("tel:20-123-4567;phone-context=+31").formatted(.e164) == "+31201234567")
        #expect(try Number("tel:020-123-4567;phone-context=example.com", from: .nl).formatted(.e164) == "+31201234567")
        #expect(try Number("tel:020-123-4567", from: .nl).formatted(.e164) == "+31201234567")
        #expect(throws: Number.Error.missingRegion) { try Number("tel:020-123-4567") }
        #expect(try Number(IETF.RFC.`3966`.URI("tel:+31-20-123-4567")).extension == nil)
    }

    @Test(arguments: [
        ("", Region?.some(.nl), Number.Error.notNumber),
        ("hello", .nl, .notNumber),
        ("1", .nl, .notNumber),
        ("020 123 4567", nil, .missingRegion),
        ("+", .nl, .notNumber),
        ("+210 3456 56789", nil, .countryCode),
        ("00 210 3456 56789", .nl, .countryCode),
        ("+0201234567", .nl, .countryCode),
        ("0031", .nl, .tooShortAfterInternationalPrefix),
        ("+491", nil, .tooShort),
        ("+31 1234567890123456789", nil, .tooLong),
        ("020 12Ж 4567", .nl, .notNumber),
        ("020 123 4567²", .nl, .notNumber),
        ("20 ext. 12", .nl, .notNumber),
    ])
    func `a text that is no number is refused with its reason`(text: String, region: Region?, error: Number.Error) {
        #expect(throws: error) { try Number(text, from: region) }
    }

    @Test func `a long text is refused before it is read`() {
        #expect(throws: Number.Error.tooLong) { try Number(String(repeating: "1", count: 251), from: .nl) }
        #expect(throws: Number.Error.tooLong) { try Number(String(repeating: "1", count: 1001), from: .nl) }
    }
}
