import SwiftUI

// Pestaña Mi rutina (P04): se actualiza sola con addSnapshotListener.
struct RoutineView: View {
    @Environment(RoutineViewModel.self) private var viewModel

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.items.isEmpty {
                    ContentUnavailableView("Tu rutina está vacía",
                                           systemImage: "list.bullet.clipboard",
                                           description: Text("Agrega ejercicios desde la pestaña Ejercicios."))
                } else {
                    List(viewModel.items) { item in
                        RoutineRowView(item: item)
                    }
                }
            }
            .navigationTitle("Mi rutina")
        }
    }
}

// Fila: imagen, nombre, categoría y fecha en que se agregó.
struct RoutineRowView: View {
    let item: RoutineItem

    var body: some View {
        HStack(spacing: 12) {
            ExerciseImageView(url: item.imageURL.flatMap { URL(string: $0) }, cornerRadius: 8)
                .frame(width: 44, height: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.headline)
                Text("\(item.category) · \(item.addedAt.formatted(.dateTime.day().month(.abbreviated).hour().minute()))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview("Con datos") {
    RoutineView()
        .environment(RoutineViewModel(items: SampleExercises.all.map { RoutineItem(exercise: $0) }))
}

#Preview("Vacía") {
    RoutineView()
        .environment(RoutineViewModel())
}
