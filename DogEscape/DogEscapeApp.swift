import SwiftUI

@main
struct DogEscapeApp: App {
    @StateObject private var viewModel = DogEscapeViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
                .preferredColorScheme(.light)
        }
    }
}
