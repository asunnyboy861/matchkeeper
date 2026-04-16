import SwiftUI

@main
struct MatchKeeperApp: App {
    private let persistenceController = PersistenceController.shared
    @StateObject private var errorHandler = ErrorHandler()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(errorHandler)
                .alert("Error", isPresented: $errorHandler.showError) {
                    Button("OK") {
                        errorHandler.dismiss()
                    }
                } message: {
                    if let error = errorHandler.currentError {
                        Text(error.localizedDescription)
                    }
                }
        }
    }
}
