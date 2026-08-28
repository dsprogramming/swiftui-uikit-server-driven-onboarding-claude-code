@testable import CourierUI
import Testing

@Suite("Counted summary copy")
struct CountedNounTests {
    @Test(
        "A counted noun reads as a singular for exactly one and as a plural otherwise",
        arguments: [
            (0, "0 stops"),
            (1, "1 stop"),
            (2, "2 stops"),
            (48, "48 stops")
        ]
    )
    func usesTheSingularFormForOne(count: Int, expected: String) {
        #expect(count.counted(singular: "stop", plural: "stops") == expected)
    }
}
