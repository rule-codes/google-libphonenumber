extension Google.Libphonenumber.Pattern {

    func match(_ digits: [UInt8], whole: Bool, isUnfinished: Bool = false) -> Bounds? {
        var pending = [State(instruction: 0, match: Bounds(groups: Array(repeating: nil, count: groups)))]
        while var state = pending.popLast() {
            var isAlive = true
            while isAlive, state.instruction < program.count {
                switch program[state.instruction] {
                case .digit(let set):
                    if isUnfinished, state.match.end == digits.count { return state.match }
                    isAlive = state.match.end < digits.count && set.contains(digits[state.match.end])
                    state.match.end += 1

                case .split(let count):
                    var other = state
                    other.instruction &+= count &+ 1
                    pending.append(other)

                case .jump(let count):
                    state.instruction &+= count

                case .open(let group):
                    state.match.groups[group] = Group(start: state.match.end)

                case .close(let group):
                    if var open = state.match.groups[group] {
                        open.end = state.match.end
                        state.match.groups[group] = open
                    }

                case .end:
                    isAlive = state.match.end == digits.count
                }
                state.instruction &+= 1
            }
            if isAlive, !whole || state.match.end == digits.count { return state.match }
        }
        return nil
    }
}
