import Google_Libphonenumber
import Testing

@Suite struct `Google.Libphonenumber.Release Tests` {

    @Test func `the version of the data is stated`() {
        #expect(Google.Libphonenumber.version.description == "9.0.46")
    }
}
