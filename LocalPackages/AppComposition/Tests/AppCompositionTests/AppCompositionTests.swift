import AppComposition
import Testing

@Suite("Application composition")
struct AppCompositionTests {
    @Test("The real bundled graph loads a complete onboarding definition")
    func loadsDefinition() async {
        let definition = await AppComposition().makeLoadOnboarding()()

        #expect(definition.flow.steps.count == 6)
    }
}
