# Gym App · Evaluación final (EF) · Aula 3

Desarrollo de Aplicaciones Móviles II · CIBERTEC

App iOS (SwiftUI, iOS 17+) con MVVM que consulta ejercicios por categoría en la API pública de **wger** y permite armar una rutina personal sincronizada en tiempo real con **Cloud Firestore**.

## Integrantes

| Código | Apellidos y nombres |
|---|---|
| I2023306660 | Neyra Jurado, Benjamín Israel |
| i202505418 | Duani, Italo André |

## Funcionalidades

| Pregunta | Qué hace | Dónde |
|---|---|---|
| P01 · API y estados | `ExercisesViewModel` (`@Observable`, `@MainActor`) con `LoadState`: `loading`, `failed(String)`, `loaded([Exercise])`. Carga en `.task` con la categoría inicial «Pecho». `LazyVGrid` con `AsyncImage`. Error con «Reintentar». Bonus: `Picker` de categoría que recarga. | `ViewModels/ExercisesViewModel.swift`, `Views/ExercisesView.swift` |
| P02 · Detalle | `NavigationStack` + `NavigationLink(value:)` + `navigationDestination(for: Exercise.self)`. El detalle muestra imagen, nombre, categoría, músculos y descripción. | `Views/ExerciseDetailView.swift` |
| P03 · Guardar | `RoutineItem` (`Codable`, `@DocumentID var id: String?`, `exerciseId`, `name`, `category`, `imageURL`, `addedAt`). Botón «Agregar a mi rutina» con `addDocument(from:)` en `routine`; sin duplicados y el botón cambia a «En mi rutina». | `Models/RoutineItem.swift`, `ViewModels/RoutineViewModel.swift` |
| P04 · Mi rutina | `TabView` con Ejercicios y Mi rutina. `addSnapshotListener` ordenado por `addedAt` (más reciente primero); se actualiza sin recargar; `remove()` del listener; `ContentUnavailableView` «Tu rutina está vacía». | `ContentView.swift`, `Views/RoutineView.swift` |
| P05 · Reglas | Lectura para todos en `routine`; creación solo con los campos y tipos del modelo; sin editar ni borrar. | `firestore.rules` |

## Estructura (MVVM)

```
GymApp/
├── GymAppApp.swift              FirebaseApp.configure()
├── ContentView.swift            TabView
├── Models/                      Exercise, ExerciseDTO, RoutineItem
├── Services/                    ExerciseAPIService (wger)
├── ViewModels/                  ExercisesViewModel, RoutineViewModel
├── Views/                       ExercisesView, ExerciseDetailView, RoutineView, ExerciseImageView
└── Data/                        SampleExercises (#Preview)
```

## Cómo ejecutar

1. Agrega el `GoogleService-Info.plist` del proyecto de Firebase del equipo a la carpeta `GymApp` (bundle ID `pe.edu.cibertec.GymApp`).
2. Abre `GymApp.xcodeproj` con Xcode 16 o posterior y espera a que descargue **firebase-ios-sdk 11.15.0**.
3. Compila con ⌘B y ejecuta con ⌘R.
4. Publica `firestore.rules` en la consola de Firebase (Firestore Database → Reglas).

API: [wger](https://wger.de/api/v2/), gratis y sin clave.
