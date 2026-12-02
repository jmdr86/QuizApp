import Foundation

struct Quiz: Identifiable {
    let id: Int
    let question: String
    let authorName: String
    let authorPhotoURL: URL?
    let attachmentURL: URL?
    var favourite: Bool
}

struct QuizDTO: Codable {
    let id: Int
    let question: String
    let author: Author?
    let attachment: Attachment?
    let favourite: Bool

    struct Author: Codable {
        let isAdmin: Bool?
        let username: String?
        let profileName: String?
        let photo: Attachment?
    }

    struct Attachment: Codable {
        let mime: String?
        let url: URL?
    }
}

extension QuizDTO {
    func toQuiz() -> Quiz {
        Quiz(
            id: id,
            question: question,
            authorName: author?.username ?? author?.profileName ?? "Desconocido",
            authorPhotoURL: author?.photo?.url,
            attachmentURL: attachment?.url,
            favourite: favourite
        )
    }
}