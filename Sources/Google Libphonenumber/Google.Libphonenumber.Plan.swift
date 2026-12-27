public import ITU_T_E_164

extension Google.Libphonenumber {

    public struct Plan: Sendable, Hashable {

        public let region: Google.Libphonenumber.Region?

        public let country: ITU.T.E.`164`.Country.Code

        public let isMain: Bool

        public let isPortable: Bool

        public let leadingDigits: Pattern?

        public let internationalPrefix: Pattern?

        public let preferredInternationalPrefix: String?

        public let nationalPrefix: String?

        public let nationalPrefixForParsing: Pattern?

        public let nationalPrefixTransform: String?

        public let extensionPrefix: String?

        public let general: Description

        public let domesticOnly: Description?

        public let descriptions: [Google.Libphonenumber.Kind: Description]

        public let formats: [Format]
    }
}

extension Google.Libphonenumber.Plan {

    public static let all: [Self] = table.map(Self.init(encoded:))

    static let byCountry: [ITU.T.E.`164`.Country.Code: [Self]] = {
        var result: [ITU.T.E.`164`.Country.Code: [Self]] = [:]
        for plan in all {
            if plan.isMain {
                result[plan.country, default: []].insert(plan, at: 0)
            } else {
                result[plan.country, default: []].append(plan)
            }
        }
        return result
    }()

    public init(_ region: Google.Libphonenumber.Region) {
        self = Self.all[region.row]
    }

    public init?(_ country: ITU.T.E.`164`.Country.Code) {
        guard let plan = Self.byCountry[country]?.first else { return nil }
        self = plan
    }

    var main: Self { Self.byCountry[country]?.first ?? self }

    public static func plans(of country: ITU.T.E.`164`.Country.Code) -> [Self] {
        byCountry[country] ?? []
    }
}
