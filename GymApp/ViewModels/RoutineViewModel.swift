import Foundation
import Observation
import FirebaseFirestore

// ViewModel de Mi rutina (P03 y P04): guarda en «routine» y escucha los cambios en tiempo real.
@Observable
@MainActor
final class RoutineViewModel {
    private(set) var items: [RoutineItem] = []
    private(set) var errorMessage: String?

    // Ejercicios que se están guardando: evita guardar dos veces mientras llega la respuesta.
    private var pendingExerciseIds: Set<Int> = []

    @ObservationIgnored private var listener: ListenerRegistration?

    private var collection: CollectionReference {
        Firestore.firestore().collection("routine")
    }

    init(items: [RoutineItem] = []) {
        self.items = items
    }

    // MARK: - Lectura en tiempo real (P04)

    func startListening() {
        guard listener == nil else { return }
        listener = collection
            .order(by: "addedAt", descending: true)   // más reciente primero
            .addSnapshotListener { [weak self] snapshot, error in
                if let error {
                    Task { @MainActor in self?.errorMessage = error.localizedDescription }
                    return
                }
                let items = snapshot?.documents.compactMap { try? $0.data(as: RoutineItem.self) } ?? []
                Task { @MainActor in
                    guard let self else { return }
                    self.items = items
                    self.errorMessage = nil
                    // Lo que ya llegó por el listener deja de estar pendiente.
                    self.pendingExerciseIds.subtract(items.map(\.exerciseId))
                }
            }
    }

    // Quita el listener cuando la pantalla ya no se usa.
    func stopListening() {
        listener?.remove()
        listener = nil
    }

    // MARK: - Escritura (P03)

    func isSaved(_ exercise: Exercise) -> Bool {
        pendingExerciseIds.contains(exercise.id) || items.contains { $0.exerciseId == exercise.id }
    }

    func add(_ exercise: Exercise) {
        guard !isSaved(exercise) else { return }   // sin duplicados
        pendingExerciseIds.insert(exercise.id)

        let item = RoutineItem(exercise: exercise)
        do {
            // addDocument(from:) convierte el struct Codable en un documento con id automático.
            _ = try collection.addDocument(from: item) { [weak self] error in
                guard let error else { return }
                Task { @MainActor in
                    self?.pendingExerciseIds.remove(exercise.id)
                    self?.errorMessage = error.localizedDescription
                }
            }
        } catch {
            pendingExerciseIds.remove(exercise.id)
            errorMessage = error.localizedDescription
        }
    }
}
