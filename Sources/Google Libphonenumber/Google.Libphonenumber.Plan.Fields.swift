extension Google.Libphonenumber.Plan {

    struct Fields {

        var rest: ArraySlice<Substring>

        init(_ text: Substring) {
            self.rest = ArraySlice(text.split(separator: ";", omittingEmptySubsequences: false))
        }
    }
}

extension Google.Libphonenumber.Plan.Fields {

    mutating func next() -> Substring {
        guard let field = rest.popFirst() else {
            preconditionFailure("The generated table holds a line with too few fields")
        }
        return field
    }
}
