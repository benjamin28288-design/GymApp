import SwiftUI

// Imagen del ejercicio con AsyncImage. Si no tiene imagen, muestra un ícono.
struct ExerciseImageView: View {
    let url: URL?
    var cornerRadius: CGFloat = 12

    var body: some View {
        ZStack {
            LinearGradient(colors: [.indigo, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)

            if let url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                            .padding(8)
                            .background(.white)
                    case .failure:
                        placeholder
                    default:
                        ProgressView()
                    }
                }
            } else {
                placeholder
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }

    private var placeholder: some View {
        Image(systemName: "dumbbell.fill")
            .font(.largeTitle)
            .foregroundStyle(.white)
    }
}

#Preview {
    ExerciseImageView(url: nil)
        .frame(width: 160, height: 110)
}
