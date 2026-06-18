import SwiftUI

struct MainWindowView: View {
    @EnvironmentObject private var model: FocusModel

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HeroView()
                SessionControlView()
                TodayTasksView()
                ProjectsView()
                IceboxView()

                Text("1 Growth · 2 Cash · остальное в поддержку или морозилку.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
                    .padding(.bottom, 20)
            }
            .padding(20)
            .frame(maxWidth: 1080)
            .frame(maxWidth: .infinity)
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .alert("FocusDock", isPresented: Binding(get: { model.alertText != nil }, set: { if !$0 { model.alertText = nil } })) {
            Button("Понял", role: .cancel) { model.alertText = nil }
        } message: {
            Text(model.alertText ?? "")
        }
    }
}
