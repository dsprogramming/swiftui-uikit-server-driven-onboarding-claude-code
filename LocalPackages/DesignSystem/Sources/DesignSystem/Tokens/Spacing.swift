import CoreGraphics

/// Every distance the design names. Values are points on the 390-point reference frame and do not scale with the screen.
public enum Spacing {
    /// Margin between the screen edge and its content.
    public static let screenEdge: CGFloat = 24

    /// Between the Back control and the title, and between a top illustration and the title.
    public static let titleTop: CGFloat = 24

    /// Between the completion illustration, which already ends with empty space, and the title.
    public static let illustrationToTitle: CGFloat = 14

    /// The same distance on the summary, which has the most content to fit.
    public static let titleTopCompact: CGFloat = 18

    public static let titleToDescription: CGFloat = 8

    public static let descriptionToContent: CGFloat = 24

    /// The same distance on the screens that show an information card.
    public static let descriptionToContentCompact: CGFloat = 16

    /// Between two selection cards.
    public static let betweenCards: CGFloat = 14

    /// Between two information cards, and between a card and its note.
    public static let betweenSections: CGFloat = 12

    public static let betweenButtons: CGFloat = 12

    /// Between the content and the buttons that follow it beside a picture.
    public static let contentToButtonsBesidePicture: CGFloat = 24

    /// The least distance on both sides of the line that divides a split screen, which is where a phone folds.
    public static let besideFold: CGFloat = 36

    /// Between the scrolling content and the fixed buttons.
    public static let contentToButtons: CGFloat = 12

    /// Between the buttons and the bottom safe area, which adds up to 50 points above a home indicator.
    public static let buttonsToSafeArea: CGFloat = 16

    /// Between an illustration and the buttons under it.
    public static let illustrationToButtons: CGFloat = 24

    /// The least free space that keeps an illustration from touching the content above it.
    public static let illustrationClearance: CGFloat = 16

    /// Between an icon circle and its label on a card.
    public static let iconToLabel: CGFloat = 14

    /// The same distance in a compact row.
    public static let iconToLabelCompact: CGFloat = 12

    public static let cardLeading: CGFloat = 16

    public static let cardTrailing: CGFloat = 18

    /// Side padding of an information card.
    public static let infoCard: CGFloat = 16

    /// Side padding of the highlighted card.
    public static let highlightCard: CGFloat = 20

    /// Extra inset of a note, which aligns it with the rounded card above.
    public static let noteInset: CGFloat = 4

    /// Between a field label or caption and what it describes.
    public static let labelToField: CGFloat = 6

    /// Vertical padding that keeps rows clear of a card's rounded corners.
    public static let cardRowsVertical: CGFloat = 8
}
