import SwiftUI

// TabView con las pestañas Ejercicios y Mi rutina (P01 y P04).
struct ContentView: View {
    @State private var routineViewModel = RoutineViewModel()

    var body: some View {
        TabView {
            ExercisesView()
                .tabItem { Label("Ejercicios", systemImage: "figure.strengthtraining.traditional") }

            RoutineView()
                .tabItem { Label("Mi rutina", systemImage: "list.bullet.clipboard") }
        }
        // El mismo ViewModel lo usan el detalle (saber si ya está guardado) y Mi rutina.
        .environment(routineViewModel)
        .onAppear { routineViewModel.startListening() }
        .onDisappear { routineViewModel.stopListening() }   // remove() del listener
    }
}

#Preview {
    ContentView()
}
