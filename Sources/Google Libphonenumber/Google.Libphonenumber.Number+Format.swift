public import IETF_RFC_3966
import ITU_T_E_164

extension Google.Libphonenumber.Number {

    public func formatted(_ style: Style) -> String {
        guard style != .e164 else { return number.description }
        let plan = Google.Libphonenumber.Plan(number.country)
        let text = style == .national ? national(plan) : "+\(number.country) " + international(plan)
        return `extension`.map { text + (plan?.extensionPrefix ?? " ext. ") + $0 } ?? text
    }

    func national(_ plan: Google.Libphonenumber.Plan?) -> String {
        let digits = digits
        for format in plan?.formats ?? [] {
            if let text = format.apply(format.nationalTemplate, to: digits) { return text }
        }
        return number.nationalSignificantNumber
    }

    func international(_ plan: Google.Libphonenumber.Plan?) -> String {
        let digits = digits
        for format in plan?.formats ?? [] {
            if let template = format.international, let text = format.apply(template, to: digits) { return text }
        }
        return number.nationalSignificantNumber
    }

    public var uri: IETF.RFC.`3966`.URI {
        let groups = international(Google.Libphonenumber.Plan(number.country)).utf8
            .split { Google.Libphonenumber.Input.value($0) == nil }
            .map { String(Substring($0)) }
        let text = "+\(number.country)-" + groups.joined(separator: "-")
        do throws(IETF.RFC.`3966`.Error) {
            return try IETF.RFC.`3966`.URI(.global(IETF.RFC.`3966`.Number.Global(text)), extension: `extension`)
        } catch {
            preconditionFailure("A number of digits is a global number: \(error)")
        }
    }
}

extension Google.Libphonenumber.Number: CustomStringConvertible {

    public var description: String { formatted(.international) }
}
