import Foundation

// Datos de ejemplo para los #Preview (sin internet).
enum SampleExercises {
    static let all: [Exercise] = [
        Exercise(id: 73, name: "Press de Banca", category: "Pecho", muscles: ["Chest"],
                 imageURL: nil,
                 summary: "Acuéstate en un banco plano con la barra sobre los ojos. Bájala hasta el pecho y empújala hacia arriba."),
        Exercise(id: 57, name: "Caminata del Oso", category: "Pecho", muscles: ["Shoulders", "Chest", "Abs"],
                 imageURL: nil,
                 summary: "Apoyado en manos y pies, avanza con la mano derecha y el pie izquierdo, luego al revés."),
        Exercise(id: 999, name: "Sentadilla", category: "Piernas", muscles: ["Quads", "Glutes"],
                 imageURL: nil,
                 summary: "Con los pies al ancho de los hombros, baja la cadera como si te sentaras y vuelve a subir.")
    ]
}
