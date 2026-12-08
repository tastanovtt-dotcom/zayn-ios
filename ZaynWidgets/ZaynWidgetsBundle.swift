import SwiftUI
import WidgetKit

@main
struct ZaynWidgetsBundle: WidgetBundle {
    var body: some Widget {
        ChatWidget()
        NotesWidget()
        ZaynLiveActivity()
    }
}
