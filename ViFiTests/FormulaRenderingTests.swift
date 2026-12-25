import SwiftMath
import Testing
import UIKit
@testable import ViFi

/// Faz 0.5 compatibility probe for SwiftMath (4.2.0 formula rendering): the formulas the sample questions use parse
/// and lay out, and the label can sit inside the capture shield like every exam surface (`CaptureShieldedView`).
@MainActor
@Suite("Formula rendering (SwiftMath)")
struct FormulaRenderingTests {
    /// The LaTeX between `$…$` / `$$…$$` delimiters of a Markdown + LaTeX string.
    private func formulas(in text: String) -> [String] {
        text.replacingOccurrences(of: "$$", with: "$")
            .components(separatedBy: "$")
            .enumerated()
            .filter { $0.offset.isMultiple(of: 2) == false }
            .map(\.element)
            .filter { !$0.isEmpty }
    }

    @Test("Every formula in the sample questions parses and has a size")
    func sampleFormulasRender() {
        let questions = MockExamQuestionReader.sampleQuestions(examId: "probe")
        let texts = questions.flatMap { [$0.text, $0.answer.text] + $0.solution + $0.choices.map(\.text) }
        let latex = texts.flatMap(formulas(in:))
        #expect(latex.count >= 10)
        for formula in latex {
            let label = MTMathUILabel()
            label.fontSize = 17
            label.latex = formula
            #expect(label.error == nil, "\(formula)")
            #expect(label.intrinsicContentSize.width > 0, "\(formula)")
        }
    }

    @Test("Every LaTeX compatibility case typesets once normalized")
    func normalizedFormulasRender() {
        // `\varnothingx` is the case that must stay untouched (not a table command), so it cannot render.
        let latex = LatexCompatibilityTests.cases
            .filter { !$0.input.contains("varnothingx") }
            .map { LatexCompatibility.normalize($0.input) }
            .flatMap(formulas(in:))
        #expect(latex.count >= 10)
        for formula in latex {
            let label = MTMathUILabel()
            label.fontSize = 17
            label.latex = formula
            #expect(label.error == nil, "\(formula)")
        }
    }

    @Test("Each command in the table is one SwiftMath cannot typeset, so the table stays minimal")
    func tableCommandsAreUnsupported() {
        for entry in LatexCompatibility.replacements {
            let label = MTMathUILabel()
            label.latex = "\\\(entry.command)(x)"
            #expect(label.error != nil, "SwiftMath now supports \\\(entry.command); drop it from the table")
        }
    }

    @Test("A formula wider than the line wraps in its paragraph as pieces; nothing scrolls sideways")
    func wideFormulaWraps() {
        let formula = #"$B = \{\emptyset, X \times Y, \{(a,k), (a,m)\}, \{(b,k), (b,m), (c,k), (c,m)\}\}$"#
        let style = FormulaText.Style(font: .systemFont(ofSize: 17), color: .label)
        func attachments(in views: [UIView]) -> [NSTextAttachment] {
            views.compactMap { ($0 as? UILabel)?.attributedText }.flatMap { text in
                var found: [NSTextAttachment] = []
                text.enumerateAttribute(.attachment, in: NSRange(location: 0, length: text.length)) { value, _, _ in
                    if let attachment = value as? NSTextAttachment { found.append(attachment) }
                }
                return found
            }
        }

        let unlimited = FormulaText.views(for: "Taban \(formula) bulunur.", style: style)
        #expect(unlimited.count == 1)
        #expect(attachments(in: unlimited).count == 1)

        let narrow = FormulaText.views(for: "Taban \(formula) bulunur.", style: style, lineWidth: 200)
        #expect(narrow.count == 1, "one paragraph, wrapping")
        #expect(!narrow.contains { $0 is UIScrollView })
        let pieces = attachments(in: narrow)
        #expect(pieces.count == MathLineBreaker.pieces(String(formula.dropFirst().dropLast())).count)
        #expect(pieces.count > 1)
        #expect(pieces.allSatisfy { $0.bounds.width <= 200 })

        let display = FormulaText.views(for: "$" + formula + "$", style: style, lineWidth: 200)
        #expect(display.count == 1)
        #expect(display.first is UILabel, "a wide display formula wraps as centered lines")
        let fitting = FormulaText.views(for: "$$x = 1$$", style: style, lineWidth: 200)
        #expect(fitting.first is DisplayMathView)

        let short = FormulaText.views(for: "Sonuç $x = 1$ olur.", style: style, lineWidth: 200)
        #expect(attachments(in: short).count == 1)
    }

    private let body17 = FormulaText.Style(font: .systemFont(ofSize: 17), color: .label)

    /// The paragraphs of `text`, as drawn.
    private func paragraphs(_ text: String, lineWidth: CGFloat = 2000) -> [NSAttributedString] {
        FormulaText.views(for: text, style: body17, lineWidth: lineWidth).compactMap { ($0 as? UILabel)?.attributedText }
    }

    private func isBold(_ text: NSAttributedString, at word: String) -> Bool {
        let range = (text.string as NSString).range(of: word)
        guard range.location != NSNotFound else { return false }
        let font = text.attribute(.font, at: range.location, effectiveRange: nil) as? UIFont
        return font?.fontDescriptor.symbolicTraits.contains(.traitBold) == true
    }

    @Test("Bold that wraps a formula is applied instead of printing its asterisks", arguments: [
        "sızıntı miktarını **m$^3$** cinsinden bulunuz",
        "sonuç **$P_{max} = 14.4$ t** olur",
        "**Sonuç: $x = 1$ ve $y = 2$ bulunur.** Devam",
        "**önce $$x = 1$$ sonra** düz"
    ])
    func boldAroundFormula(text: String) {
        let drawn = paragraphs(text)
        #expect(!drawn.isEmpty)
        #expect(drawn.allSatisfy { !$0.string.contains("*") }, "\(drawn.map(\.string))")
    }

    @Test("Only the words inside the bold span are bold")
    func boldSpanLimits() throws {
        let drawn = try #require(paragraphs("sonuç **$P = 14.4$ ton** olur").first)
        #expect(isBold(drawn, at: "ton"))
        #expect(!isBold(drawn, at: "sonuç"))
        #expect(!isBold(drawn, at: "olur"))
    }

    @Test("A lone asterisk between formulas stays text")
    func loneAsterisk() throws {
        let drawn = try #require(paragraphs("$a$ * $b$ çarpımı").first)
        #expect(drawn.string.contains("*"))
    }

    @Test("A backtick used as an apostrophe stays text, also across a formula")
    func strayBacktick() throws {
        let drawn = try #require(paragraphs("Hidrojen $H_2O$`ya, karbon $CO_2$`e dönüşür").first)
        #expect(drawn.string.filter { $0 == "`" }.count == 2)
    }

    @Test("A decimal comma is not spaced like a separator")
    func decimalComma() {
        func width(_ latex: String) -> CGFloat {
            let label = MTMathUILabel()
            label.fontSize = 17
            label.latex = latex
            #expect(label.error == nil, "\(latex)")
            return label.intrinsicContentSize.width
        }
        let separator = width("4,39")
        let decimal = width(FormulaText.typesettable("4{,}39"))
        // A thin space (3/18 em) narrower; the two must differ only by it.
        #expect(abs(separator - decimal - 17 * 3 / 18) < 0.5, "\(separator) \(decimal)")
        #expect(FormulaText.typesettable("(1,2)") == "(1,2)", "a separator keeps its space")
    }

    @Test("Decimal commas typeset wherever they appear", arguments: [
        "x^{0{,}5}", "\\frac{4{,}39}{2{,}1}", "\\mathrm{4{,}39}", "\\text{4{,}39 m}", "\\mathbf{4{,}39}", "4{,}x", "-1{,}5 + 2{,}5"
    ])
    func decimalCommaContexts(latex: String) {
        let label = MTMathUILabel()
        label.latex = FormulaText.typesettable(latex)
        #expect(label.error == nil)
        #expect(label.intrinsicContentSize.width > 0)
    }

    @Test("The lines of a wrapped display formula are spaced apart")
    func wrappedDisplaySpacing() throws {
        let formula = #"$$S = H_0 \frac{C_r}{1+e_0} \log \frac{\sigma_c}{\sigma_0} + H_0 \frac{C_c}{1+e_0} \log \frac{\sigma_0 + \Delta\sigma}{\sigma_c}$$"#
        let drawn = try #require(paragraphs(formula, lineWidth: 250).first)
        let paragraph = drawn.attribute(.paragraphStyle, at: 0, effectiveRange: nil) as? NSParagraphStyle
        #expect((paragraph?.lineSpacing ?? 0) >= 5)
    }

    @Test("Every piece of the sample formulas typesets on its own")
    func piecesTypeset() {
        let samples = [
            #"B = \{\emptyset, X \times Y, \{(a,k), (a,m)\}, \{(b,k), (b,m), (c,k), (c,m)\}\}"#,
            #"\Im_1 \times \Im_2 = \{\emptyset, \{(a,k)\}, \{(b,k), (c,k)\}\}"#,
            #"f(x) = x^3 - 2x^2 + \frac{1}{x} - \sqrt{x+1} \leq 10"#,
            #"\int_0^{\pi/2} \frac{dx}{2 + \cos x} = \frac{\pi}{3\sqrt{3}}"#
        ]
        for sample in samples {
            for piece in MathLineBreaker.pieces(sample) {
                let label = MTMathUILabel()
                label.latex = piece
                #expect(label.error == nil, "\(piece)")
            }
        }
    }

    @Test("Malformed LaTeX reports an error instead of crashing")
    func malformedFormula() {
        let label = MTMathUILabel()
        label.latex = "\\frac{1}{"
        #expect(label.error != nil)
    }

    @Test("A formula label can be the content of the capture shield")
    func formulaInsideShield() {
        let label = MTMathUILabel()
        label.latex = "\\int_0^1 x^2 \\, dx"
        let container = CaptureShieldedView(content: label)
        container.frame = CGRect(x: 0, y: 0, width: 320, height: 80)
        container.layoutIfNeeded()

        #expect(container.isShielded)
        #expect(container.content === label)
        #expect(label.frame.width > 0)
    }
}
