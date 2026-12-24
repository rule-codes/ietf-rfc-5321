import IETF_RFC_5321
import Testing

@Suite
struct `IETF.RFC.5321.Retry Tests` {

    @Test
    func `the retry times are those of section 4.5.4.1`() {
        #expect(IETF.RFC.`5321`.Retry.interval.duration >= .seconds(30 * 60))
        #expect(IETF.RFC.`5321`.Retry.giveUp.duration >= .seconds(4 * 24 * 60 * 60))
        #expect(IETF.RFC.`5321`.Retry.allCases.map(\.duration.components.seconds) == [1_800, 432_000])
    }
}
