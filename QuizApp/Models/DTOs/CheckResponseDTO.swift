import Foundation

struct CheckResponseDTO: Codable {
    let quizId: Int
    let answer: String
    let result: Bool
}