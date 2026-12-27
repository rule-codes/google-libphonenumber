import Google_Libphonenumber
import Testing

@Suite struct `Google.Libphonenumber.Plan Tests` {

    typealias Plan = Google.Libphonenumber.Plan

    typealias Region = Google.Libphonenumber.Region

    @Test func `each region has its own plan`() {
        #expect(Region.allCases.count == 245)
        #expect(Plan.all.count == 254)
        for region in Region.allCases {
            #expect(Plan(region).region == region)
        }
    }

    @Test func `the plan of the Netherlands holds what the data states`() throws {
        let plan = Region.nl.plan
        #expect(plan.country.value == 31)
        #expect(!plan.isMain)
        #expect(plan.isPortable)
        #expect(plan.internationalPrefix?.description == "00")
        #expect(plan.preferredInternationalPrefix == nil)
        #expect(plan.nationalPrefix == "0")
        #expect(plan.nationalPrefixForParsing?.description == "0")
        #expect(plan.nationalPrefixTransform == nil)
        #expect(plan.extensionPrefix == nil)
        #expect(plan.leadingDigits == nil)
        #expect(plan.domesticOnly?.lengths == [5, 6])
        let mobile = try #require(plan.descriptions[.mobile])
        #expect(mobile.lengths == [9, 11])
        #expect(mobile.localLengths.isEmpty)
        #expect(mobile.example?.number.nationalSignificantNumber == "612345678")
        #expect(mobile.pattern.matches("612345678"))
    }

    @Test func `a plan states its transform, prefixes and formats`() throws {
        let argentina = Region.ar.plan
        #expect(argentina.nationalPrefixTransform == "9$1")
        #expect(argentina.formats.contains { $0.international != nil && $0.international != $0.national })
        #expect(argentina.formats.contains { $0.international == nil })
        #expect(Region.au.plan.preferredInternationalPrefix == "0011")
        #expect(Region.gb.plan.extensionPrefix == " x")
        #expect(Region.uy.plan.extensionPrefix == " int. ")
        let brazil = try #require(Region.br.plan.formats.first { $0.carrierRule != nil })
        #expect(brazil.carrierRule?.contains("$CC") == true)
        #expect(Region.us.plan.formats.contains { $0.isNationalPrefixOptional })
        #expect(Region.nl.plan.formats.allSatisfy { !$0.isNationalPrefixOptional })
        #expect(Region.us.plan.formats.contains { $0.nationalPrefixRule != nil } == false)
        #expect(Region.ad.plan.domesticOnly?.pattern.matches("18001234") == true)
        #expect(Region.ad.plan.domesticOnly?.example == nil)
    }

    @Test func `the main region of a country code comes first`() throws {
        let one = try #require(ITU.T.E.`164`.Country.Code(1))
        let plans = Plan.plans(of: one)
        #expect(plans.count == 25)
        #expect(plans.first?.region == .us)
        #expect(Plan(one)?.region == .us)
        #expect(plans.dropFirst().allSatisfy { !$0.isMain })
    }

    @Test func `a code of no country has a plan without a region`() throws {
        let code = try #require(ITU.T.E.`164`.Country.Code(800))
        let plan = try #require(Plan(code))
        #expect(plan.region == nil)
        #expect(plan.descriptions[.tollFree]?.example?.number.description == "+80012345678")
        #expect(Plan.all.filter { $0.region == nil }.map(\.country.value).sorted() == [800, 808, 870, 878, 881, 882, 883, 888, 979])
    }

    @Test func `an assigned code without data has no plan`() throws {
        let code = try #require(ITU.T.E.`164`.Country.Code(388))
        #expect(Plan(code) == nil)
        #expect(Plan.plans(of: code).isEmpty)
    }
}
