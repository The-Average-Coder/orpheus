/// Finds somewhere to put a new card so that it lands in view and off the other cards.
public enum Placement {
    private static let gap = 16.0

    /// Looks row by row from the top left of `visible`. When there is no free space, the card goes in the
    /// middle, on top of whatever is there.
    public static func freeSpot(
        width: Double, height: Double, in visible: CanvasArea, avoiding taken: [CanvasArea]
    ) -> CanvasPoint {
        let right = visible.x + visible.width - gap - width
        let bottom = visible.y + visible.height - gap - height

        for y in stride(from: visible.y + gap, through: bottom, by: gap) {
            for x in stride(from: visible.x + gap, through: right, by: gap) {
                let spot = CanvasArea(x: x - gap, y: y - gap, width: width + gap * 2, height: height + gap * 2)
                if !taken.contains(where: spot.overlaps) { return CanvasPoint(x: x, y: y) }
            }
        }
        return CanvasPoint(
            x: max(0, visible.x + (visible.width - width) / 2),
            y: max(0, visible.y + (visible.height - height) / 2)
        )
    }
}
