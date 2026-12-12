import SwiftUI
import FirebaseCore

@main
struct GymAppApp: App {
    init() {
        // Conecta con el proyecto de Firebase del equipo (lee GoogleService-Info.plist).
        // Si la app se cierra al abrir, revisa que agregaste tu plist a la carpeta GymApp.
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
