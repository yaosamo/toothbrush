import Foundation
import Testing
@testable import BrushWatch

struct SessionClockTests {
    let t0 = Date(timeIntervalSince1970: 1_000)

    @Test func countsOnlyWhileRunning() {
        var c = SessionClock(running: true, at: t0)
        #expect(c.elapsed(at: t0 + 30) == 30)
        c.pause(at: t0 + 30)
        #expect(c.elapsed(at: t0 + 90) == 30, "paused time must not count")
        c.resume(at: t0 + 90)
        #expect(c.elapsed(at: t0 + 100) == 40)
    }

    @Test func startsPausedUntilTheBrushTurnsOn() {
        var c = SessionClock(running: false, at: t0)
        #expect(!c.isRunning)
        #expect(c.elapsed(at: t0 + 50) == 0)
        c.resume(at: t0 + 50)
        #expect(c.elapsed(at: t0 + 60) == 10)
    }

    @Test func repeatedPauseOrResumeIsHarmless() {
        var c = SessionClock(running: true, at: t0)
        c.resume(at: t0 + 5)
        c.pause(at: t0 + 10)
        c.pause(at: t0 + 20)
        #expect(c.elapsed(at: t0 + 30) == 10)
    }
}
