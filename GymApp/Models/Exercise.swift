import Foundation

// Modelo que usa la app (ya listo: no lo modifiques).
struct Exercise: Identifiable, Hashable {
    let id: Int
    let name: String
    let category: String       // en español, por ejemplo "Pecho"
    let muscles: [String]
    let imageURL: URL?         // muchos ejercicios no tienen imagen
    let summary: String
}

// Categorías de wger con su id (ya listo: no lo modifiques).
enum ExerciseCategory: Int, CaseIterable, Identifiable {
    case chest = 11
    case back = 12
    case legs = 9
    case arms = 8
    case shoulders = 13
    case abs = 10
    case cardio = 15
    case calves = 14

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .chest: "Pecho"
        case .back: "Espalda"
        case .legs: "Piernas"
        case .arms: "Brazos"
        case .shoulders: "Hombros"
        case .abs: "Abdominales"
        case .cardio: "Cardio"
        case .calves: "Pantorrillas"
        }
    }
}
