import SwiftUI
import Playgrounds

struct ContentView: View {
    @StateObject private var viewModel = QuizViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Cargando quizzes...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = viewModel.errorMessage {
                    VStack(spacing: 12) {
                        Text(error).foregroundColor(.red).multilineTextAlignment(.center)
                        Button("Reintentar") {
                            viewModel.fetchQuizzes()
                        }
                    }
                    .padding()
                } else {
                    List(viewModel.quizzes) { quiz in
                        NavigationLink(destination: GameView(quiz: quiz, viewModel: viewModel)) {
                            QuizRowView(quiz: quiz)
                        }
                    }
                    .refreshable {
                        viewModel.fetchQuizzes()
                    }
                }
            }
            .navigationTitle("Quizzes UPM")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Text("Aciertos: \(viewModel.score)")
                        .font(.headline)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        viewModel.fetchQuizzes()
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
        }
        .onAppear {
            if viewModel.quizzes.isEmpty {
                viewModel.fetchQuizzes()
            }
        }
    }
}
