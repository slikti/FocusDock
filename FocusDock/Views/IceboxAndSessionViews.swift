import SwiftUI

struct SessionControlView: View {
    @EnvironmentObject private var model: FocusModel

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(model.sessionMode == .rest ? "Зелёный отдых" : "Таймер фокуса")
                            .font(.headline)
                        Text(subtitle)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(model.state.session == nil ? "--:--" : model.formattedTime(model.sessionRemaining))
                        .font(.system(size: 38, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(model.sessionMode == .rest ? FocusTheme.restGreen : Color.primary)
                }

                GradientProgressBar(progress: model.sessionProgress, height: 8, isRest: model.sessionMode == .rest)

                HStack(spacing: 8) {
                    Button {
                        model.startWork(on: model.plannedOrActiveTasks.first)
                    } label: {
                        Label("Фокус", systemImage: "play.fill")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)

                    Button {
                        model.startRest()
                    } label: {
                        Label("Отдых", systemImage: "leaf.fill")
                    }
                    .tint(FocusTheme.restGreen)

                    Button("Стоп") { model.stopSession() }

                    Spacer()

                    Button {
                        model.incrementContextSwitch()
                    } label: {
                        Label("Переключение", systemImage: "arrow.triangle.2.circlepath")
                    }
                    .tint(model.state.contextSwitches >= 3 ? FocusTheme.warning : .orange)
                }
                .controlSize(.regular)
            }
        }
    }

    private var subtitle: String {
        if model.sessionMode == .rest { return "Отдых — часть системы. Зелёный режим обязателен." }
        if let task = model.currentTask { return "Сейчас: \(task.title)" }
        return "50 минут одной задачи. Потом зелёный отдых."
    }
}

struct IceboxView: View {
    @EnvironmentObject private var model: FocusModel
    @State private var ideaTitle = ""

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                SectionHeader("Морозилка", subtitle: "Новые идеи уходят в морозилку до пятницы") {
                    ModePill(title: "\(model.state.ideas.count)", color: .gray, symbol: "snowflake")
                }

                HStack(spacing: 8) {
                    TextField("Идея, которую нельзя делать сегодня", text: $ideaTitle)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit(freeze)
                    Button("Заморозить", action: freeze)
                        .disabled(ideaTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                }

                if model.state.ideas.isEmpty {
                    Text("Морозилка пуста. Это хорошо.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 16)
                } else {
                    VStack(spacing: 0) {
                        ForEach(Array(model.state.ideas.prefix(8).enumerated()), id: \.element.id) { index, idea in
                            if index > 0 { Divider() }
                            HStack(spacing: 8) {
                                Image(systemName: "snowflake")
                                    .foregroundStyle(.secondary)
                                Text(idea.title)
                                    .font(.callout)
                                Spacer()
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                        }
                    }
                    .background(Color.primary.opacity(0.03), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
        }
    }

    private func freeze() {
        model.addIdea(ideaTitle)
        ideaTitle = ""
    }
}
