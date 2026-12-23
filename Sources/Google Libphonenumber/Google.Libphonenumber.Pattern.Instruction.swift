extension Google.Libphonenumber.Pattern {

    enum Instruction: Sendable, Hashable {

        case digit(Set)

        case split(Int)

        case jump(Int)

        case open(Int)

        case close(Int)

        case end
    }
}
