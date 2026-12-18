import Foundation

@Observable
class QuizzesModel {

    private var allQuizzes = [Quiz]()

    var showAllQuizzes = true

    var quizzes: [Quiz] {
        allQuizzes.filter({ showAllQuizzes || !solvedQuizzes.contains($0.id) })
    }

    var solvedQuizzes: Set<Int> = []
    var totalSolvedQuizzes: Set<Int> = []

    var error: Error? = nil

    init() {
        if let record = UserDefaults.standard.array(forKey: "record") as? [Int] {
            totalSolvedQuizzes = Set(record)
        }
    }

    // Descargar los datos del repositorio
    func download() async throws(QuizzesModelError) {
        let url = try Endpoints.random10()
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            print("Código HTTP recibido: \((response as? HTTPURLResponse)?.statusCode ?? 0)")
            
            guard (response as? HTTPURLResponse)?.statusCode == 200 else {
                throw QuizzesModelError.internalError(msg: "Respuesta inválida del servidor")
            }
            
            let decoder = JSONDecoder()
            guard let quizzesDTOs = try? decoder.decode([QuizDTO].self, from: data) else {
                throw QuizzesModelError.corruptedDataError
            }
            
            allQuizzes = quizzesDTOs.map({ $0.toQuiz() })
            solvedQuizzes.removeAll() // Reiniciar aciertos de la partida actual al cargar nuevos quizzes
        } catch let modelError as QuizzesModelError {
            throw modelError
        } catch {
            throw QuizzesModelError.modelError(msg: error.localizedDescription)
        }
    }

    // Comprobar si una respuesta es correcta
    func checkAnswer(_ answer: String, for quizId: Int) async throws -> Bool {
        let url = try Endpoints.check(quizId: quizId, answer: answer)

        let (data, response) = try await URLSession.shared.data(from: url)

        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw QuizzesModelError.internalError(msg: "Respuesta inválida del servidor")
        }

        let decoder = JSONDecoder()
        guard let checkAnswerDTO = try? decoder.decode(CheckAnswerDTO.self, from: data) else {
            throw QuizzesModelError.corruptedDataError
        }

        return checkAnswerDTO.result
    }

    // Descargar la respuesta correcta de un quiz
    func answer(quizId: Int) async throws -> String {
        let url = try Endpoints.answer(quizId: quizId)

        let (data, response) = try await URLSession.shared.data(from: url)

        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw QuizzesModelError.internalError(msg: "Respuesta inválida del servidor")
        }

        let decoder = JSONDecoder()
        guard let answerDTO = try? decoder.decode(AnswerDTO.self, from: data) else {
            throw QuizzesModelError.corruptedDataError
        }

        return answerDTO.answer
    }

    // Función para cambiar el valor de favourite de un quiz
    // Devuelve el valor asignado
    func toggleFavourite(_ quizId: Int) async throws {
        guard let index = allQuizzes.firstIndex(where: { $0.id == quizId }) else {
            throw QuizzesModelError.internalError(msg: "No existe en modelo")
        }

        var newValue = !allQuizzes[index].favourite

        let url = try Endpoints.favourite(quizId: quizId)
        var request = URLRequest(url: url)
        request.httpMethod = newValue ? "PUT" : "DELETE"

        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw QuizzesModelError.internalError(msg: "Respuesta inválida del servidor")
        }

        let decoder = JSONDecoder()
        guard let favouriteDTO = try? decoder.decode(FavouriteDTO.self, from: data) else {
            throw QuizzesModelError.corruptedDataError
        }

        newValue = favouriteDTO.favourite

        allQuizzes[index].favourite = newValue
    }

    func addSolved(quizId: Int) {
        solvedQuizzes.insert(quizId)
        totalSolvedQuizzes.insert(quizId)

        UserDefaults.standard.set(Array(totalSolvedQuizzes), forKey: "record")
    }
}
