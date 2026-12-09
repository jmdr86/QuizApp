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

    // Función para cambiar el valor de favourite de un quiz
    // Devuelve el valor asignado
    func toggleFavourite(_ quizId: Int) async throws {
        guard let index = quizzes.firstIndex(where: { $0.id == quizId }) else {
            throw QuizzesModelError.internalError(msg: "No existe en modelo")
        }

        var newValue = !quizzes[index].favourite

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

        quizzes[index].favourite = newValue
    }
}
