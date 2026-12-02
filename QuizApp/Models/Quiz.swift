import Foundation

struct Quiz: Identifiable {
    let id: Int
    let question: String
    let authorName: String
    let authorPhotoURL: URL?
    let attachmentURL: URL?
    var favourite: Bool
}