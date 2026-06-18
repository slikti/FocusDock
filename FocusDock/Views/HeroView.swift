import SwiftUI

struct HeroView: View {
    @EnvironmentObject private var model: FocusModel

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Сегодня")
                            .font(.title.weight(.semibold))
                        Text("Один фокус против распыления")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 8) {
                        if model.sessionMode == .rest {
                            ModePill(title: "Отдых", color: FocusTheme.restGreen, symbol: "leaf.fill")
                        } else {
                            ModePill(title: "Фокус", color: .green, symbol: "target")
                        }
                        Text("\(Int(model.dayProgress * 100))%")
                            .font(.system(size: 30, weight: .semibold))
                            .monospacedDigit()
                    }
                }

                GradientProgressBar(progress: model.dayProgress, height: 8, isRest: false)

                HStack(spacing: 10) {
                    StatChip(title: "Focus", value: "\(model.state.completedFocusBlocks)/5", symbol: "bolt.fill", color: .orange)
                    StatChip(title: "Rest", value: "\(model.state.completedRestBlocks)/3", symbol: "leaf.fill", color: FocusTheme.restGreen)
                    StatChip(title: "Switches", value: "\(model.state.contextSwitches)/3", symbol: "arrow.triangle.2.circlepath", color: model.state.contextSwitches >= 3 ? FocusTheme.warning : .secondary)
                    Spacer()
                }
            }
        }
    }
}

struct StatChip: View {
    var title: String
    var value: String
    var symbol: String
    var color: Color

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(color)
            VStack(alignment: .leading, spacing: 1) {
                Text(title.uppercased())
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.callout.weight(.semibold))
                    .monospacedDigit()
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
    }
}
