import Foundation

/// Ready-made starting points so a new user never faces an empty canvas.
public enum ProjectPresets {
    public static func starter(name: String = "My Shelf", skin: SkinID = .acrylic) -> DuoProject {
        let cover: [CanvasElement] = [
            CanvasElement(
                content: .calendar(CalendarContent(style: .classicWhite)),
                transform: ElementTransform(center: NormPoint(x: 0.28, y: 0.42), scale: 0.96, rotation: -0.04)
            ),
            CanvasElement(
                content: .cdDisc(CDContent(style: .holographic, label: "DUO MIX")),
                transform: ElementTransform(center: NormPoint(x: 0.72, y: 0.44), scale: 0.94, rotation: 0.05)
            ),
            CanvasElement(
                content: .note(NoteContent(
                    paper: .stickyNote,
                    fastener: .magnet,
                    text: "1. Coffee date\n2. Play music\n3. Stay happy"
                )),
                transform: ElementTransform(center: NormPoint(x: 0.33, y: 0.68), rotation: -0.06)
            ),
            CanvasElement(
                content: .sticker(StickerContent(stickerID: "couple.heart")),
                transform: ElementTransform(center: NormPoint(x: 0.72, y: 0.66), scale: 0.95, rotation: 0.12)
            ),
            CanvasElement(
                content: .sticker(StickerContent(stickerID: "pets.paw")),
                transform: ElementTransform(center: NormPoint(x: 0.68, y: 0.81), scale: 0.82, rotation: -0.16)
            ),
        ]
        return DuoProject(name: name, skin: skin, cover: cover)
    }
}
