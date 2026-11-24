import Foundation

/// Ready-made starting points so a new user never faces an empty canvas.
public enum ProjectPresets {
    public static func starter(name: String = "My Shelf", skin: SkinID = .creamWhite) -> DuoProject {
        let cover: [CanvasElement] = [
            CanvasElement(
                content: .note(NoteContent(paper: .stickyNote, fastener: .tape, text: "Hello, DuoShelf!")),
                transform: ElementTransform(center: NormPoint(x: 0.32, y: 0.62), rotation: -0.08)
            ),
            CanvasElement(
                content: .sticker(StickerContent(stickerID: "couple.heart")),
                transform: ElementTransform(center: NormPoint(x: 0.72, y: 0.55), rotation: 0.15)
            ),
            CanvasElement(
                content: .sticker(StickerContent(stickerID: "pets.paw")),
                transform: ElementTransform(center: NormPoint(x: 0.68, y: 0.78), scale: 0.8, rotation: -0.2)
            ),
        ]
        return DuoProject(name: name, skin: skin, cover: cover)
    }
}
