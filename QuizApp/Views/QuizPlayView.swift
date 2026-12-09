import SwiftUI

struct QuizPlayView: View {
    let quiz: Quiz

    @Environment(\.verticalSizeClass) var verticalSizeClass
    @Environment(QuizzesModel.self) var quizzesModel: QuizzesModel

    @State private var answer: String = ""
    @State private var checking: Bool = false
    @State private var checkResult: Bool = false
    @State private var showingAlert: Bool = false
    @State private var error: Error? = nil

    var body: some View {
        VStack {
            title
            if verticalSizeClass == .regular {
                VStack {
                    responseInput
                    Spacer()
                    attachment
                        .padding(.all, 10)
                    Spacer()
                    author
                }
            } else {
                HStack {
                    VStack {
                        Spacer()
                        responseInput
                        Spacer()
                        author
                    }
                    attachment
                }
            }
        }
        .padding(.all, 10)
        .navigationTitle(Text("Play"))
        .navigationBarTitleDisplayMode(.inline)
        .alert(isPresented: $showingAlert) {
            Alert(
                title: Text(checkResult ? "¡Bien!" : "¡Oh no!"),
                message: Text(checkResult ? "Has acertado la respuesta 💖" : "Has fallado 💔"),
                dismissButton: .default(Text("OK"))
            )
        }
        .alert(error: $error) {
            Button("OK") { error = nil }
        }
    }

    // MARK: - Componentes modulares (Propiedades privadas)

    private var title: some View {
        HStack {
            Text(quiz.question)
                .lineLimit(4)
                .font(.largeTitle)
            Spacer()
            Button {
                toggleFavourite()
            } label: {
                Image(systemName: quiz.favourite ? "star.fill" : "star")
                    .foregroundColor(quiz.favourite ? .yellow : .gray)
                    .font(.title2)
                    .shadow(color: .black, radius: 8, x: 0, y: 0)
            }
        }
    }

    private var responseInput: some View {
        VStack(spacing: 12) {
            TextField("Escriba su respuesta...", text: $answer)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
                .onSubmit {
                    Task { await check() }
                }

            if checking {
                ProgressView()
            } else {
                Button {
                    Task { await check() }
                } label: {
                    Label("Comprobar", systemImage: "questionmark.circle.fill")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .disabled(answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }

    private var attachment: some View {
        GeometryReader { geometry in
            EasyAsyncImage(url: quiz.attachmentURL)
                .frame(width: geometry.size.width, height: geometry.size.height)
                .easyRoundedRectangle()
        }
    }

    private var author: some View {
        HStack {
            Spacer()
            Text(quiz.authorName)
                .font(.footnote)
                .foregroundColor(.secondary)
            EasyAsyncImage(url: quiz.authorPhotoURL)
                .easyCircle()
                .frame(width: 20, height: 20)
        }
    }

    // MARK: - Lógica de comprobación y favoritos

    func toggleFavourite() {
        Task {
            do {
                try await quizzesModel.toggleFavourite(quiz.id)
            } catch {
                self.error = error
            }
        }
    }

    func check() async {
        checking = true
        do {
            checkResult = try await quizzesModel.checkAnswer(quizId: quiz.id, answer: answer)
            showingAlert = true
        } catch {
            self.error = error
        }
        checking = false
    }
}