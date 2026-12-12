import SwiftUI

// Detalle del ejercicio (P02) con el botón para guardar en Firestore (P03).
struct ExerciseDetailView: View {
    let exercise: Exercise
    @Environment(RoutineViewModel.self) private var routineViewModel

    var body: some View {
        let isSaved = routineViewModel.isSaved(exercise)

        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                ExerciseImageView(url: exercise.imageURL, cornerRadius: 16)
                    .frame(height: 220)

                Text(exercise.name)
                    .font(.title2.bold())

                Text(exercise.category)
                    .foregroundStyle(.secondary)

                Text("Músculos: \(exercise.muscles.isEmpty ? "Sin datos" : exercise.muscles.joined(separator: ", "))")
                    .font(.subheadline)
                    .foregroundStyle(.blue)

                Text(exercise.summary)
                    .font(.body)

                Button {
                    routineViewModel.add(exercise)
                } label: {
                    Label(isSaved ? "En mi rutina" : "Agregar a mi rutina",
                          systemImage: isSaved ? "checkmark" : "plus")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(isSaved)
                .padding(.top, 8)

                if let errorMessage = routineViewModel.errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.red)
                }
            }
            .padding()
        }
        .navigationTitle(exercise.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        ExerciseDetailView(exercise: SampleExercises.all[0])
    }
    .environment(RoutineViewModel())
}
