import SwiftUI

@main
struct MoneybaggApp: App {
    @State private var container = ServiceContainer()

    var body: some Scene {
        WindowGroup {
            RootView(container: container)
                .onOpenURL { container.handleOpenURL($0) }
        }
    }
}
