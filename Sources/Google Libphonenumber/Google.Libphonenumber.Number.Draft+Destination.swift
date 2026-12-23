extension Google.Libphonenumber.Number.Draft {

    public var destination: Google.Libphonenumber.Plan? {
        let bytes = Google.Libphonenumber.Input(typed).bytes
        let digits = bytes.filter { Google.Libphonenumber.Input.value($0) != nil }
        if bytes.first(where: { !Self.separators.contains($0) }) == UInt8(ascii: "+") {
            return Google.Libphonenumber.Number.country(of: digits)?.0
        }
        guard let region else { return nil }
        let home = Google.Libphonenumber.Plan(region)
        let abroad = home.withoutInternationalPrefix(digits).flatMap { Google.Libphonenumber.Number.country(of: $0) }
        return abroad?.0 ?? home
    }
}
