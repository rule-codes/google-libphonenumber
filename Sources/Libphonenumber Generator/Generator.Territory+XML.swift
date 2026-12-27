#if Generator
    import W3C_XML

    extension Generator.Territory {

        static let kinds = [
            "premiumRate", "tollFree", "sharedCost", "voip", "personalNumber", "pager", "uan", "voicemail", "fixedLine", "mobile",
        ]

        init(_ element: W3C.XML.Element) throws(Generator.Error) {
            guard let identifier = element.attribute("id"), let country = element.attribute("countryCode") else {
                throw .missing("id or countryCode", territory: element.attribute("id") ?? "")
            }
            guard let general = element["generalDesc"]?["nationalNumberPattern"] else {
                throw .missing("generalDesc", territory: identifier)
            }
            let nationalPrefix = element.attribute("nationalPrefix")
            var fields: [(name: Swift.String, value: Swift.String?)] = [
                ("region", identifier == "001" ? nil : identifier.lowercased()),
                ("country", country),
                ("main", element.attribute("mainCountryForCode")),
                ("portable", element.attribute("mobileNumberPortableRegion")),
                ("leading", element.attribute("leadingDigits").map(Self.compact)),
                ("international", element.attribute("internationalPrefix").map(Self.compact)),
                ("preferred", element.attribute("preferredInternationalPrefix")),
                ("national", nationalPrefix),
                ("parsing", (element.attribute("nationalPrefixForParsing") ?? nationalPrefix).map(Self.compact)),
                ("transform", element.attribute("nationalPrefixTransformRule")),
                ("extension", element.attribute("preferredExtnPrefix").map { $0 + ";" }),
                ("general", Self.compact(general.textContent)),
            ]
            if let excluded = element["noInternationalDialling"] {
                fields.append(("domestic", try Self.description(excluded, territory: identifier)))
            }
            for kind in Self.kinds {
                if let description = element[kind] {
                    fields.append((kind, try Self.description(description, territory: identifier)))
                }
            }
            for format in element["availableFormats"]?.children("numberFormat") ?? [] {
                fields.append(("format", try Self.format(format, of: element, prefix: nationalPrefix ?? "", territory: identifier)))
            }
            self.identifier = identifier
            self.lines = fields.compactMap { field in field.value.map { field.name + "=" + $0 } }
        }

        static func compact(_ text: Swift.String) -> Swift.String {
            text.filter { !$0.isWhitespace }
        }

        static func description(_ element: W3C.XML.Element, territory: Swift.String) throws(Generator.Error) -> Swift.String {
            guard let lengths = element["possibleLengths"], let national = lengths.attribute("national"),
                let pattern = element["nationalNumberPattern"]
            else { throw .missing(element.name.local, territory: territory) }
            return [
                try self.lengths(national),
                try self.lengths(lengths.attribute("localOnly") ?? ""),
                element["exampleNumber"].map { compact($0.textContent) } ?? "",
                compact(pattern.textContent),
            ].joined(separator: ";")
        }

        static func lengths(_ text: Swift.String) throws(Generator.Error) -> Swift.String {
            var result: [Swift.String] = []
            for part in text.split(separator: ",") {
                let bounds = part.filter { $0 != "[" && $0 != "]" }.split(separator: "-").compactMap { Swift.Int($0) }
                guard let first = bounds.first, let last = bounds.last, bounds.count <= 2, first <= last else { throw .lengths(text) }
                result.append(contentsOf: (first...last).map { "\($0)" })
            }
            return result.joined(separator: ",")
        }

        static func format(
            _ element: W3C.XML.Element,
            of parent: W3C.XML.Element,
            prefix: Swift.String,
            territory: Swift.String
        ) throws(Generator.Error) -> Swift.String {
            guard let pattern = element.attribute("pattern"), let template = element["format"] else {
                throw .missing("format", territory: territory)
            }
            func inherited(_ name: Swift.String) -> Swift.String {
                (element.attribute(name) ?? parent.attribute(name) ?? "")
                    .split(separator: "$NP", omittingEmptySubsequences: false).joined(separator: prefix)
                    .split(separator: "$FG", omittingEmptySubsequences: false).joined(separator: "$1")
            }
            let fields = [
                compact(pattern),
                template.textContent,
                element["intlFormat"]?.textContent ?? "",
                inherited("nationalPrefixFormattingRule"),
                inherited("carrierCodeFormattingRule"),
                inherited("nationalPrefixOptionalWhenFormatting"),
            ]
            return (fields + element.children("leadingDigits").map { compact($0.textContent) }).joined(separator: ";")
        }
    }
#endif
