extension Google.Libphonenumber.Number.Draft {

    static let separators = " \t-().[]/~".utf8

    static func shape(_ typed: String, from region: Google.Libphonenumber.Region?) -> String? {
        var digits: [UInt8] = []
        var hasPlus = false
        for byte in Google.Libphonenumber.Input(typed).bytes {
            if Google.Libphonenumber.Input.value(byte) != nil {
                digits.append(byte)
            } else if byte == UInt8(ascii: "+"), digits.isEmpty, !hasPlus {
                hasPlus = true
            } else if !separators.contains(byte) {
                return nil
            }
        }
        if hasPlus { return international(digits).map { "+" + $0 } }
        guard let region, !digits.isEmpty else { return nil }
        let home = Google.Libphonenumber.Plan(region)
        if let abroad = home.withoutInternationalPrefix(digits), let rest = international(abroad), !rest.isEmpty {
            return String(decoding: digits.dropLast(abroad.count), as: UTF8.self) + " " + rest
        }
        return national(digits, from: home)
    }

    static func international(_ digits: [UInt8]) -> String? {
        guard let (plan, rest) = Google.Libphonenumber.Number.country(of: digits) else { return nil }
        let code = plan.country.description
        guard !rest.isEmpty else { return code }
        if let text = grouped(rest, by: plan, template: { $0.international }) { return code + " " + text }
        guard rest.count < 3 || plan.general.length(rest.count) == .possible else { return nil }
        return code + " " + String(decoding: rest, as: UTF8.self)
    }

    static func national(_ digits: [UInt8], from home: Google.Libphonenumber.Plan) -> String? {
        if let text = finished(digits, from: home.region) { return text }
        let main = Google.Libphonenumber.Plan(home.country) ?? home
        if let lead = home.nationalPrefix, digits.count > lead.utf8.count, digits.starts(with: lead.utf8) {
            let rest = Array(digits.dropFirst(lead.utf8.count))
            for isFinished in [true, false] {
                for format in main.formats {
                    let isInRule = format.nationalPrefixRule?.replacing("$1", with: "").contains(lead) ?? false
                    let template = isInRule ? format.nationalTemplate : format.national
                    guard let text = format.fill(template, with: rest, isFinished: isFinished) else { continue }
                    let result = isInRule ? text : lead + " " + text
                    if holds(result, digits) { return result }
                }
            }
        }
        return grouped(digits, by: main) { format in
            format.nationalPrefixRule.map { $0.hasPrefix("$1") || $0.hasPrefix("($1") } ?? false
                ? format.nationalTemplate : format.national
        }
    }

    static func finished(_ digits: [UInt8], from region: Google.Libphonenumber.Region?) -> String? {
        let number: Google.Libphonenumber.Number
        do throws(Google.Libphonenumber.Number.Error) {
            number = try Google.Libphonenumber.Number(String(decoding: digits, as: UTF8.self), from: region)
        } catch {
            return nil
        }
        let text = number.formatted(.national)
        return text != number.number.nationalSignificantNumber && holds(text, digits) ? text : nil
    }

    static func grouped(
        _ digits: [UInt8],
        by plan: Google.Libphonenumber.Plan,
        template: (Google.Libphonenumber.Plan.Format) -> String?
    ) -> String? {
        for isFinished in [true, false] {
            if !isFinished, Google.Libphonenumber.Plan.plans(of: plan.country).contains(where: { $0.kind(digits) != nil }) {
                return nil
            }
            for format in plan.formats {
                guard let template = template(format),
                    let text = format.fill(template, with: digits, isFinished: isFinished),
                    holds(text, digits)
                else { continue }
                return text
            }
        }
        return nil
    }

    static func holds(_ text: String, _ digits: [UInt8]) -> Bool {
        text.utf8.filter { Google.Libphonenumber.Input.value($0) != nil } == digits
    }
}

extension Google.Libphonenumber.Plan.Format {

    func fill(_ template: String, with digits: [UInt8], isFinished: Bool) -> String? {
        if isFinished { return apply(template, to: digits) }
        guard digits.count >= 3 else { return nil }
        if let last = leadingDigits.last, last.match(digits, whole: false, isUnfinished: true) == nil { return nil }
        return pattern.match(digits, whole: true, isUnfinished: true)
            .map { String(decoding: $0.opening(template, over: digits), as: UTF8.self) }
    }
}
