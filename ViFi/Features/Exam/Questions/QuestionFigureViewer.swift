import SwiftUI

/// A question figure opened by a tap on it (`QuestionFigureView`).
struct OpenedFigure: Identifiable {
    let id = UUID()
    /// 1-based position of the figure in its question.
    let number: Int
    let image: UIImage
}

/// One question figure full screen on black: pinch or double-tap to zoom. Presented with `.fullScreenCover`.
///
/// The figure is exam content, so it is drawn by `ZoomableImageView`, which hosts its scroll view inside a
/// `CaptureShieldedView`; the recording and app switcher covers apply as in `FullScreenPagerView`.
struct QuestionFigureViewer: View {
    let figure: OpenedFigure

    @Environment(AppEnvironment.self) private var environment
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZoomableImageView(image: figure.image, imageDescription: String(localized: "Şekil \(figure.number)"))
            .ignoresSafeArea()
            .screenCaptureProtection()
            .appSwitcherCover()
            .background(Color.black.ignoresSafeArea())
            .overlay(alignment: .topLeading) { closeButton }
            .statusBarHidden()
            .environment(\.colorScheme, .dark)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("questions.figureViewer")
            .accessibilityAction(.escape) { dismiss() }
            .onAppear { environment.analytics.track(.screenView(name: "QuestionFigure")) }
    }

    private var closeButton: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "xmark")
                .viewerControlLabel()
        }
        // A dark disc instead of glass: a zoomed figure is white under the button, where glass and its icon vanish.
        .background(Color.black.opacity(0.7), in: Circle())
        .foregroundStyle(.white)
        .padding(.horizontal, 16)
        .padding(.top, 8)
        // A fixed 44 pt circle; larger text is offered via the large content viewer.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityLabel("Kapat")
        .accessibilityShowsLargeContentViewer()
        .accessibilityIdentifier("questions.figureViewer.close")
    }
}

#if DEBUG
#Preview {
    QuestionFigureViewer(figure: OpenedFigure(number: 1, image: UIImage(systemName: "triangle") ?? UIImage()))
        .environment(AppEnvironment.mock())
}
#endif
