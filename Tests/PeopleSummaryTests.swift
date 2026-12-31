// swiftc Solo/Services/PeopleSummary.swift Tests/PeopleSummaryTests.swift -o /tmp/people-tests && /tmp/people-tests
import Foundation

@main
struct PeopleSummaryTests {
    static func main() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Los_Angeles")!
        func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
            calendar.date(from: DateComponents(year: year, month: month, day: day))!
        }
        for (day, period) in [(date(2024, 2, 26), PeoplePeriod.year),
                              (date(2024, 2, 27), .month),
                              (date(2025, 2, 26), .month),
                              (date(2025, 3, 28), .year),
                              (date(2025, 3, 29), .month),
                              (date(2025, 12, 31), .year),
                              (date(2026, 1, 1), .year)] {
            precondition(PeoplePeriod.automatic(on: day, calendar: calendar) == period)
        }
        let jan = PeoplePeriod.month.periods(on: date(2026, 1, 31), calendar: calendar)
        precondition(jan[0].start == date(2026, 1, 1) && jan[1].start == date(2025, 12, 1))
        precondition(jan[1].end == jan[0].start && jan[0].end == date(2026, 2, 1))
        let years = PeoplePeriod.year.periods(on: date(2025, 12, 31), calendar: calendar)
        precondition(years[1].start == date(2024, 1, 1) && years[0].end == date(2026, 1, 1))

        var groups = FaceGroups()
        groups.addPhoto([[1, 0], [0, 1]])
        groups.addPhoto([[0, 1], [1, 0]])
        groups.addPhoto([FaceGroups.unit([10, 1])!])
        precondition(groups.count == 2)
        groups.addPhoto([[-1, 0]])
        precondition(groups.count == 3)
        groups.addPhoto([[1, 0], [1, 0]])
        precondition(groups.count == 4)
        precondition(FaceGroups.unit([0, 0]) == nil)
        let two = PeopleCount(photos: 1, people: 2)
        let none = PeopleCount(photos: 1, people: 0)
        precondition(two.difference(from: none) == 2)
        precondition(none.difference(from: two) == -2)
        precondition(two.difference(from: two) == 0)
        precondition(two.difference(from: PeopleCount()) == nil)
        precondition(PeopleCount(unreadable: 5).difference(from: two) == nil)
        precondition(PeopleCount(analysisFailed: 18).difference(from: two) == nil)
        precondition(PeopleCount(unreadable: 3, analysisFailed: 15).skipped == 18)
        print("Calendar, grouping and comparison tests passed")
    }
}
