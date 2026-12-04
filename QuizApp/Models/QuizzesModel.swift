import Foundation

@Observable
class QuizzesModel {
    var quizzes = [Quiz]()
    var correctQuizIds = Set<Int>()
    var error: Error? = nil

    var score: Int {
        correctQuizIds.count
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
            
            quizzes = quizzesDTOs.map({ $0.toQuiz() })
            correctQuizIds.removeAll() // Reiniciar aciertos al cargar nuevos quizzes
        } catch let modelError as QuizzesModelError {
            throw modelError
        } catch {
            throw QuizzesModelError.modelError(msg: error.localizedDescription)
        }
    }

    func checkAnswer(quizId: Int, answer: String) async throws -> Bool {
        let url = try Endpoints.check(quizId: quizId, answer: answer)
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw QuizzesModelError.internalError(msg: "Respuesta inválida al comprobar")
        }

        let checkResult = try JSONDecoder().decode(CheckResponseDTO.self, from: data)
        if checkResult.result {
            correctQuizIds.insert(quizId)
        }
        return checkResult.result
    }
}
