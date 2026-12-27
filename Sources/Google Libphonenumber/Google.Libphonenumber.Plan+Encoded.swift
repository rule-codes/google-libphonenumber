import ITU_T_E_164

extension Google.Libphonenumber.Plan {

    init(encoded text: String) {
        var fields: [Substring: Substring] = [:]
        var formats: [Format] = []
        for line in text.split(separator: "\n") {
            let name = line.prefix { $0 != "=" }
            let value = line.dropFirst(name.count).dropFirst()
            if name == "format" {
                formats.append(Format(encoded: value))
            } else {
                fields[name] = value
            }
        }
        guard let country = fields["country"].flatMap({ UInt16($0) }).flatMap(ITU.T.E.`164`.Country.Code.init),
            let general = fields["general"]
        else {
            preconditionFailure("The generated table holds a plan without a country code or a general pattern")
        }
        var descriptions: [Google.Libphonenumber.Kind: Description] = [:]
        for kind in Google.Libphonenumber.Kind.allCases {
            if let field = fields[kind.rawValue[...]] { descriptions[kind] = Description(encoded: field, country: country) }
        }
        self.region = fields["region"].flatMap { Google.Libphonenumber.Region(rawValue: String($0)) }
        self.country = country
        self.isMain = fields["main"] != nil
        self.isPortable = fields["portable"] != nil
        self.leadingDigits = fields["leading"].map(Google.Libphonenumber.Pattern.init(table:))
        self.internationalPrefix = fields["international"].map(Google.Libphonenumber.Pattern.init(table:))
        self.preferredInternationalPrefix = fields["preferred"].map(String.init)
        self.nationalPrefix = fields["national"].map(String.init)
        self.nationalPrefixForParsing = fields["parsing"].map(Google.Libphonenumber.Pattern.init(table:))
        self.nationalPrefixTransform = fields["transform"].map(String.init)
        self.extensionPrefix = fields["extension"].map { String($0.dropLast()) }
        self.domesticOnly = fields["domestic"].map { Description(encoded: $0, country: country) }
        let lengths = Set(descriptions.values.flatMap(\.lengths))
        self.general = Description(
            pattern: Google.Libphonenumber.Pattern(table: general),
            lengths: lengths.sorted(),
            localLengths: Set(descriptions.values.flatMap(\.localLengths)).subtracting(lengths).sorted(),
            example: nil
        )
        self.descriptions = descriptions
        self.formats = formats
    }
}

extension Google.Libphonenumber.Plan.Description {

    init(encoded text: Substring, country: ITU.T.E.`164`.Country.Code) {
        var fields = Google.Libphonenumber.Plan.Fields(text)
        self.lengths = fields.next().split(separator: ",").compactMap { Int($0) }
        self.localLengths = fields.next().split(separator: ",").compactMap { Int($0) }
        let example = fields.next()
        self.pattern = Google.Libphonenumber.Pattern(table: fields.next())
        do throws(ITU.T.E.`164`.Number.Error) {
            let number = try ITU.T.E.`164`.Number(country: country, nationalSignificantNumber: example)
            self.example = Google.Libphonenumber.Number(number)
        } catch {
            self.example = nil
        }
    }
}

extension Google.Libphonenumber.Plan.Format {

    init(encoded text: Substring) {
        var fields = Google.Libphonenumber.Plan.Fields(text)
        self.pattern = Google.Libphonenumber.Pattern(table: fields.next())
        self.national = String(fields.next())
        let international = fields.next()
        self.international = international.isEmpty ? national : international == "NA" ? nil : String(international)
        let nationalPrefixRule = fields.next()
        self.nationalPrefixRule = nationalPrefixRule.isEmpty ? nil : String(nationalPrefixRule)
        let carrierRule = fields.next()
        self.carrierRule = carrierRule.isEmpty ? nil : String(carrierRule)
        self.isNationalPrefixOptional = fields.next() == "true"
        self.leadingDigits = fields.rest.map(Google.Libphonenumber.Pattern.init(table:))
    }
}
