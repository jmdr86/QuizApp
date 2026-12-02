import SwiftUI

struct EasyAsyncImage: View {
    var url: URL?
    
    var body: some View {
        AsyncImage(url: url) { phase in
            if url == nil {
                Color.white
            } else if let image = phase.image {
                image.resizable()
            } else if let error = phase.error {
                let _ = print("Error en AsyncImage = \(error.localizedDescription)")
                Color.red
            } else {
                ProgressView()
            }
        }
        .scaledToFill()
    }
}

struct EasyCircle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .clipShape(Circle())
            .contentShape(Circle())
            .overlay(Circle().stroke(Color.gray, lineWidth: 2))
            .shadow(radius: 10)
   }
}

struct EasyRoundedRectangle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .contentShape(RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.yellow, lineWidth: 2))
            .shadow(radius: 20)
    }
}

extension View {
    func easyCircle() -> some View {
        self.modifier(EasyCircle())
    }
    func easyRoundedRectangle() -> some View {
        self.modifier(EasyRoundedRectangle())
    }
}
