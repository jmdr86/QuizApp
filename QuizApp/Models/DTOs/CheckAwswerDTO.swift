import Foundation

struct CheckAwswerDTO: Codable {
    let quizId: Int
    let answer: String
    let result: Bool
}