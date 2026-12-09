import Foundation

struct CheckAnswerDTO: Codable {
    let quizId: Int
    let answer: String
    let result: Bool
}