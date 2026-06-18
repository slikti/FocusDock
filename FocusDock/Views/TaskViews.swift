import SwiftUI

struct TodayTasksView: View {
    @EnvironmentObject private var model: FocusModel
    @State private var newTaskTitle: String = ""
    @State private var selectedSize: TaskSize = .main
    @State private var selectedProjectID: UUID?

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                SectionHeader("Задачи на сегодня", subtitle: "1 главная · 2 средние · 3 мелкие") {
                    Button("Сбросить день") { model.resetTodayManually() }
                        .controlSize(.small)
                }

                HStack(spacing: 8) {
                    TextField("Новая задача", text: $newTaskTitle)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit(addTask)

                    Picker("", selection: $selectedSize) {
                        ForEach(TaskSize.allCases) { size in
                            Text(size.limitTitle).tag(size)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 120)

                    Picker("", selection: $selectedProjectID) {
                        Text("Без проекта").tag(Optional<UUID>.none)
                        ForEach(model.state.projects) { project in
                            Text(project.name).tag(Optional(project.id))
                        }
                    }
                    .labelsHidden()
                    .frame(width: 170)

                    Button(action: addTask) {
                        Image(systemName: "plus")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(FocusTheme.restGreen)
                    .disabled(newTaskTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                }

                if model.todayTasks.isEmpty {
                    EmptyTodayView()
                } else {
                    VStack(spacing: 0) {
                        ForEach(Array(model.todayTasks.enumerated()), id: \.element.id) { index, task in
                            if index > 0 { Divider() }
                            TaskRow(task: task)
                        }
                    }
                    .background(Color.primary.opacity(0.03), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
        }
    }

    private func addTask() {
        model.addTask(title: newTaskTitle, projectID: selectedProjectID, size: selectedSize)
        newTaskTitle = ""
    }
}

struct EmptyTodayView: View {
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: "target")
                .font(.system(size: 26))
                .foregroundStyle(FocusTheme.restGreen)
            Text("День ещё не задан")
                .font(.headline)
            Text("Добавь одну главную задачу и начни с неё.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .background(Color.primary.opacity(0.03), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

struct TaskRow: View {
    @EnvironmentObject private var model: FocusModel
    var task: FocusTask

    var body: some View {
        HStack(spacing: 12) {
            Button {
                model.markDone(task)
            } label: {
                Image(systemName: task.state == .done ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 18))
                    .foregroundStyle(task.state == .done ? FocusTheme.restGreen : Color.secondary)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.body.weight(.medium))
                    .foregroundStyle(task.state == .done ? Color.secondary : Color.primary)
                    .strikethrough(task.state == .done, color: .secondary)

                Text("\(task.size.title) · \(model.projectName(for: task))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if task.state == .active {
                ModePill(title: "Активно", color: .green)
            }

            if task.state != .done {
                Button("Старт") { model.startWork(on: task) }
                    .controlSize(.small)
                    .tint(.green)
                Button("Пропустить") { model.skip(task) }
                    .controlSize(.small)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(task.state == .active ? Color.green.opacity(0.08) : Color.clear)
    }
}
