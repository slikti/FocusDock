import Foundation
import Combine
import SwiftUI

@MainActor
final class FocusModel: ObservableObject {
    @Published var state: FocusState {
        didSet { FocusStore.save(state) }
    }

    @Published var now: Date = Date()
    @Published var alertText: String?

    let maxGrowthProjects = 1
    let maxCashProjects = 2
    let maxTasksPerDay = 6
    let maxMainTasksPerDay = 1
    let maxMediumTasksPerDay = 2
    let maxSmallTasksPerDay = 3
    let workDuration: TimeInterval = 50 * 60
    let restDuration: TimeInterval = 10 * 60

    private var timer: Timer?

    init() {
        self.state = FocusStore.load()
        resetDayIfNeeded()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    deinit {
        timer?.invalidate()
    }

    var todayTasks: [FocusTask] {
        state.tasks.filter { Calendar.current.isDate($0.createdAt, inSameDayAs: now) }
    }

    var plannedOrActiveTasks: [FocusTask] {
        todayTasks.filter { $0.state == .planned || $0.state == .active }
    }

    var doneTasks: [FocusTask] {
        todayTasks.filter { $0.state == .done }
    }

    var dayProgress: Double {
        let total = max(todayTasks.count, 1)
        return min(1, Double(doneTasks.count) / Double(total))
    }

    var currentTask: FocusTask? {
        guard let id = state.session?.taskID else { return todayTasks.first(where: { $0.state == .active }) }
        return state.tasks.first(where: { $0.id == id })
    }

    var currentProject: FocusProject? {
        if let projectID = currentTask?.projectID {
            return state.projects.first(where: { $0.id == projectID })
        }
        return state.projects.first(where: { $0.status == .growth })
    }

    var sessionProgress: Double {
        guard let session = state.session else { return 0 }
        let elapsed = now.timeIntervalSince(session.startedAt)
        return min(max(elapsed / session.duration, 0), 1)
    }

    var sessionRemaining: TimeInterval {
        guard let session = state.session else { return 0 }
        let elapsed = now.timeIntervalSince(session.startedAt)
        return max(session.duration - elapsed, 0)
    }

    var sessionMode: SessionMode? { state.session?.mode }

    var activeGrowthProjectCount: Int {
        state.projects.filter { $0.status == .growth }.count
    }

    var activeCashProjectCount: Int {
        state.projects.filter { $0.status == .cash }.count
    }

    func formattedTime(_ interval: TimeInterval) -> String {
        let seconds = max(Int(interval.rounded()), 0)
        let minutes = seconds / 60
        let remainder = seconds % 60
        return String(format: "%02d:%02d", minutes, remainder)
    }

    func projectName(for task: FocusTask) -> String {
        guard let id = task.projectID else { return "Без проекта" }
        return state.projects.first(where: { $0.id == id })?.name ?? "Без проекта"
    }

    func addTask(title: String, projectID: UUID?, size: TaskSize) {
        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }

        guard todayTasks.count < maxTasksPerDay else {
            alertText = "Лимит дня: максимум 6 задач. Удали или перенеси одну задачу."
            return
        }

        let countForSize = todayTasks.filter { $0.size == size }.count
        switch size {
        case .main where countForSize >= maxMainTasksPerDay:
            alertText = "Сегодня уже есть главная задача. Одна главная — один фокус."
            return
        case .medium where countForSize >= maxMediumTasksPerDay:
            alertText = "Лимит: максимум 2 средние задачи в день."
            return
        case .small where countForSize >= maxSmallTasksPerDay:
            alertText = "Лимит: максимум 3 мелкие задачи в день."
            return
        default:
            break
        }

        state.tasks.append(FocusTask(title: clean, projectID: projectID, size: size))
    }

    func markDone(_ task: FocusTask) {
        guard let index = state.tasks.firstIndex(where: { $0.id == task.id }) else { return }
        state.tasks[index].state = .done
        if state.session?.taskID == task.id {
            state.session = nil
        }
    }

    func skip(_ task: FocusTask) {
        guard let index = state.tasks.firstIndex(where: { $0.id == task.id }) else { return }
        state.tasks[index].state = .skipped
        if state.session?.taskID == task.id {
            state.session = nil
        }
    }

    func startWork(on task: FocusTask?) {
        if let task, let index = state.tasks.firstIndex(where: { $0.id == task.id }) {
            state.tasks[index].state = .active
        }
        state.session = FocusSession(mode: .work, taskID: task?.id, startedAt: now, duration: workDuration)
    }

    func startRest() {
        state.session = FocusSession(mode: .rest, taskID: nil, startedAt: now, duration: restDuration)
    }

    func stopSession() {
        state.session = nil
    }

    func addIdea(_ title: String) {
        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        state.ideas.insert(FrozenIdea(title: clean), at: 0)
    }

    func changeStatus(project: FocusProject, to status: ProjectStatus) {
        guard let index = state.projects.firstIndex(where: { $0.id == project.id }) else { return }

        if status == .growth {
            let otherGrowth = state.projects.filter { $0.status == .growth && $0.id != project.id }
            guard otherGrowth.count < maxGrowthProjects else {
                alertText = "Нельзя иметь больше 1 Growth-проекта. Сначала заморозь текущий Growth."
                return
            }
        }

        if status == .cash {
            let otherCash = state.projects.filter { $0.status == .cash && $0.id != project.id }
            guard otherCash.count < maxCashProjects else {
                alertText = "Нельзя иметь больше 2 Cash-проектов. Иначе снова распыление."
                return
            }
        }

        state.projects[index].status = status
    }

    func updateProjectName(project: FocusProject, name: String) {
        guard let index = state.projects.firstIndex(where: { $0.id == project.id }) else { return }
        state.projects[index].name = name
    }

    func toggleHUD() {
        state.hudVisible.toggle()
    }

    func incrementContextSwitch() {
        state.contextSwitches += 1
        if state.contextSwitches >= 3 {
            alertText = "Уже 3 переключения контекста. Следующее — только по причине: клиент, деньги или закрытая задача."
        }
    }

    func resetTodayManually() {
        state.tasks.removeAll { Calendar.current.isDate($0.createdAt, inSameDayAs: now) }
        state.session = nil
        state.completedFocusBlocks = 0
        state.completedRestBlocks = 0
        state.contextSwitches = 0
        state.lastOpenedDay = now
    }

    private func tick() {
        now = Date()
        resetDayIfNeeded()
        guard let session = state.session else { return }
        if sessionRemaining <= 0 {
            switch session.mode {
            case .work:
                state.completedFocusBlocks += 1
                alertText = "Фокус-блок закрыт. Теперь 10 минут зелёного отдыха."
                startRest()
            case .rest:
                state.completedRestBlocks += 1
                state.session = nil
                alertText = "Отдых завершён. Возвращайся к одной задаче."
            }
        }
    }

    private func resetDayIfNeeded() {
        guard !Calendar.current.isDate(state.lastOpenedDay, inSameDayAs: now) else { return }
        state.session = nil
        state.completedFocusBlocks = 0
        state.completedRestBlocks = 0
        state.contextSwitches = 0
        state.lastOpenedDay = now
    }
}
