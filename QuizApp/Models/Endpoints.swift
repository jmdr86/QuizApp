import Foundation

private let urlBase = "https://quiz.dit.upm.es"
private let token = "da4e1846a63794fb00763b1f9393cfe0"

struct Endpoints {

    static func random10() throws(QuizzesModelError) -> URL {
        let surl = "\(urlBase)/api/quizzes/random10?token=\(token)"
        guard let url = URL(string: surl) else {
            throw QuizzesModelError.internalError(msg: "URL incorrecto: \(surl)")
        }
        return url
    }

    static func check(quizId: Int, answer: String) throws(QuizzesModelError) -> URL {
        guard let escapedAnswed = answer.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            throw QuizzesModelError.internalError(msg: "No puedo procesar respuesta")
        }
        
        let surl = "\(urlBase)/api/quizzes/\(quizId)/check?answer=\(escapedAnswed)&token=\(token)"
        
        guard let url = URL(string: surl) else {
            throw QuizzesModelError.internalError(msg: "URL incorrecto: \(surl)")
        }
        return url
    }
}