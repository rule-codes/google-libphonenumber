extension Google.Libphonenumber {

    public enum Kind: String, Sendable, Hashable, CaseIterable {

        case premiumRate

        case tollFree

        case sharedCost

        case voip

        case personalNumber

        case pager

        case uan

        case voicemail

        case fixedLine

        case mobile

        case fixedLineOrMobile
    }
}
