import DesignSystem
import Testing

@Suite("Icons and illustrations")
struct AssetTests {
    @Test("Every icon has an asset, and every asset has an icon")
    func iconsMatchTheCatalog() throws {
        #expect(Set(Icon.allCases.map(\.rawValue)) == (try AssetCatalog.names(in: "Icons", type: "imageset")))
    }

    @Test("Every illustration has an asset, and every asset has an illustration")
    func illustrationsMatchTheCatalog() throws {
        let names = try AssetCatalog.names(in: "Illustrations", type: "imageset")
        #expect(Set(Illustration.allCases.map(\.rawValue)) == names)
    }

    @Test("Only edge-to-edge artwork grows with the screen")
    func artworkHeight() {
        #expect(Illustration.welcome.height(forWidth: 390) == 300)
        #expect(Illustration.welcome.height(forWidth: 780) == 600)
        #expect(Illustration.availability.height(forWidth: 780) == 190)
    }
}
