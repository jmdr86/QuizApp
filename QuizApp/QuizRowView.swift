import SwiftUI

struct QuizRowView: View {
    let quiz: Quiz

    var body: some View {
        HStack(spacing: 12) {
            // Imagen adjunta del quiz usando EasyAsyncImage
            if let urlString = quiz.attachment?.url, let url = URL(string: urlString) {
                EasyAsyncImage(url: url)
                    .frame(width: 50, height: 50)
                    .cornerRadius(8)
            } else {
                Image(systemName: "photo")
                    .frame(width: 50, height: 50)
                    .foregroundColor(.gray)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(quiz.question)
                    .font(.subheadline)
                    .lineLimit(2)

                // Autor del quiz con foto circular usando .easyCircle()
                HStack(spacing: 4) {
                    if let authorPhotoUrlString = quiz.author?.photo?.url, let url = URL(string: authorPhotoUrlString) {
                        EasyAsyncImage(url: url)
                            .frame(width: 20, height: 20)
                            .easyCircle()
                    }
                    Text(quiz.author?.profileName ?? quiz.author?.username ?? "Anónimo")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            // Estrella de favorito (iluminada o apagada)
            Image(systemName: quiz.favourite ? "star.fill" : "star")
                .foregroundColor(quiz.favourite ? .yellow : .gray)
        }
        .padding(.vertical, 4)
    }
}
