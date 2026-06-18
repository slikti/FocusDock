import SwiftUI

struct MenuBarLabelView: View {
    @EnvironmentObject private var model: FocusModel

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: model.sessionMode == .rest ? "leaf.fill" : "target")
            Text("\(Int(model.dayProgress * 100))%")
                .monospacedDigit()
        }
    }
}

struct MenuBarPanelView: View {
    @EnvironmentObject private var model: FocusModel
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(model.currentProject?.name ?? "Нет активного проекта")
                        .font(.headline)
                    Text(model.sessionMode == .rest ? "Зелёный отдых" : "Фокус дня")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("\(Int(model.dayProgress * 100))%")
                    .font(.title2.weight(.semibold))
                    .monospacedDigit()
            }

            GradientProgressBar(progress: model.dayProgress, height: 6, isRest: false)

            // Current task / timer
            HStack(spacing: 8) {
                Image(systemName: model.currentTask != nil ? "circle" : "target")
                    .foregroundStyle(.secondary)
                Text(model.currentTask?.title ?? "Одна главная задача. Не 14 проектов сразу.")
                    .font(.callout)
                    .lineLimit(2)
                Spacer()
                if model.state.session != nil {
                    Text(model.formattedTime(model.sessionRemaining))
                        .font(.callout.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(model.sessionMode == .rest ? FocusTheme.restGreen : .primary)
                }
            }
            .padding(8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 8, style: .continuous))

            // Primary actions
            HStack(spacing: 8) {
                Button {
                    model.startWork(on: model.plannedOrActiveTasks.first)
                } label: {
                    Label("Фокус", systemImage: "play.fill").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)

                Button {
                    model.startRest()
                } label: {
                    Label("Отдых", systemImage: "leaf.fill").frame(maxWidth: .infinity)
                }
                .tint(FocusTheme.restGreen)
            }

            HStack(spacing: 8) {
                Button("Переключение") { model.incrementContextSwitch() }
                    .controlSize(.small)
                    .tint(model.state.contextSwitches >= 3 ? FocusTheme.warning : .orange)
                Button("Стоп") { model.stopSession() }
                    .controlSize(.small)
            }

            Divider()

            // Footer: open full panel + quit
            HStack {
                Button {
                    openWindow(id: "main")
                    NSApp.activate(ignoringOtherApps: true)
                } label: {
                    Label("Открыть FocusDock", systemImage: "gearshape")
                }
                .buttonStyle(.link)

                Spacer()

                Button("Выход") { NSApplication.shared.terminate(nil) }
                    .buttonStyle(.link)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .frame(width: 320)
    }
}
