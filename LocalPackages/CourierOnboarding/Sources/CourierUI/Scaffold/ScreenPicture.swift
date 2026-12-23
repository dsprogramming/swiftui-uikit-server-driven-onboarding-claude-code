import DesignSystem

/// The one picture of a step, which is decoration in every arrangement.
///
/// A wide window always shows the scene. One column has less room, so each step says what it shows there.
struct ScreenPicture: Equatable {
    enum InColumn: Equatable {
        case none

        /// The scene, low, behind the title. For a step that has no illustration of its own.
        case sceneBehindTitle
        case illustration(Illustration, Placement)
    }

    enum Placement {
        /// Edge to edge at the very top. A lower scene replaces an illustration that does not fit whole.
        case underStatusBar

        /// At the top of the content, below the status bar. It may shrink a little.
        case aboveTitle

        /// Standing directly above the buttons.
        case aboveButtons

        /// In the middle of the space the content leaves free.
        case inFreeSpace
    }

    let scene: SceneSubject
    var inColumn = InColumn.none
}
