import Google_Libphonenumber
import Testing

@Suite struct `Google.Libphonenumber.Number.Draft Tests` {

    typealias Number = Google.Libphonenumber.Number

    typealias Draft = Google.Libphonenumber.Number.Draft

    static func typing(_ text: String, from region: Google.Libphonenumber.Region?) -> [String] {
        var draft = Draft(from: region)
        return text.map { character in
            draft.append(String(character))
            return draft.text
        }
    }

    static func digits(_ text: String) -> String {
        text.filter { "+0123456789".contains($0) }
    }

    @Test func `each digit typed gives the text so far`() {
        #expect(
            Self.typing("0201234567", from: .nl) == [
                "0", "02", "020", "020 1", "020 12", "020 123", "020 123 4", "020 123 45", "020 123 456", "020 123 4567",
            ]
        )
    }

    @Test func `a plus sign or an international prefix finds the region by the country code`() {
        #expect(Self.typing("+31612345678", from: nil).last == "+31 6 12345678")
        #expect(Self.typing("+442070313000", from: .nl).last == "+44 20 7031 3000")
        #expect(Self.typing("00442070313000", from: .nl).last == "00 44 20 7031 3000")
        #expect(Self.typing("+1650", from: nil) == ["+", "+1", "+1 6", "+1 65", "+1 650"])
    }

    @Test func `the region a number goes to is found from its country code`() {
        func destination(_ text: String, from region: Google.Libphonenumber.Region?) -> Google.Libphonenumber.Region? {
            var draft = Draft(from: region)
            draft.append(text)
            return draft.destination?.region
        }
        #expect(destination("+4", from: .nl) == nil)
        #expect(destination("+44", from: .nl) == .gb)
        #expect(destination("0044 20", from: .nl) == .gb)
        #expect(destination("020", from: .nl) == .nl)
        #expect(destination("020", from: nil) == nil)
    }

    @Test func `a national prefix is kept or set apart as the plan says`() {
        #expect(Self.typing("0612345678", from: .nl).last == "06 12345678")
        #expect(Self.typing("612345678", from: .nl).last == "6 12345678")
        #expect(Self.typing("16502530000", from: .us).last == "1 (650) 253-0000")
        #expect(Self.typing("6502530000", from: .us).last == "(650) 253-0000")
    }

    @Test func `a digit taken away and text put in the middle keep the place of the cursor`() {
        var draft = Draft(from: .nl)
        draft.append("0201234567")
        #expect(draft.text == "020 123 4567")
        #expect(draft.cursor == 12)
        draft.removeBackward()
        #expect(draft.text == "020 123 456")
        #expect(draft.cursor == 11)
        draft.replace(8..<8, with: "9")
        #expect(draft.text == "020 123 9456")
        #expect(draft.cursor == 9)
        draft.replace(7..<8, with: "")
        #expect(draft.text == "020 129 456")
        #expect(draft.cursor == 6)
        draft.replace(0..<draft.text.count, with: "+31612345678")
        #expect(draft.text == "+31 6 12345678")
        #expect(draft.cursor == 14)
    }

    @Test func `signs between the digits are set anew`() {
        #expect(Self.typing("020-12.3/4", from: .nl).last == "020 123 4")
        #expect(Self.typing("020€", from: .nl).last == "020€")
    }

    @Test func `a country without formats has its number behind the code while it can exist`() {
        #expect(Self.typing("+2476288", from: nil) == ["+", "+2", "+24", "+247", "+247 6", "+247 62", "+247628", "+2476288"])
        #expect(Self.typing("+24762889", from: nil).last == "+247 62889")
    }

    @Test func `a character that is not shown is no digit`() {
        var draft = Draft(from: .nl)
        draft.append("020\u{AD}1234567")
        #expect(draft.text == "020 123 4567")
        draft.removeBackward()
        #expect(draft.text == "020 123 456")
        #expect(draft.cursor == 11)
    }

    @Test func `the cursor stays within the text where characters join`() {
        var draft = Draft(from: .nl)
        draft.append("ae")
        draft.append("\u{301}")
        #expect(draft.text == "ae\u{301}")
        #expect(draft.cursor == 2)
        draft.removeBackward()
        #expect(draft.text == "a")
        draft.append("\u{AD}")
        #expect(draft.cursor == 2)
        draft.append("1")
        #expect(draft.text == "a\u{AD}1")
        #expect(draft.cursor == 3)
    }

    @Test func `a range beyond the text is cut to it, and nothing is taken away before the start`() {
        var draft = Draft(from: .nl)
        draft.removeBackward()
        #expect(draft.text.isEmpty)
        draft.append("0612")
        draft.replace(-3..<(-1), with: "")
        #expect(draft.text == "06 12")
        #expect(draft.cursor == 0)
        draft.removeBackward()
        #expect(draft.text == "06 12")
        draft.replace(-3..<1, with: "")
        #expect(draft.typed == "612")
        draft.replace(9..<12, with: "3")
        #expect(draft.typed == "6123")
    }

    @Test func `text that fits no format is given back as it was typed`() {
        for text in ["hello", "020-123 ext. 4", "*31#", "31+", "0201234567890123", "+0612"] {
            var draft = Draft(from: .nl)
            draft.append(text)
            #expect(draft.text == text)
            #expect(draft.cursor == text.count)
        }
        var draft = Draft(from: .nl)
        draft.append("0201234567")
        draft.append("890123")
        #expect(draft.text == "0201234567890123")
    }

    @Test func `digits of other scripts are read as digits`() {
        #expect(Self.typing("٠٦١٢٣٤٥٦٧٨", from: .nl).last == "06 12345678")
        #expect(Self.typing("＋３１６１２３４５６７８", from: nil).last == "+31 6 12345678")
    }

    @Test(arguments: Google.Libphonenumber.Plan.all)
    func `each example, typed digit by digit, ends in the format of the whole number`(plan: Google.Libphonenumber.Plan) throws {
        for (kind, description) in plan.descriptions {
            let example = try #require(description.example, "\(kind)")
            let international = example.formatted(.international)
            #expect(Self.typing(Self.digits(international), from: plan.region).last == international, "\(kind)")
            guard plan.region != nil else { continue }
            let national = example.formatted(.national)
            #expect(Self.typing(Self.digits(national), from: plan.region).last == national, "\(kind)")
        }
    }
}
