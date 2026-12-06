import SwiftUI
import WidgetKit

@main
struct DuoShelfWidgetBundle: WidgetBundle {
    var body: some Widget {
        StickyNoteWidget()
        StandByFrameWidget()
        if #available(iOS 18.0, *) {
            QuickNoteControlWidget()
            OpenShelfControlWidget()
        }
    }
}
