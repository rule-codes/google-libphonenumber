public import IETF_RFC_3966
import ITU_T_E_164

extension Google.Libphonenumber.Number {

    public init(
        _ text: some StringProtocol,
        from region: Google.Libphonenumber.Region? = nil
    ) throws(Google.Libphonenumber.Number.Error) {
        guard text.utf8.count <= 1000 else { throw .tooLong }
        if text.prefix(4).lowercased() == "tel:" {
            let uri: IETF.RFC.`3966`.URI?
            do throws(IETF.RFC.`3966`.Error) {
                uri = try IETF.RFC.`3966`.URI(text)
            } catch {
                uri = nil
            }
            if let uri {
                try self.init(uri, from: region)
                return
            }
        }
        try self.init(Google.Libphonenumber.Input(text), from: region)
    }

    public init(
        _ uri: IETF.RFC.`3966`.URI,
        from region: Google.Libphonenumber.Region? = nil
    ) throws(Google.Libphonenumber.Number.Error) {
        var text = uri.number.description
        if case .local(let local) = uri.number, case .global(let context) = local.context { text = context + text }
        let parsed = try Self(Google.Libphonenumber.Input(text), from: region)
        guard let `extension` = uri.extension else {
            self = parsed
            return
        }
        let digits = `extension`.utf8.filter { Google.Libphonenumber.Input.value($0) != nil }
        try self.init(parsed.number, extension: String(decoding: digits, as: UTF8.self))
    }

    init(
        _ input: Google.Libphonenumber.Input,
        from region: Google.Libphonenumber.Region?
    ) throws(Google.Libphonenumber.Number.Error) {
        guard input.bytes.count <= 250 else { throw .tooLong }
        let candidate = input.candidate
        let split = candidate.split()
        let number = split?.number ?? candidate
        guard number.holdsThreeDigits || candidate.isViable else { throw .notNumber }
        let home = region.map(Google.Libphonenumber.Plan.init)
        guard home != nil || number.hasPlus else { throw .missingRegion }

        let (plan, dialled) = try Self.plan(of: number, from: home)
        guard dialled.count >= 2 else { throw .tooShort }
        let stripped = plan.withoutNationalPrefix(dialled)
        let isPossible = [.possible, .tooLong].contains(plan.general.length(stripped.count))
        let digits = isPossible ? stripped : dialled
        guard digits.count >= 2 else { throw .tooShort }
        let result: ITU.T.E164.Number
        do throws(ITU.T.E164.Number.Error) {
            result = try ITU.T.E164.Number(
                country: plan.country,
                nationalSignificantNumber: String(decoding: digits, as: UTF8.self)
            )
        } catch {
            if case .length = error { throw .tooLong }
            throw .number(error)
        }
        if let split {
            try self.init(result, extension: String(decoding: split.extension, as: UTF8.self))
        } else {
            self.init(result)
        }
    }

    static func plan(
        of number: Google.Libphonenumber.Input,
        from home: Google.Libphonenumber.Plan?
    ) throws(Google.Libphonenumber.Number.Error) -> (Google.Libphonenumber.Plan, [UInt8]) {
        let digits = number.normalized
        if number.hasPlus {
            guard digits.count > 2 else { throw .tooShortAfterInternationalPrefix }
            if let found = country(of: digits) { return found }
        }
        guard let home else { throw .countryCode }
        if let abroad = home.withoutInternationalPrefix(digits) {
            guard abroad.count > 2 else { throw .tooShortAfterInternationalPrefix }
            guard let found = country(of: abroad) else { throw .countryCode }
            return found
        }
        if let national = home.withoutCountryCode(digits) {
            return (Google.Libphonenumber.Plan(home.country) ?? home, national)
        }
        guard !number.hasPlus else { throw .countryCode }
        return (home, digits)
    }

    static func country(of digits: [UInt8]) -> (Google.Libphonenumber.Plan, [UInt8])? {
        var value: UInt16 = 0
        for (index, byte) in digits.prefix(3).enumerated() {
            guard let digit = Google.Libphonenumber.Input.value(byte), index > 0 || digit > 0 else { return nil }
            value = value * 10 + UInt16(digit)
            if let plan = ITU.T.E164.Country.Code(value).flatMap(Google.Libphonenumber.Plan.init) {
                return (plan, Array(digits[(index + 1)...]))
            }
        }
        return nil
    }
}

extension Google.Libphonenumber.Plan {

    func withoutCountryCode(_ digits: [UInt8]) -> [UInt8]? {
        let code = country.description.utf8
        guard digits.starts(with: code) else { return nil }
        let national = withoutNationalPrefix(Array(digits.dropFirst(code.count)))
        let isBetter =
            general.pattern.match(digits, whole: true) == nil && general.pattern.match(national, whole: true) != nil
        return isBetter || general.length(digits.count) == .tooLong ? national : nil
    }
}
