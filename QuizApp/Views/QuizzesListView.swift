import SwiftUI

struct QuizzesListView: View {
    @Environment(QuizzesModel.self) var quizzesModel: QuizzesModel
    @State var error: Error? = nil

    var body: some View {
        NavigationStack {
            List {
                ForEach(quizzesModel.quizzes) { quiz in
                    NavigationLink {
                        QuizPlayView(quiz: quiz)
                    } label: {
                        QuizRowView(quiz: quiz)
                    }
                }
            }
            .navigationTitle("Práctica Quizzes")
            .task {
                do {
                    if quizzesModel.quizzes.count == 0 {
                        try await quizzesModel.download()
                    }
                } catch {
                    self.error = error
                }
            }
            .alert(error: $error) {
                // Aquí se puede dejar vacío para que muestre el botón OK por defecto
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Text("Aciertos: \(quizzesModel.score)")
                        .font(.headline)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task {
                            do {
                                try await quizzesModel.download()
                            } catch {
                                self.error = error
                            }
                        }
                    } label: {
                        Image(systemName: "arrow.clockwise.circle")
                    }
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var quizzesModel = QuizzesModel()
    
    QuizzesListView()
        .environment(quizzesModel)
}