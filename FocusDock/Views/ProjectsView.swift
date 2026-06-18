import SwiftUI

struct ProjectsView: View {
    @EnvironmentObject private var model: FocusModel

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                SectionHeader("Проекты", subtitle: "Активно: 1 Growth и максимум 2 Cash") {
                    HStack(spacing: 6) {
                        ModePill(title: "\(model.activeGrowthProjectCount)/1 Growth", color: model.activeGrowthProjectCount > 1 ? FocusTheme.warning : .green, symbol: "target")
                        ModePill(title: "\(model.activeCashProjectCount)/2 Cash", color: model.activeCashProjectCount > 2 ? FocusTheme.warning : .yellow, symbol: "banknote.fill")
                    }
                }

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 230), spacing: 10)], spacing: 10) {
                    ForEach(model.state.projects) { project in
                        ProjectTile(project: project)
                    }
                }
            }
        }
    }
}

struct ProjectTile: View {
    @EnvironmentObject private var model: FocusModel
    var project: FocusProject
    @State private var isEditing = false
    @State private var draftName = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: project.status.symbol)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(project.status.accent)
                    .frame(width: 24, height: 24)
                    .background(project.status.accent.opacity(0.14), in: Circle())

                VStack(alignment: .leading, spacing: 2) {
                    if isEditing {
                        TextField("Проект", text: $draftName, onCommit: commit)
                            .textFieldStyle(.roundedBorder)
                            .controlSize(.small)
                    } else {
                        Text(project.name)
                            .font(.body.weight(.semibold))
                            .lineLimit(1)
                    }
                    Text(project.note.isEmpty ? project.status.subtitle : project.note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer()
            }

            Picker("", selection: Binding(
                get: { project.status },
                set: { model.changeStatus(project: project, to: $0) }
            )) {
                ForEach(ProjectStatus.allCases) { status in
                    Text(status.title).tag(status)
                }
            }
            .labelsHidden()
            .pickerStyle(.segmented)
            .controlSize(.small)

            HStack {
                Text(project.status.title.uppercased())
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(project.status.accent)
                Spacer()
                Button(isEditing ? "Сохранить" : "Изменить") {
                    if isEditing { commit() } else { draftName = project.name; isEditing = true }
                }
                .buttonStyle(.link)
                .font(.caption)
            }
        }
        .padding(12)
        .background(.background.secondary, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(project.status.accent.opacity(project.status == .frozen ? 0.12 : 0.28), lineWidth: 1)
        )
        .opacity(project.status == .frozen ? 0.7 : 1)
    }

    private func commit() {
        model.updateProjectName(project: project, name: draftName)
        isEditing = false
    }
}
