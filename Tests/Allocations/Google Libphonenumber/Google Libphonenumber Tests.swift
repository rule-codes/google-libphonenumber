#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Google_Libphonenumber
    import Testing

    extension Allocations {
        static let text = "612345678"

        static let digits: ITU.T.E.`164`.Number = {
            do throws(ITU.T.E.`164`.Number.Error) { return try ITU.T.E.`164`.Number("+31612345678") } catch { preconditionFailure("\(error)") }
        }()

        static let uri = IETF.RFC.`3966`.URI(digits)

        static let number = Google.Libphonenumber.Number(digits)

        static let pattern: Google.Libphonenumber.Pattern = {
            do throws(Google.Libphonenumber.Pattern.Error) { return try Google.Libphonenumber.Pattern(#"(\d)(\d{8})"#) } catch { preconditionFailure("\(error)") }
        }()

        static let match: Google.Libphonenumber.Pattern.Match = {
            guard let match = pattern.wholeMatch(of: text) else { preconditionFailure("the pattern holds the text") }
            return match
        }()

        @Test
        func `Google.Libphonenumber.Number.formatted(_:) by hand`() {
            let number = Self.number
            _ = Google.Libphonenumber.Plan(Self.digits.country)
            Self.record("Google.Libphonenumber.Number.formatted(_:)", expected: 21) {
                Benchmark.consume(number.formatted(.national))
            }
        }

        @Test
        func `Google.Libphonenumber.Number.uri by hand`() {
            let number = Self.number
            _ = Google.Libphonenumber.Plan(Self.digits.country)
            Self.record("Google.Libphonenumber.Number.uri", expected: 9) {
                Benchmark.consume(number.uri)
            }
        }

        @Test
        func `Google.Libphonenumber.Number.description by hand`() {
            let number = Self.number
            _ = Google.Libphonenumber.Plan(Self.digits.country)
            Self.record("Google.Libphonenumber.Number.description", expected: 3) {
                Benchmark.consume(number.description)
            }
        }

        @Test
        func `Google.Libphonenumber.Number.init(_: IETF.RFC.3966.URI, from: Google.Libphonenumber.Region?) by hand`() {
            _ = (Self.uri, Google.Libphonenumber.Plan(Self.digits.country))
            Self.record("Google.Libphonenumber.Number.init(_: IETF.RFC.`3966`.URI, from: Google.Libphonenumber.Region?)", expected: 5) {
                do throws(Google.Libphonenumber.Number.Error) { Benchmark.consume(try Google.Libphonenumber.Number(Self.uri)) } catch { Issue.record(error) }
            }
        }

        @Test
        func `Google.Libphonenumber.Number.plan by hand`() {
            let number = Self.number
            _ = Google.Libphonenumber.Plan(Self.digits.country)
            Self.record("Google.Libphonenumber.Number.plan", expected: 0) {
                Benchmark.consume(number.plan)
            }
        }

        @Test
        func `Google.Libphonenumber.Number.region by hand`() {
            let number = Self.number
            _ = Google.Libphonenumber.Plan(Self.digits.country)
            Self.record("Google.Libphonenumber.Number.region", expected: 0) {
                Benchmark.consume(number.region)
            }
        }

        @Test
        func `Google.Libphonenumber.Number.kind by hand`() {
            let number = Self.number
            _ = Google.Libphonenumber.Plan(Self.digits.country)
            Self.record("Google.Libphonenumber.Number.kind", expected: 2) {
                Benchmark.consume(number.kind)
            }
        }

        @Test
        func `Google.Libphonenumber.Number.isValid by hand`() {
            let number = Self.number
            _ = Google.Libphonenumber.Plan(Self.digits.country)
            Self.record("Google.Libphonenumber.Number.isValid", expected: 2) {
                Benchmark.consume(number.isValid)
            }
        }

        @Test
        func `Google.Libphonenumber.Number.length by hand`() {
            let number = Self.number
            _ = Google.Libphonenumber.Plan(Self.digits.country)
            Self.record("Google.Libphonenumber.Number.length", expected: 1) {
                Benchmark.consume(number.length)
            }
        }

        @Test
        func `Google.Libphonenumber.Number.length(as:) by hand`() {
            let number = Self.number
            _ = Google.Libphonenumber.Plan(Self.digits.country)
            Self.record("Google.Libphonenumber.Number.length(as:)", expected: 1) {
                Benchmark.consume(number.length(as: .mobile))
            }
        }

        @Test
        func `Google.Libphonenumber.Number.isPossible by hand`() {
            let number = Self.number
            _ = Google.Libphonenumber.Plan(Self.digits.country)
            Self.record("Google.Libphonenumber.Number.isPossible", expected: 1) {
                Benchmark.consume(number.isPossible)
            }
        }

        @Test
        func `Google.Libphonenumber.Number.init(_:) by hand`() {
            Self.record("Google.Libphonenumber.Number.init(_:)", expected: 0) {
                Benchmark.consume(Google.Libphonenumber.Number(Self.digits))
            }
        }

        @Test
        func `Google.Libphonenumber.Number.init(_:extension:) by hand`() {
            _ = (Self.uri, Google.Libphonenumber.Plan(Self.digits.country))
            Self.record("Google.Libphonenumber.Number.init(_:extension:)", expected: 0) {
                do throws(Google.Libphonenumber.Number.Error) { Benchmark.consume(try Google.Libphonenumber.Number(Self.digits, extension: "42")) } catch { Issue.record(error) }
            }
        }

        @Test
        func `Google.Libphonenumber.Pattern.Match.text by hand`() {
            let match = Self.match
            Self.record("Google.Libphonenumber.Pattern.Match.text", expected: 0) {
                Benchmark.consume(match.text)
            }
        }

        @Test
        func `Google.Libphonenumber.Pattern.Match.groups by hand`() {
            let match = Self.match
            Self.record("Google.Libphonenumber.Pattern.Match.groups", expected: 1) {
                Benchmark.consume(match.groups)
            }
        }

        @Test
        func `Google.Libphonenumber.Pattern.Match.filled(_:) by hand`() {
            let match = Self.match
            Self.record("Google.Libphonenumber.Pattern.Match.filled(_:)", expected: 1) {
                Benchmark.consume(match.filled("0$1 $2"))
            }
        }

        @Test
        func `Google.Libphonenumber.Pattern.wholeMatch(of:) by hand`() {
            let pattern = Self.pattern
            Self.record("Google.Libphonenumber.Pattern.wholeMatch(of:)", expected: 2) {
                Benchmark.consume(pattern.wholeMatch(of: Self.text))
            }
        }

        @Test
        func `Google.Libphonenumber.Pattern.prefixMatch(of:) by hand`() {
            let pattern = Self.pattern
            Self.record("Google.Libphonenumber.Pattern.prefixMatch(of:)", expected: 2) {
                Benchmark.consume(pattern.prefixMatch(of: Self.text))
            }
        }

        @Test
        func `Google.Libphonenumber.Pattern.matches(_:) by hand`() {
            let pattern = Self.pattern
            Self.record("Google.Libphonenumber.Pattern.matches(_:)", expected: 2) {
                Benchmark.consume(pattern.matches(Self.text))
            }
        }

        @Test
        func `Google.Libphonenumber.Pattern.starts(_:) by hand`() {
            let pattern = Self.pattern
            Self.record("Google.Libphonenumber.Pattern.starts(_:)", expected: 2) {
                Benchmark.consume(pattern.starts(Self.text))
            }
        }

        @Test
        func `Google.Libphonenumber.Plan.init(_: ITU.T.E.164.Country.Code) by hand`() {
            _ = Self.digits.country
            _ = Google.Libphonenumber.Plan(Self.digits.country)
            Self.record("Google.Libphonenumber.Plan.init(_: ITU.T.E.`164`.Country.Code)", expected: 0) {
                Benchmark.consume(Google.Libphonenumber.Plan(Self.digits.country))
            }
        }

        @Test
        func `Google.Libphonenumber.Plan.plans(of:) by hand`() {
            _ = Self.digits.country
            _ = Google.Libphonenumber.Plan(Self.digits.country)
            Self.record("Google.Libphonenumber.Plan.plans(of:)", expected: 0) {
                Benchmark.consume(Google.Libphonenumber.Plan.plans(of: Self.digits.country))
            }
        }

        @Test
        func `Google.Libphonenumber.Region.regions(of:) by hand`() {
            _ = Self.digits.country
            _ = Google.Libphonenumber.Plan(Self.digits.country)
            Self.record("Google.Libphonenumber.Region.regions(of:)", expected: 1) {
                Benchmark.consume(Google.Libphonenumber.Region.regions(of: Self.digits.country))
            }
        }

        @Test
        func `Google.Libphonenumber.Release.description by hand`() {
            Self.record("Google.Libphonenumber.Release.description", expected: 0) {
                Benchmark.consume(Google.Libphonenumber.version.description)
            }
        }
    }
#endif
