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

    @State private var attachmentScale: CGFloat = 1
    @State private var attachmentAngle: Double = 0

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
                    checkAnswer()
                }

            if checking {
                ProgressView()
            } else {
                Button {
                    checkAnswer()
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
                .scaleEffect(attachmentScale)
                .rotationEffect(.degrees(attachmentAngle))
                .onTapGesture(count: 2) {
                    withAnimation(.easeIn(duration: 0.5)) {
                        attachmentScale = 0
                        attachmentAngle += 180
                    } completion: {
                        Task {
                            await fetchAnswer()
                            withAnimation(.spring(response: 0.9, dampingFraction: 0.6, blendDuration: 0)) {
                                attachmentScale = 1
                                attachmentAngle += 180
                            }
                        }
                    }
                }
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
                .frame(width: 40, height: 40)
                .contextMenu {
                    Button("Limpiar 🧹") {
                        answer = ""
                    }
                    Button("Solución 🧙") {
                        withAnimation(.easeIn(duration: 0.5)) {
                            attachmentScale = 0
                            attachmentAngle += 180
                        } completion: {
                            Task {
                                await fetchAnswer()
                                withAnimation(.spring(response: 0.9, dampingFraction: 0.6, blendDuration: 0)) {
                                    attachmentScale = 1
                                    attachmentAngle += 180
                                }
                            }
                        }
                    }
                }
        }
    }

    // MARK: - Lógica de comprobación, solución y favoritos

    func toggleFavourite() {
        Task {
            do {
                try await quizzesModel.toggleFavourite(quiz.id)
            } catch {
                self.error = error
            }
        }
    }

    func checkAnswer() {
        Task {
            checking = true
            defer { checking = false }
            do {
                checkResult = try await quizzesModel.checkAnswer(quizId: quiz.id, answer: answer)
                if checkResult {
                    quizzesModel.addSolved(quizId: quiz.id)
                }
                showingAlert = true
            } catch {
                self.error = error
            }
        }
    }

    func fetchAnswer() async {
        do {
            answer = try await quizzesModel.answer(quizId: quiz.id)
        } catch {
            self.error = error
        }
    }
}