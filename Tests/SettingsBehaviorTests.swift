import Foundation

struct TestFailure: Error, CustomStringConvertible {
    let description: String
}

func expect(_ condition: Bool, _ message: String) throws {
    if !condition {
        throw TestFailure(description: message)
    }
}

func expectEqual<T: Equatable>(_ actual: T, _ expected: T, _ message: String) throws {
    if actual != expected {
        throw TestFailure(description: "\(message): expected \(expected), got \(actual)")
    }
}

func expectClose(_ actual: Double, _ expected: Double, _ message: String, tolerance: Double = 0.001) throws {
    if abs(actual - expected) > tolerance {
        throw TestFailure(description: "\(message): expected \(expected), got \(actual)")
    }
}

func isolatedDefaults() -> UserDefaults {
    let suiteName = "is.pjh.so-break.tests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suiteName)!
    defaults.removePersistentDomain(forName: suiteName)
    return defaults
}

@main
struct SettingsBehaviorTestRunner {
    static func main() {
        let tests: [(String, () throws -> Void)] = [
            ("defaults match release timing", testDefaults),
            ("settings persist and reload", testPersistence),
            ("reset restores defaults", testReset),
            ("amber lead clamps below work duration", testAmberLeadClamp),
            ("corrupted numeric defaults are sanitised", testCorruptedDefaults),
        ]

        var passed = 0
        var failures: [String] = []

        for (name, test) in tests {
            do {
                try test()
                passed += 1
            } catch {
                failures.append("\(name): \(error)")
            }
        }

        print("")
        print("Settings behaviour test results")
        print("===============================")
        print("\(tests.count) tests, \(passed) passed, \(failures.count) failed")

        if failures.isEmpty {
            print("All settings behaviour tests passed!")
            exit(0)
        }

        print("")
        print("Failures:")
        for failure in failures {
            print("  FAIL \(failure)")
        }
        exit(1)
    }

    static func testDefaults() throws {
        let settings = AppSettings(defaults: isolatedDefaults())
        try expectClose(settings.workDuration, 3600, "Default work duration")
        try expectClose(settings.amberLeadTime, 300, "Default amber lead")
        try expectClose(settings.snoozeDuration, 600, "Default first snooze")
        try expectClose(settings.shortSnoozeDuration, 300, "Default second snooze")
        try expectClose(settings.persistentSnoozeDuration, 120, "Default later snooze")
        try expectEqual(settings.mediaDeferralEnabled, true, "Media deferral default")
        try expectEqual(settings.soundEnabled, true, "Sound default")
    }

    static func testPersistence() throws {
        let defaults = isolatedDefaults()
        let settings = AppSettings(defaults: defaults)
        settings.workDurationMinutes = 35
        settings.firstSnoozeMinutes = 12
        settings.soundEnabled = false

        let reloaded = AppSettings(defaults: defaults)
        try expectClose(reloaded.workDuration, 2100, "Persisted work duration")
        try expectClose(reloaded.snoozeDuration, 720, "Persisted snooze duration")
        try expectEqual(reloaded.soundEnabled, false, "Persisted sound setting")
    }

    static func testReset() throws {
        let settings = AppSettings(defaults: isolatedDefaults())
        settings.workDurationMinutes = 25
        settings.mediaDeferralEnabled = false
        settings.soundEnabled = false
        settings.resetToDefaults()

        try expectClose(settings.workDuration, 3600, "Reset work duration")
        try expectEqual(settings.mediaDeferralEnabled, true, "Reset media deferral")
        try expectEqual(settings.soundEnabled, true, "Reset sound")
    }

    static func testAmberLeadClamp() throws {
        let settings = AppSettings(defaults: isolatedDefaults())
        settings.workDurationMinutes = 10
        settings.amberLeadMinutes = 30

        try expectClose(settings.workDuration, 600, "Short work duration")
        try expectClose(settings.amberLeadTime, 599, "Amber lead clamps below work duration")
    }

    static func testCorruptedDefaults() throws {
        let defaults = isolatedDefaults()
        defaults.set(Double.nan, forKey: "settings.workDurationMinutes")
        defaults.set(Double.infinity, forKey: "settings.shortPomodoroMinutes")
        defaults.set(-10, forKey: "settings.firstSnoozeMinutes")
        defaults.set(999, forKey: "settings.mediaHoldoffMinutes")

        let settings = AppSettings(defaults: defaults)
        try expectClose(settings.workDuration, 3600, "NaN work duration falls back")
        try expectEqual(settings.shortPomodoroMinutesInt, 25, "Infinite pomodoro falls back")
        try expectClose(settings.snoozeDuration, 60, "Negative snooze clamps to lower bound")
        try expectClose(settings.mediaHoldoffReleaseDelay, 900, "Huge media holdoff clamps to upper bound")
        try expect(settings.shortPomodoroMinutesInt > 0, "Pomodoro minutes remain positive")
    }
}
