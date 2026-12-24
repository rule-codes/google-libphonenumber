import ITU_T_E_164

extension Google.Libphonenumber.Plan {

    init(encoded text: String) {
        var fields: [Substring: Substring] = [:]
        var formats: [Format] = []
        for line in text.split(separator: "\n") {
            let parts = line.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
            if parts[0] == "format" {
                formats.append(Format(encoded: parts[1]))
            } else {
                fields[parts[0]] = parts[1]
            }
        }
        guard let country = fields["country"].flatMap({ UInt16($0) }).flatMap(ITU.T.E.`164`.Country.Code.init) else {
            preconditionFailure("The generated table holds a plan without a country code")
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
            pattern: Google.Libphonenumber.Pattern(table: fields["general"] ?? ""),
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
        let parts = text.split(separator: ";", omittingEmptySubsequences: false)
        self.lengths = parts[0].split(separator: ",").compactMap { Int($0) }
        self.localLengths = parts[1].split(separator: ",").compactMap { Int($0) }
        self.pattern = Google.Libphonenumber.Pattern(table: parts[3])
        do throws(ITU.T.E.`164`.Number.Error) {
            let number = try ITU.T.E.`164`.Number(country: country, nationalSignificantNumber: parts[2])
            self.example = Google.Libphonenumber.Number(number)
        } catch {
            self.example = nil
        }
    }
}

extension Google.Libphonenumber.Plan.Format {

    init(encoded text: Substring) {
        let parts = text.split(separator: ";", omittingEmptySubsequences: false)
        self.pattern = Google.Libphonenumber.Pattern(table: parts[0])
        self.national = String(parts[1])
        self.international = parts[2].isEmpty ? national : parts[2] == "NA" ? nil : String(parts[2])
        self.nationalPrefixRule = parts[3].isEmpty ? nil : String(parts[3])
        self.carrierRule = parts[4].isEmpty ? nil : String(parts[4])
        self.isNationalPrefixOptional = parts[5] == "true"
        self.leadingDigits = parts[6...].map(Google.Libphonenumber.Pattern.init(table:))
    }
}
