import SwiftUI
import Testing
import UIKit
@testable import ViFi

/// The UIKit question surface: it lives inside the capture shield, grows with its content and speaks `speech`.
@MainActor
@Suite("QuestionContentView")
struct QuestionContentViewTests {
    private let loader = RemoteFileLoader()

    private func shielded(_ question: ExamQuestion, revealed: Bool, width: CGFloat = 340) -> CaptureShieldedView<QuestionContentView> {
        let container = CaptureShieldedView(content: QuestionContentView())
        container.content.configure(question: question, isAnswerRevealed: revealed, figureURLs: [], loader: loader)
        container.frame = CGRect(x: 0, y: 0, width: width, height: container.content.height(fitting: width))
        container.layoutIfNeeded()
        return container
    }

    private func question(
        text: String = "$x$ kaçtır?", speech: String = "x kaçtır?", choices: [QuestionChoice] = [],
        answer: QuestionAnswer = QuestionAnswer(text: "$1$", choice: nil, speech: "bir")
    ) -> ExamQuestion {
        ExamQuestion(
            id: "e-001", examId: "e", order: 1, label: "1", text: text, speech: speech, choices: choices, figures: [],
            answer: answer, solution: ["$x = 1$"], topics: [], difficulty: 1, confidence: nil, needsReview: false,
            updatedAt: nil
        )
    }

    @Test("The question surface is flagged by the capture shield")
    func insideShield() {
        let container = shielded(question(), revealed: false)

        #expect(container.isShielded)
        #expect(container.content.isOpaque)
    }

    @Test("Revealing the answer makes the card taller")
    func revealGrows() {
        let content = QuestionContentView()
        content.configure(question: question(), isAnswerRevealed: false, figureURLs: [], loader: loader)
        let hidden = content.height(fitting: 340)
        content.configure(question: question(), isAnswerRevealed: true, figureURLs: [], loader: loader)
        let revealed = content.height(fitting: 340)

        #expect(hidden > 0)
        #expect(revealed > hidden)
    }

    @Test("VoiceOver reads the stored speech, never the LaTeX")
    func speech() {
        let sample = question(
            text: "$\\frac{1}{2}$ kaçtır?", speech: "bir bölü iki kaçtır?",
            choices: [QuestionChoice(label: "A", text: "$x = 1$")],
            answer: QuestionAnswer(text: "$\\frac{1}{2}$", choice: "A", speech: "yarım")
        )

        let spoken = QuestionContentView.questionSpeech(sample)
        let answer = QuestionContentView.answerSpeech(sample)

        #expect(spoken.hasPrefix("bir bölü iki kaçtır?"))
        #expect(!spoken.contains("\\frac"))
        #expect(answer.contains("yarım"))
        #expect(!answer.contains("\\frac"))
        #expect(answer.contains("yapay zekâ"))
    }

    @Test("Without answer speech the answer text is read without delimiters")
    func answerSpeechFallback() {
        let sample = question(text: "Soru", speech: "", answer: QuestionAnswer(text: "$x = 3$", choice: nil, speech: nil))

        #expect(QuestionContentView.answerSpeech(sample).contains("x = 3"))
        #expect(!QuestionContentView.answerSpeech(sample).contains("$"))
        #expect(QuestionContentView.questionSpeech(sample).hasPrefix("Soru"))
    }

    @Test("Every sample formula and a malformed one lay out without crashing")
    func sampleQuestionsLayOut() {
        let samples = MockExamQuestionReader.sampleQuestions(examId: "probe")
        let broken = question(text: "Bozuk $\\frac{1}{$ ve $$\\unknowncmd{$$ metin")

        for sample in samples + [broken] {
            let container = shielded(sample, revealed: true)
            #expect(container.frame.height > 0)
        }
    }

    private func labels(in view: UIView) -> [UILabel] {
        if let label = view as? UILabel { return [label] }
        return view.subviews.flatMap { labels(in: $0) }
    }

    @Test("The first layout keeps every line: a wrapped choice is never cut (KARAYOLU 2013 BÜTÜNLEME, 3)")
    func firstLayoutKeepsEveryLine() {
        let sample = question(
            text: "80 km/sa hızla hareket eden bir otomobil önünde 50 km/sa hızla hareket eden bir kamyonu sollamaya "
                + "başladığı anda karşı yönden 80 km/sa hızla bir aracın geldiğini fark etmiştir. Bu durumla ilgili "
                + "olarak aşağıdakilerden hangisi doğrudur?",
            choices: [
                QuestionChoice(label: "A", text: "Sollama süresi 4.12 sn’dir."),
                QuestionChoice(label: "B", text: "Araçlar arası ara mesafe toplamları 48 m’dir."),
                QuestionChoice(label: "C", text: "Sollanma güvenle gerçekleşmez."),
                QuestionChoice(label: "D", text: "Sollama mesafesi 194 m’dir."),
                QuestionChoice(label: "E", text: "İkinci aracı sollama mesafesi 99 m’dir.")
            ]
        )

        for width in stride(from: CGFloat(300), through: 420, by: 10) {
            for label in labels(in: shielded(sample, revealed: false, width: width).content) {
                let needed = label.sizeThatFits(CGSize(width: label.bounds.width, height: .greatestFiniteMagnitude)).height
                #expect(label.bounds.height >= needed - 0.1, "\(label.text ?? "") at \(width)")
            }
        }
    }

    @Test("Each figure is its own accessibility element between the question and the answer")
    func figuresAreAccessible() throws {
        let sample = try #require(MockExamQuestionReader.sampleQuestions(examId: "probe").first { !$0.figures.isEmpty })
        let elements = try #require(shielded(sample, revealed: true).content.accessibilityElements as? [UIView])

        #expect(elements.count == 2 + sample.figures.count)
        let figure = try #require(elements[1] as? QuestionFigureView)
        #expect(figure.accessibilityIdentifier == "questions.figure.\(sample.order).1")
        #expect(figure.accessibilityTraits.contains(.image))
        #expect(figure.accessibilityLabel == "Şekil 1")
    }
}
