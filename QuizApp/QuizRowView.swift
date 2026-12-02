import SwiftUI

struct QuizRowView: View {
    let quiz: Quiz

    var body: some View {
        HStack(spacing: 12) {
            if let urlString = quiz.attachment?.url, let url = URL(string: urlString) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView().frame(width: 50, height: 50)
                    case .success(let image):
                        image.resizable().scaledToFill().frame(width: 50, height: 50).cornerRadius(8)
                    case .failure:
                        Image(systemName: "photo.fill").foregroundColor(.gray).frame(width: 50, height: 50)
                    @unknown default:
                        EmptyView()
                    }
                }
            } else {
                Image(systemName: "photo").frame(width: 50, height: 50)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(quiz.question)
                    .font(.subheadline)
                    .lineLimit(2)

                HStack(spacing: 4) {
                    if let authorPhotoUrlString = quiz.author?.photo?.url, let url = URL(string: authorPhotoUrlString) {
                        AsyncImage(url: url) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            Circle().fill(Color.gray.opacity(0.3))
                        }
                        .frame(width: 20, height: 20)
                        .clipShape(Circle())
                    }
                    Text(quiz.author?.profileName ?? quiz.author?.username ?? "Anónimo")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            Image(systemName: quiz.favourite ? "star.fill" : "star")
                .foregroundColor(quiz.favourite ? .yellow : .gray)
        }
        .padding(.vertical, 4)
    }
}
