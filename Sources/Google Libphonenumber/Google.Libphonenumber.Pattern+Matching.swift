extension Google.Libphonenumber.Pattern {

    func match(_ digits: [UInt8], whole: Bool, isUnfinished: Bool = false) -> Bounds? {
        var pending = [State(instruction: 0, match: Bounds(end: 0, groups: Array(repeating: nil, count: groups)))]
        while var state = pending.popLast() {
            var isAlive = true
            while isAlive, state.instruction < program.count {
                switch program[state.instruction] {
                case .digit(let set):
                    if isUnfinished, state.match.end == digits.count { return state.match.closed(at: digits.count) }
                    isAlive = state.match.end < digits.count && set.contains(digits[state.match.end])
                    state.match.end += 1

                case .split(let distance):
                    var other = state
                    other.instruction += distance
                    pending.append(other)

                case .jump(let distance):
                    state.instruction += distance - 1

                case .open(let group):
                    state.match.groups[group] = state.match.end..<(isUnfinished ? Int.max : state.match.end)

                case .close(let group):
                    let start = state.match.groups[group]?.lowerBound ?? state.match.end
                    state.match.groups[group] = start..<state.match.end

                case .end:
                    isAlive = state.match.end == digits.count
                }
                state.instruction += 1
            }
            if isAlive, !whole || state.match.end == digits.count { return state.match }
        }
        return nil
    }
}
