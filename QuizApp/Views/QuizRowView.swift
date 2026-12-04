import SwiftUI

struct QuizRowView: View {
    let quiz: Quiz

    var body: some View {
        HStack(spacing: 12) {
            EasyAsyncImage(url: quiz.attachmentURL)
                .frame(width: 50, height: 50)
                .cornerRadius(8)

            VStack(alignment: .leading, spacing: 4) {
                Text(quiz.question)
                    .font(.subheadline)
                    .lineLimit(2)

                HStack(spacing: 4) {
                    EasyAsyncImage(url: quiz.authorPhotoURL)
                        .frame(width: 20, height: 20)
                        .easyCircle()
                    Text(quiz.authorName)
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
