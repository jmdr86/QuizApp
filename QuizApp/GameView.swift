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
                // Imagen grande del quiz usando EasyAsyncImage y el modificador del profesor
                if let urlString = quiz.attachment?.url, let url = URL(string: urlString) {
                    EasyAsyncImage(url: url)
                        .frame(maxHeight: 220)
                        .easyRoundedRectangle()
                        .padding(.horizontal, 4)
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
                        dismiss() // Vuelve a la lista automáticamente si acierta
                    }
                }
            )
        }
    }
}
