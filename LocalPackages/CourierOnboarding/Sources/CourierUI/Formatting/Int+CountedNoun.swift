extension Int {
    /// Joins the count to an English noun, choosing the singular form for exactly one.
    /// Configuration drives every counted value on the summary screen, so a count of one is reachable even though the bundled configuration never produces it.
    /// This is a copy rule rather than a localization mechanism; String Catalog localization stays deferred under TD3.
    func counted(singular: String, plural: String) -> String {
        "\(self) \(self == 1 ? singular : plural)"
    }
}
