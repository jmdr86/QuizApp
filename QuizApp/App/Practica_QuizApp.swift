import SwiftUI

@main
struct Practica_QuizApp: App {
    @State var quizzesModel = QuizzesModel()

    var body: some Scene {
        WindowGroup {
            QuizzesListView()
                .environment(quizzesModel)
        }
    }
}