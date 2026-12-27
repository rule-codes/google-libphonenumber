#if Generator
    extension Generator {

        var files: [Generator.File] {
            let regions = territories.filter { $0.identifier != "001" }
            let rows = regions + territories.filter { $0.identifier == "001" }
            return [
                Generator.File(
                    name: "Google.Libphonenumber.Region.swift",
                    text: "extension Google.Libphonenumber {\n\n    public enum Region: String, Sendable, Hashable, CaseIterable {\n"
                        + regions.map { "\n        case \(Self.name($0))\n" }.joined()
                        + "    }\n}\n"
                ),
                Generator.File(
                    name: "Google.Libphonenumber.Region+row.swift",
                    text: "extension Google.Libphonenumber.Region {\n\n    var row: Int {\n        switch self {\n"
                        + regions.enumerated().map { "        case .\(Self.name($0.element)): \($0.offset)\n" }.joined(separator: "\n")
                        + "        }\n    }\n}\n"
                ),
                Generator.File(
                    name: "Google.Libphonenumber.Plan+Table.swift",
                    text: "extension Google.Libphonenumber.Plan {\n\n    static let table: [String] = [\n"
                        + rows.map(Self.literal).joined()
                        + "    ]\n}\n"
                ),
                Generator.File(
                    name: "Google.Libphonenumber+version.swift",
                    text: "extension Google.Libphonenumber {\n\n    public static let version = Release(major: \(release.major), minor: \(release.minor), patch: \(release.patch))\n}\n"
                ),
            ]
        }

        static func literal(_ territory: Generator.Territory) -> Swift.String {
            "        #\"\"\"\n" + territory.lines.map { "        \($0)\n" }.joined() + "        \"\"\"#,\n"
        }

        static func name(_ territory: Generator.Territory) -> Swift.String {
            let name = territory.identifier.lowercased()
            return ["as", "do", "in", "is"].contains(name) ? "`\(name)`" : name
        }
    }
#endif
