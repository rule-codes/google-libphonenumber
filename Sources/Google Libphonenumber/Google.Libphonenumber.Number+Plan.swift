import ITU_T_E_164

extension Google.Libphonenumber.Number {

    var digits: [UInt8] { Array(number.nationalSignificantNumber.utf8) }

    public var plan: Google.Libphonenumber.Plan? {
        let plans = Google.Libphonenumber.Plan.plans(of: number.country)
        guard plans.count > 1 else { return plans.first }
        let digits = digits
        return plans.first { plan in
            plan.leadingDigits.map { $0.match(digits, whole: false) != nil } ?? (plan.kind(digits) != nil)
        }
    }

    public var region: Google.Libphonenumber.Region? { plan?.region }

    public var kind: Google.Libphonenumber.Kind? { plan?.kind(digits) }

    public var isValid: Bool { kind != nil }

    public var length: Length {
        guard let plan = Google.Libphonenumber.Plan(number.country) else { return .invalid }
        return plan.general.length(digits.count)
    }

    public func length(as kind: Google.Libphonenumber.Kind) -> Length {
        guard let description = (plan ?? Google.Libphonenumber.Plan(number.country))?.description(of: kind) else { return .invalid }
        return description.length(digits.count)
    }

    public var isPossible: Bool { length == .possible || length == .localOnly }
}
