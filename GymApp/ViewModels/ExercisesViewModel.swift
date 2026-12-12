import Foundation
import Observation

// ViewModel de la pestaña Ejercicios (P01). La vista solo dibuja el estado.
@Observable
@MainActor
final class ExercisesViewModel {
    // Los tres estados de la pantalla.
    enum LoadState {
        case loading
        case failed(String)
        case loaded([Exercise])
    }

    private(set) var state: LoadState = .loading
    var selectedCategory: ExerciseCategory = .chest   // categoría inicial: «Pecho»

    @ObservationIgnored private let service: ExerciseAPIService

    init(service: ExerciseAPIService = ExerciseAPIService(), state: LoadState = .loading) {
        self.service = service
        self.state = state
    }

    // Se llama desde .task: async/await no bloquea el hilo principal mientras espera la red.
    func loadExercises() async {
        state = .loading
        do {
            let exercises = try await service.fetchExercises(category: selectedCategory)
            state = .loaded(exercises)
        } catch {
            // Si la tarea se canceló (por ejemplo, se cambió de categoría) no mostramos error.
            if Task.isCancelled { return }
            state = .failed(error.localizedDescription)
        }
    }
}
