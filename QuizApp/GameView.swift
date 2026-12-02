import SwiftUI

struct GameView: View {
    let quiz: Quiz
    @ObservedObject var viewModel: QuizViewModel
    @State private var answerText: String = ""
    @State private var showAlert = false
    @State private var isCorrect = false
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let urlString = quiz.attachment?.url, let url = URL(string: urlString) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            ProgressView().frame(height: 200)
                        case .success(let image):
                            image.resizable().scaledToFit().frame(maxHeight: 250).cornerRadius(12)
                        case .failure:
                            Image(systemName: "photo").frame(height: 200)
                        @unknown default:
                            EmptyView()
                        }
                    }
                    .frame(maxWidth: .infinity)
                }

                Text(quiz.question)
                    .font(.title3)
                    .bold()

                TextField("Escribe tu respuesta...", text: $answerText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .autocapitalization(.none)
                    .disableAutocorrection(true)

                Button(action: {
                    viewModel.checkAnswer(quizId: quiz.id, answer: answerText) { result in
                        isCorrect = result
                        showAlert = true
                    }
                }) {
                    Text("Comprobar respuesta")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .disabled(answerText.trimmingCharacters(in: .whitespaces).isEmpty)

                Spacer()
            }
            .padding()
        }
        .navigationTitle("Adivina")
        .navigationBarTitleDisplayMode(.inline)
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text(isCorrect ? "¡Correcto! 🎉" : "Incorrecto ❌"),
                message: Text(isCorrect ? "Has acertado la respuesta." : "Vuelve a intentarlo."),
                dismissButton: .default(Text("OK")) {
                    if isCorrect {
                        dismiss()
                    }
                }
            )
        }
    }
}
