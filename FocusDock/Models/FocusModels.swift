import Foundation
import SwiftUI

enum ProjectStatus: String, Codable, CaseIterable, Identifiable {
    case growth
    case cash
    case maintenance
    case frozen

    var id: String { rawValue }

    var title: String {
        switch self {
        case .growth: return "Growth"
        case .cash: return "Cash"
        case .maintenance: return "Maintenance"
        case .frozen: return "Frozen"
        }
    }

    var subtitle: String {
        switch self {
        case .growth: return "главный рост"
        case .cash: return "деньги сейчас"
        case .maintenance: return "только поддержка"
        case .frozen: return "морозилка"
        }
    }

    var symbol: String {
        switch self {
        case .growth: return "arrow.up.forward.circle.fill"
        case .cash: return "banknote.fill"
        case .maintenance: return "wrench.and.screwdriver.fill"
        case .frozen: return "snowflake"
        }
    }

    var accent: Color {
        switch self {
        case .growth: return .green
        case .cash: return .yellow
        case .maintenance: return .blue
        case .frozen: return .gray
        }
    }
}

enum TaskSize: String, Codable, CaseIterable, Identifiable {
    case main
    case medium
    case small

    var id: String { rawValue }

    var title: String {
        switch self {
        case .main: return "Main"
        case .medium: return "Medium"
        case .small: return "Small"
        }
    }

    var limitTitle: String {
        switch self {
        case .main: return "1 главная"
        case .medium: return "2 средние"
        case .small: return "3 мелкие"
        }
    }
}

enum TaskState: String, Codable {
    case planned
    case active
    case done
    case skipped
}

enum SessionMode: String, Codable {
    case work
    case rest
}

struct FocusProject: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var status: ProjectStatus
    var note: String = ""
    var createdAt: Date = Date()
}

struct FocusTask: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var projectID: UUID?
    var size: TaskSize
    var state: TaskState = .planned
    var createdAt: Date = Date()
}

struct FrozenIdea: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var createdAt: Date = Date()
}

struct FocusSession: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var mode: SessionMode
    var taskID: UUID?
    var startedAt: Date
    var duration: TimeInterval
}

struct FocusState: Codable {
    var projects: [FocusProject]
    var tasks: [FocusTask]
    var ideas: [FrozenIdea]
    var session: FocusSession?
    var completedFocusBlocks: Int
    var completedRestBlocks: Int
    var contextSwitches: Int
    var hudVisible: Bool
    var lastOpenedDay: Date

    static var seeded: FocusState {
        FocusState(
            projects: [
                FocusProject(name: "AI Freight Audit", status: .growth, note: "главный рост-проект"),
                FocusProject(name: "AI Call Center", status: .cash, note: "деньги / клиенты"),
                FocusProject(name: "Elia Analytic", status: .cash, note: "аналитика и CRM"),
                FocusProject(name: "Fonika Scripts", status: .maintenance, note: "поддержка продаж"),
                FocusProject(name: "Biopark Content", status: .maintenance, note: "контент и подборки"),
                FocusProject(name: "Wishlist App", status: .frozen, note: "заморожено"),
                FocusProject(name: "Portfolio Builder", status: .frozen, note: "заморожено"),
                FocusProject(name: "Girl GPT", status: .frozen, note: "заморожено"),
                FocusProject(name: "LTX-2 Presets", status: .frozen, note: "заморожено"),
                FocusProject(name: "OpenCode Setup", status: .maintenance, note: "инструменты"),
                FocusProject(name: "Pet Projects GitHub", status: .frozen, note: "идея"),
                FocusProject(name: "Salon Promotions", status: .maintenance, note: "разовые задачи"),
                FocusProject(name: "Mac Focus Companion", status: .maintenance, note: "эта система"),
                FocusProject(name: "Personal Ops", status: .maintenance, note: "операционка")
            ],
            tasks: [],
            ideas: [],
            session: nil,
            completedFocusBlocks: 0,
            completedRestBlocks: 0,
            contextSwitches: 0,
            hudVisible: true,
            lastOpenedDay: Date()
        )
    }
}
