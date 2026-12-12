import Foundation
import FirebaseFirestore

// Documento de la colección «routine» en Cloud Firestore (P03).
struct RoutineItem: Codable, Identifiable {
    @DocumentID var id: String?     // Firestore pone aquí el id del documento al leer
    let exerciseId: Int
    let name: String
    let category: String
    let imageURL: String?           // muchos ejercicios no tienen imagen
    let addedAt: Date               // se guarda como Timestamp

    // Crea el elemento de la rutina a partir del ejercicio de la API.
    init(exercise: Exercise, addedAt: Date = .now) {
        self.id = nil
        self.exerciseId = exercise.id
        self.name = exercise.name
        self.category = exercise.category
        self.imageURL = exercise.imageURL?.absoluteString
        self.addedAt = addedAt
    }
}
