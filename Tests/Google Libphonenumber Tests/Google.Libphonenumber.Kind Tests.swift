import Google_Libphonenumber
import Testing

@Suite struct `Google.Libphonenumber.Kind Tests` {

    @Test func `the kinds of a number are these, in the order they are tried`() {
        let kinds = [
            "premiumRate", "tollFree", "sharedCost", "voip", "personalNumber", "pager", "uan", "voicemail", "fixedLine", "mobile",
            "fixedLineOrMobile",
        ]
        #expect(Google.Libphonenumber.Kind.allCases.map(\.rawValue) == kinds)
    }
}
