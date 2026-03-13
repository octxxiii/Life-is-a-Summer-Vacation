import ActivityKit
import SwiftUI
import WidgetKit

struct LisvAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var stage: String
        var spriteKey: String
        var endTime: Date
    }

    var title: String
}

struct LiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: LisvAttributes.self) { context in
            VStack(alignment: .leading) {
                Text(context.attributes.title)
                Text(context.state.stage)
                Text(timerInterval: Date()...context.state.endTime)
            }
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.center) {
                    Text(context.state.stage)
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text(timerInterval: Date()...context.state.endTime)
            } minimal: {
                Text("L")
            }
        }
    }
}
