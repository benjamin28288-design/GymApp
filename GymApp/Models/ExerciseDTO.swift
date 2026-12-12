import Foundation

// DTOs de la API de wger (ya listos: no los modifiques).
// GET https://wger.de/api/v2/exerciseinfo/?category=11&limit=40
// Respuesta: { "count": 91, "results": [ { "id": 73, "category": {...}, "muscles": [...],
//              "images": [...], "translations": [ { "name": "...", "language": 4, ... } ] } ] }

struct ExerciseInfoResponse: Decodable {
    let results: [ExerciseInfoDTO]
}

struct ExerciseInfoDTO: Decodable {
    let id: Int
    let category: CategoryDTO
    let muscles: [MuscleDTO]
    let images: [ImageDTO]
    let translations: [TranslationDTO]

    struct CategoryDTO: Decodable {
        let id: Int
        let name: String
    }

    struct MuscleDTO: Decodable {
        let name: String
        let nameEn: String

        enum CodingKeys: String, CodingKey {
            case name
            case nameEn = "name_en"
        }
    }

    struct ImageDTO: Decodable {
        let image: String
        let isMain: Bool

        enum CodingKeys: String, CodingKey {
            case image
            case isMain = "is_main"
        }
    }

    struct TranslationDTO: Decodable {
        let name: String
        let description: String
        let language: Int        // 4 = español, 2 = inglés
    }

    // DTO → modelo de la app. Devuelve nil si el ejercicio no tiene nombre.
    func toExercise() -> Exercise? {
        // Preferimos la traducción en español; si no hay, la de inglés
        let translation = translations.first { $0.language == 4 }
            ?? translations.first { $0.language == 2 }
        guard let translation, !translation.name.isEmpty else { return nil }

        let mainImage = images.first { $0.isMain } ?? images.first
        let summary = translation.description.removingHTMLTags()

        return Exercise(
            id: id,
            name: translation.name,
            category: ExerciseCategory(rawValue: category.id)?.title ?? category.name,
            muscles: muscles.map { $0.nameEn.isEmpty ? $0.name : $0.nameEn },
            imageURL: mainImage.flatMap { URL(string: $0.image) },
            summary: summary.isEmpty ? "Sin descripción." : summary
        )
    }
}

private extension String {
    // Quita las etiquetas HTML: "<p>Hola</p>" → "Hola"
    func removingHTMLTags() -> String {
        replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
