import SwiftUI

struct QuizzesListView: View {
    @Environment(QuizzesModel.self) var quizzesModel: QuizzesModel
    @State var error: Error? = nil

    var body: some View {
        NavigationStack {
            @Bindable var quizzesModel = quizzesModel
            List {
                Toggle(isOn: $quizzesModel.showAllQuizzes.animation(.easeInOut)) {
                    Label("Show All", systemImage: "list.bullet")
                }

                ForEach(quizzesModel.quizzes) { quiz in
                    NavigationLink {
                        QuizPlayView(quiz: quiz)
                    } label: {
                        QuizRowView(quiz: quiz)
                    }
                }
            }
            .animation(.default, value: quizzesModel.quizzes)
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
                ToolbarItemGroup(placement: .navigationBarLeading) {
                    Label("\(quizzesModel.solvedQuizzes.count)", systemImage: "hand.thumbsup")
                        .font(.footnote)
                        .foregroundStyle(.green)
                        .labelStyle(.titleAndIcon)
                        .fixedSize()

                    Label("\(quizzesModel.totalSolvedQuizzes.count)", systemImage: "medal")
                        .font(.footnote)
                        .foregroundStyle(.pink)
                        .labelStyle(.titleAndIcon)
                        .fixedSize()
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