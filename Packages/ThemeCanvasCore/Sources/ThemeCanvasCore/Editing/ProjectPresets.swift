import Foundation

/// Ready-made starting points so a new user never faces an empty canvas.
public enum ProjectPresets {
    public static func starter(name: String = "My Shelf", skin: SkinID = .acrylic) -> DuoProject {
        let cover: [CanvasElement] = [
            CanvasElement(
                content: .calendar(CalendarContent(style: .classicWhite)),
                transform: ElementTransform(center: NormPoint(x: 0.28, y: 0.42), scale: 0.94, rotation: -0.04)
            ),
            CanvasElement(
                content: .cdDisc(CDContent(style: .holographic, label: "DUO MIX")),
                transform: ElementTransform(center: NormPoint(x: 0.72, y: 0.44), scale: 0.92, rotation: 0.05)
            ),
            CanvasElement(
                content: .note(NoteContent(
                    paper: .stickyNote,
                    fastener: .magnet,
                    text: "1. Coffee date\n2. Play music\n3. Stay happy"
                )),
                transform: ElementTransform(center: NormPoint(x: 0.33, y: 0.69), scale: 0.96, rotation: -0.05)
            ),
            CanvasElement(
                content: .sticker(StickerContent(stickerID: "couple.heart")),
                transform: ElementTransform(center: NormPoint(x: 0.73, y: 0.65), scale: 0.92, rotation: 0.11)
            ),
            CanvasElement(
                content: .sticker(StickerContent(stickerID: "desk.coffee")),
                transform: ElementTransform(center: NormPoint(x: 0.71, y: 0.81), scale: 0.86, rotation: -0.08)
            ),
            CanvasElement(
                content: .sticker(StickerContent(stickerID: "pets.paw")),
                transform: ElementTransform(center: NormPoint(x: 0.51, y: 0.84), scale: 0.68, rotation: 0.14)
            ),
        ]
        let insideDecor: [CanvasElement] = [
            CanvasElement(
                content: .note(NoteContent(
                    paper: .receipt,
                    fastener: .tape,
                    text: "MORNING LIST\n• Matcha latte\n• Sketchbook\n• Sunset walk"
                )),
                transform: ElementTransform(center: NormPoint(x: 0.25, y: 0.37), scale: 0.78, rotation: -0.04)
            ),
            CanvasElement(
                content: .sticker(StickerContent(stickerID: "desk.succulent")),
                transform: ElementTransform(center: NormPoint(x: 0.35, y: 0.70), scale: 0.76, rotation: 0.06)
            ),
            CanvasElement(
                content: .sticker(StickerContent(stickerID: "couple.cherries")),
                transform: ElementTransform(center: NormPoint(x: 0.19, y: 0.72), scale: 0.66, rotation: -0.10)
            ),
            CanvasElement(
                content: .note(NoteContent(
                    paper: .grid,
                    fastener: .tape,
                    text: "Weekend Plan:\nFilm roll + vinyl\nwith you ♡"
                )),
                transform: ElementTransform(center: NormPoint(x: 0.74, y: 0.66), scale: 0.78, rotation: 0.04)
            ),
            CanvasElement(
                content: .sticker(StickerContent(stickerID: "desk.coffee")),
                transform: ElementTransform(center: NormPoint(x: 0.65, y: 0.33), scale: 0.74, rotation: -0.06)
            ),
            CanvasElement(
                content: .sticker(StickerContent(stickerID: "pets.cat")),
                transform: ElementTransform(center: NormPoint(x: 0.82, y: 0.36), scale: 0.76, rotation: 0.07)
            ),
        ]
        return DuoProject(
            name: name,
            skin: skin,
            cover: cover,
            inside: InsideState(decorItems: insideDecor)
        )
    }
}
