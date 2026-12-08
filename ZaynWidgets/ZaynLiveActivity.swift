import ActivityKit
import SwiftUI
import WidgetKit

/// Dynamic Island и экран блокировки, пока Zayn отвечает.
struct ZaynLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ZaynActivityAttributes.self) { context in
            LockScreenView(context: context)
                .activityBackgroundTint(Color.black.opacity(0.85))
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Mascot(size: 34, thinking: context.state.phase == .thinking)
                        .padding(.leading, 6)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    PhaseLabel(phase: context.state.phase)
                        .padding(.trailing, 6)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.attributes.question)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(context.state.text)
                        .font(.callout)
                        .foregroundStyle(.white)
                        .lineLimit(3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 6)
                }
            } compactLeading: {
                Mascot(size: 18, thinking: context.state.phase == .thinking)
            } compactTrailing: {
                Image(systemName: context.state.phase.symbol)
                    .foregroundStyle(context.state.phase.color)
            } minimal: {
                Mascot(size: 16, thinking: context.state.phase == .thinking)
            }
            .widgetURL(URL(string: "zayn://chat"))
            .keylineTint(Palette.koi)
        }
    }
}

struct PhaseLabel: View {
    let phase: ZaynPhase

    var body: some View {
        Label(phase.title, systemImage: phase.symbol)
            .font(.caption.weight(.semibold))
            .foregroundStyle(phase.color)
            .lineLimit(1)
    }
}

struct LockScreenView: View {
    let context: ActivityViewContext<ZaynActivityAttributes>

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Mascot(size: 38, thinking: context.state.phase == .thinking)
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(context.attributes.question)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.7))
                        .lineLimit(1)
                    Spacer()
                    PhaseLabel(phase: context.state.phase)
                }
                Text(context.state.text)
                    .font(.callout)
                    .foregroundStyle(.white)
                    .lineLimit(4)
            }
        }
        .padding(14)
    }
}
