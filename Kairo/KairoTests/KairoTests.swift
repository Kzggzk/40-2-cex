import XCTest
@testable import Kairo

final class KairoTests: XCTestCase {
    func testDoubleHoursWrapMidnight() {
        XCTAssertEqual(DoubleHour.at(hour: 23).key, "zi")
        XCTAssertEqual(DoubleHour.at(hour: 0).key, "zi")
        XCTAssertEqual(DoubleHour.at(hour: 7).key, "chen")
        XCTAssertEqual(DoubleHour.at(hour: 11).key, "wu")
        XCTAssertEqual(DoubleHour.at(hour: 21).key, "hai")
    }

    func testSolarTermsAreUniqueAndOrdered() {
        let terms = SolarTerm.all(in: 2026)
        XCTAssertEqual(terms.count, 24)
        XCTAssertEqual(Set(terms.map(\.key)).count, 24)
        XCTAssertEqual(terms.map(\.date), terms.map(\.date).sorted())
        let lichun = try XCTUnwrap(terms.first { $0.key == .lichun })
        XCTAssertEqual(Calendar.current.component(.month, from: lichun.date), 2)
    }

    func testCurrentSolarTermIsNotInTheFuture() {
        let day = Date(timeIntervalSince1970: 1_776_297_600) // 2026-04-15 UTC-ish
        let term = try XCTUnwrap(SolarTerm.current(on: day))
        XCTAssertLessThanOrEqual(term.date.startOfDay, day.startOfDay)
    }

    func testTideLoadIsBounded() {
        let day = Date.now.startOfDay
        XCTAssertEqual(TimeMath.tideLoad(events: [], on: day), 0, accuracy: 0.0001)

        let start = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: day) ?? day
        let event = KairoEvent(
            id: "t",
            title: "Deep work",
            notes: "",
            start: start,
            end: start.addingTimeInterval(4 * 3600),
            isAllDay: false,
            calendarTitle: "Test",
            hue: 0.1,
            source: .local
        )
        let load = TimeMath.tideLoad(events: [event], on: day)
        XCTAssertGreaterThan(load, 0)
        XCTAssertLessThanOrEqual(load, 1)
    }

    func testHourAngleRoundTrip() {
        let calendar = Calendar.current
        let day = calendar.date(from: DateComponents(year: 2026, month: 8, day: 15)) ?? Date.now
        let date = calendar.date(bySettingHour: 15, minute: 0, second: 0, of: day) ?? day
        let back = TimeMath.date(on: day, from: TimeMath.hourAngle(date))
        XCTAssertEqual(calendar.component(.hour, from: back), 15)
    }

    func testSeedGrowthStages() {
        let calendar = Calendar.current
        let far = calendar.date(byAdding: .day, value: 30, to: Date.now.startOfDay) ?? Date.now
        XCTAssertEqual(Seed(text: "later", bloomsOn: far).stage, .seed)

        let soon = calendar.date(byAdding: .day, value: 2, to: Date.now.startOfDay) ?? Date.now
        XCTAssertEqual(Seed(text: "soon", bloomsOn: soon).stage, .bud)

        XCTAssertEqual(Seed(text: "now", bloomsOn: Date.now.startOfDay).stage, .blooming)
        XCTAssertEqual(Seed(text: "done", bloomsOn: Date.now, isBloomed: true).stage, .bloomed)
    }

    func testDayWeatherStormFromOverload() {
        let day = Date.now.startOfDay
        let start = Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: day) ?? day
        let events = (0..<7).map { index in
            KairoEvent(
                id: "e\(index)",
                title: "Block \(index)",
                notes: "",
                start: start.addingTimeInterval(Double(index) * 3600),
                end: start.addingTimeInterval(Double(index) * 3600 + 3600),
                isAllDay: false,
                calendarTitle: "Test",
                hue: 0.2,
                source: .local
            )
        }
        XCTAssertEqual(DayWeather.measure(events: events, on: day).kind, .storm)
    }
}
