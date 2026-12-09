import Foundation

struct Quiz: Identifiable, Equatable {
    let id: Int
    let question: String
    let authorName: String
    let authorPhotoURL: URL?
    let attachmentURL: URL?
    var favourite: Bool
}