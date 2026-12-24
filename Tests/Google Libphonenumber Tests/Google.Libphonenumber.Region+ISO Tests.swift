import Google_Libphonenumber
import Testing

@Suite struct `Google.Libphonenumber.Region+ISO Tests` {

    typealias Region = Google.Libphonenumber.Region

    @Test func `a region is a territory of ISO 3166, Kosovo excepted`() {
        #expect(Region(ISO.`3166`.`1`.Alpha2.nl) == .nl)
        #expect(Region(ISO.`3166`.`1`.Alpha2.aq) == nil)
        #expect(Region(ISO.`3166`.`2`.Territory.exceptional(.ac)) == .ac)
        #expect(Region.nl.territory == .country(.nl))
        #expect(Region.ta.territory == .exceptional(.ta))
        #expect(Region.allCases.filter { $0.territory == nil } == [.xk])
    }

    @Test func `a country code has its regions`() throws {
        #expect(Region.regions(of: try #require(ITU.T.E.`164`.Country.Code(44))) == [.gb, .gg, .im, .je])
        #expect(Region.regions(of: try #require(ITU.T.E.`164`.Country.Code(31))) == [.nl])
        #expect(Region.regions(of: try #require(ITU.T.E.`164`.Country.Code(800))).isEmpty)
    }
}
