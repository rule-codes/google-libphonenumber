import Google_Libphonenumber
import Testing

@Suite struct `Google.Libphonenumber.Number+Format Tests` {

    typealias Number = Google.Libphonenumber.Number

    @Test(arguments: [
        ("+31201234567", "+31 20 123 4567", "020 123 4567", "tel:+31-20-123-4567"),
        ("+31612345678", "+31 6 12345678", "06 12345678", "tel:+31-6-12345678"),
        ("+16502530000", "+1 650-253-0000", "(650) 253-0000", "tel:+1-650-253-0000"),
        ("+442070313000", "+44 20 7031 3000", "020 7031 3000", "tel:+44-20-7031-3000"),
        ("+390236618300", "+39 02 3661 8300", "02 3661 8300", "tel:+39-02-3661-8300"),
        ("+5491187654321", "+54 9 11 8765-4321", "011 15-8765-4321", "tel:+54-9-11-8765-4321"),
        ("+80012345678", "+800 1234 5678", "1234 5678", "tel:+800-1234-5678"),
        ("+388123456", "+388 123456", "123456", "tel:+388-123456"),
    ])
    func `a number is written in each style`(e164: String, international: String, national: String, uri: String) throws {
        let number = Number(try ITU.T.E.`164`.Number(e164))
        #expect(number.formatted(.e164) == e164)
        #expect(number.formatted(.international) == international)
        #expect(number.formatted(.national) == national)
        #expect(number.uri.description == uri)
        #expect(number.description == international)
    }

    @Test func `an extension is written the way the region does`() throws {
        let dutch = try Number(ITU.T.E.`164`.Number("+31201234567"), extension: "12")
        #expect(dutch.formatted(.national) == "020 123 4567 ext. 12")
        #expect(dutch.formatted(.international) == "+31 20 123 4567 ext. 12")
        #expect(dutch.formatted(.e164) == "+31201234567")
        #expect(dutch.uri.description == "tel:+31-20-123-4567;ext=12")
        let british = try Number(ITU.T.E.`164`.Number("+442070313000"), extension: "12")
        #expect(british.formatted(.national) == "020 7031 3000 x12")
    }

    @Test(arguments: Google.Libphonenumber.Plan.all)
    func `each example is valid, of its kind, and read back from each style`(plan: Google.Libphonenumber.Plan) throws {
        #expect(!plan.descriptions.isEmpty)
        for (kind, description) in plan.descriptions {
            let example = try #require(description.example, "\(kind)")
            #expect(example.isValid)
            #expect(example.length(as: kind) == .possible)
            let regions = Google.Libphonenumber.Region.regions(of: plan.country)
            #expect(example.region.map(regions.contains) ?? regions.isEmpty)
            if plan.isMain || regions.count == 1 { #expect(example.region == plan.region) }
            let found = example.kind
            let isJoined = found == .fixedLineOrMobile && (kind == .fixedLine || kind == .mobile)
            #expect(found == kind || isJoined, "\(example)")
            for style in Number.Style.allCases where style != .national || plan.region != nil {
                let text = example.formatted(style)
                #expect(try Number(text, from: plan.region) == example, "\(text)")
            }
            #expect(try Number(example.uri) == example)
            #expect(try Number(example.uri.description, from: plan.region) == example)
        }
    }
}
