import Foundation

struct Quiz: Codable, Identifiable {
    let id: Int
    let question: String
    let author: Author?
    let attachment: Attachment?
    var favourite: Bool
}

struct Author: Codable {
    let id: Int
    let username: String?
    let profileName: String?
    let photo: Photo?
}

struct Attachment: Codable {
    let mime: String?
    let url: String
}

struct Photo: Codable {
    let mime: String?
    let url: String
}

struct CheckResult: Codable {
    let quizId: Int
    let answer: String
    let result: Bool
}
