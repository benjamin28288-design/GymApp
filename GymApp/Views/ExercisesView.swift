import SwiftUI

// Pestaña Ejercicios (P01 y P02): solo dibuja el estado del ViewModel.
struct ExercisesView: View {
    @State private var viewModel: ExercisesViewModel

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    init() {
        _viewModel = State(initialValue: ExercisesViewModel())
    }

    // Para los #Preview con datos de ejemplo.
    init(viewModel: ExercisesViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Ejercicios")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        categoryPicker
                    }
                }
                .navigationDestination(for: Exercise.self) { exercise in
                    ExerciseDetailView(exercise: exercise)
                }
        }
        // Carga al aparecer y vuelve a cargar cuando cambia la categoría.
        .task(id: viewModel.selectedCategory) {
            await viewModel.loadExercises()
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView("Cargando ejercicios…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)

        case .failed(let message):
            ContentUnavailableView {
                Label("No se pudo cargar", systemImage: "wifi.exclamationmark")
            } description: {
                Text(message)
            } actions: {
                Button("Reintentar") {
                    Task { await viewModel.loadExercises() }
                }
                .buttonStyle(.borderedProminent)
            }

        case .loaded(let exercises):
            if exercises.isEmpty {
                ContentUnavailableView("Sin ejercicios", systemImage: "dumbbell",
                                       description: Text("No hay ejercicios en esta categoría."))
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(exercises) { exercise in
                            NavigationLink(value: exercise) {
                                ExerciseCardView(exercise: exercise)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding()
                }
            }
        }
    }

    // Bonus: menú «Categoría: Pecho ▾» para cambiar de categoría y recargar.
    private var categoryPicker: some View {
        Menu {
            Picker("Categoría", selection: $viewModel.selectedCategory) {
                ForEach(ExerciseCategory.allCases) { category in
                    Text(category.title).tag(category)
                }
            }
        } label: {
            HStack(spacing: 2) {
                Text("Categoría:")
                Text(viewModel.selectedCategory.title).bold()
                Image(systemName: "chevron.down")
                    .font(.caption2)
            }
            .font(.footnote)
        }
    }
}

// Celda del grid: imagen, nombre y categoría.
struct ExerciseCardView: View {
    let exercise: Exercise

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ExerciseImageView(url: exercise.imageURL)
                .frame(height: 110)
            Text(exercise.name)
                .font(.subheadline.bold())
                .lineLimit(2)
            Text(exercise.category)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }
}

#Preview("Datos") {
    ExercisesView(viewModel: ExercisesViewModel(state: .loaded(SampleExercises.all)))
        .environment(RoutineViewModel())
}
