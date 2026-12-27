import Google_Libphonenumber
import Testing

@Suite struct `Google.Libphonenumber.Plan.kind Tests` {

    @Test func `fixed line or mobile joins the lengths of both`() throws {
        let plan = Google.Libphonenumber.Region.nl.plan
        let both = try #require(plan.description(of: .fixedLineOrMobile))
        #expect(both.lengths == [9, 11])
        #expect(plan.example(of: .fixedLineOrMobile) == plan.example(of: .fixedLine))
        #expect(plan.example(of: .mobile)?.number.nationalSignificantNumber == "612345678")
        #expect(plan.description(of: .voicemail) == nil)
        #expect(plan.example(of: .voicemail) == nil)
    }

    @Test func `fixed line or mobile falls back on the one a plan has`() throws {
        let plan = try #require(Google.Libphonenumber.Plan.all.first { $0.descriptions[.fixedLine] == nil && $0.descriptions[.mobile] != nil })
        #expect(plan.description(of: .fixedLineOrMobile) == plan.description(of: .mobile))
    }
}
