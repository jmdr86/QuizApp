import Foundation

@MainActor
class QuizViewModel: ObservableObject {
    @Published var quizzes: [Quiz] = []
    @Published var correctQuizIds: Set<Int> = []
    @Published var isLoading = false
    @Published var errorMessage: String? = nil

    private let token = "da4e1846a63794fb00763b1f9393cfe0"

    var score: Int {
        correctQuizIds.count
    }

    func fetchQuizzes() {
        guard let url = URL(string: "https://quiz.dit.upm.es/api/quizzes/random10?token=\(token)") else { return }
        isLoading = true
        errorMessage = nil

        Task {
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                let decodedQuizzes = try JSONDecoder().decode([Quiz].self, from: data)
                self.quizzes = decodedQuizzes
                self.correctQuizIds.removeAll()
                self.isLoading = false
            } catch {
                self.errorMessage = "Error al descargar los quizzes: \(error.localizedDescription)"
                self.isLoading = false
            }
        }
    }

    func checkAnswer(quizId: Int, answer: String, completion: @escaping (Bool) -> Void) {
        guard let encodedAnswer = answer.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://quiz.dit.upm.es/api/quizzes/\(quizId)/check?answer=\(encodedAnswer)&token=\(token)") else {
            completion(false)
            return
        }

        Task {
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                let checkResult = try JSONDecoder().decode(CheckResult.self, from: data)
                
                if checkResult.result {
                    correctQuizIds.insert(quizId)
                }
                
                completion(checkResult.result)
            } catch {
                completion(false)
            }
        }
    }
}
