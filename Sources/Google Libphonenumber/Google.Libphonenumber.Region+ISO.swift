public import ISO_3166
public import ITU_T_E_164

extension Google.Libphonenumber.Region {

    public init?(_ country: ISO.`3166`.Alpha2) {
        self.init(rawValue: country.value)
    }

    public init?(_ territory: ISO.`3166`.Territory) {
        self.init(rawValue: territory.value)
    }

    public var territory: ISO.`3166`.Territory? {
        do throws(ISO.`3166`.Territory.Error) {
            return try ISO.`3166`.Territory(rawValue)
        } catch {
            return nil
        }
    }
}

extension Google.Libphonenumber.Region {

    public var plan: Google.Libphonenumber.Plan { Google.Libphonenumber.Plan(self) }

    public static func regions(of country: ITU.T.E164.Country.Code) -> [Self] {
        Google.Libphonenumber.Plan.plans(of: country).compactMap(\.region)
    }
}
