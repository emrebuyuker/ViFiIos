import OSLog
import SwiftUI

/// The pages of an image exam full screen on black: swipe between pages, pinch or double-tap to zoom,
/// tap to hide the controls. Presented with `.fullScreenCover`.
struct FullScreenPagerView: View {
    let document: ExamDocument

    @Environment(AppEnvironment.self) private var environment
    @Environment(\.dismiss) private var dismiss
    @Environment(\.displayScale) private var displayScale
    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverEnabled
    @State private var selection: Int
    @State private var isChromeHidden = false
    @State private var screenLength: CGFloat = 0
    /// A frozen snapshot of the list's page images, shown until the sharper full-screen version loads.
    /// Held in `@State` so later changes to the presenter's live dictionary cannot empty it mid-viewing.
    @State private var previews: [Int: UIImage]

    init(
        document: ExamDocument,
        initialPage: Int = 0,
        previews: [Int: UIImage] = [:]
    ) {
        self.document = document
        _previews = State(initialValue: previews)
        let lastPage = max(document.fileURLs.count - 1, 0)
        _selection = State(initialValue: min(max(initialPage, 0), lastPage))
    }

    var body: some View {
        pager
            // Cover the pages while recording and flash a notice on screenshot; the chrome stays above it.
            .screenCaptureProtection()
            .appSwitcherCover()
            .background(Color.black.ignoresSafeArea())
            .overlay(alignment: .top) {
                if showsChrome {
                    topBar
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .onGeometryChange(for: CGFloat.self) { proxy in
                max(proxy.size.width, proxy.size.height)
            } action: { length in
                screenLength = length
            }
            .statusBarHidden()
            .persistentSystemOverlays(showsChrome ? .automatic : .hidden)
            .environment(\.colorScheme, .dark)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("viewer.fullscreen")
            .accessibilityAction(.escape) { dismiss() }
            .onAppear { environment.analytics.track(.screenView(name: "ExamViewer")) }
    }

    // MARK: - Pager

    private var pageCount: Int { document.fileURLs.count }

    /// VoiceOver users always get the controls: a hidden close button would trap them.
    private var showsChrome: Bool { !isChromeHidden || isVoiceOverEnabled }

    /// Twice the screen's longest side in pixels, so zoomed text stays sharp, capped to bound memory.
    /// The longest side does not change on rotation, so rotating never triggers another decode.
    private var maxPixelSize: CGFloat {
        guard screenLength > 0 else { return 0 }
        let pixels = screenLength * displayScale * 2
        return min((pixels / 256).rounded(.up) * 256, Self.maxDecodedPixelSize)
    }

    private static let maxDecodedPixelSize: CGFloat = 4096

    private var pager: some View {
        TabView(selection: $selection) {
            ForEach(document.fileURLs.indices, id: \.self) { index in
                ZoomablePage(
                    url: document.fileURLs[index],
                    pageNumber: index + 1,
                    preview: previews[index],
                    maxPixelSize: maxPixelSize,
                    isCurrent: index == selection,
                    onSingleTap: toggleChrome
                )
                .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .ignoresSafeArea()
    }

    private func toggleChrome() {
        withAnimation(.easeInOut(duration: 0.2)) {
            isChromeHidden.toggle()
        }
    }

    // MARK: - Controls

    private var topBar: some View {
        ZStack {
            pageCounter

            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .viewerControlLabel()
                }
                .viewerSurface(in: Circle(), interactive: true)
                .accessibilityLabel("Kapat")
                .accessibilityShowsLargeContentViewer()
                .accessibilityIdentifier("viewer.close")

                Spacer(minLength: 0)
            }
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 16)
        .padding(.top, 8)
        // The glass controls are fixed 44 pt circles; larger text is offered via the large content viewer.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private var pageCounter: some View {
        Text("\(selection + 1) / \(pageCount)")
            .font(.subheadline.weight(.semibold))
            .monospacedDigit()
            .contentTransition(.numericText())
            .padding(.horizontal, 16)
            .frame(minHeight: 36)
            .viewerSurface(in: Capsule())
            .animation(.snappy, value: selection)
            .accessibilityShowsLargeContentViewer()
            .accessibilityIdentifier("viewer.counter")
    }
}

// MARK: - Page

/// One page of the pager: shows the list preview at once, then a sharper, zoomable version.
/// The sharp image is released when the page scrolls off screen, so only visible pages hold one.
private struct ZoomablePage: View {
    let url: URL
    let pageNumber: Int
    let preview: UIImage?
    let maxPixelSize: CGFloat
    let isCurrent: Bool
    let onSingleTap: () -> Void

    @Environment(AppEnvironment.self) private var environment
    @State private var image: UIImage?
    @State private var loadedPixelSize: CGFloat = 0
    @State private var errorMessage: String?
    @State private var attempt = 0

    var body: some View {
        ZStack {
            if let displayed = image ?? preview {
                ZoomableImageView(
                    image: displayed,
                    isActive: isCurrent,
                    imageDescription: String(localized: "Sayfa \(pageNumber)"),
                    onSingleTap: onSingleTap
                )
            } else {
                // Same tap target as an image page, so hidden controls can always be brought back.
                // The retry button inside `failure` still wins over this ancestor gesture. Not a button for
                // VoiceOver: the controls are never hidden while it runs, so there is nothing to toggle.
                // swiftlint:disable:next accessibility_trait_for_button
                Group {
                    if let errorMessage {
                        failure(message: errorMessage)
                    } else {
                        ProgressView()
                            .controlSize(.large)
                            .tint(.white)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(.rect)
                .onTapGesture(perform: onSingleTap)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(.rect)
        // `isCurrent` is part of the id so a neighbour that was only prefetched (or skipped on cellular)
        // reloads for real the moment it becomes the page on screen.
        .task(id: LoadRequest(url: url, pixelSize: maxPixelSize, attempt: attempt, isCurrent: isCurrent)) { [maxPixelSize, isCurrent] in
            await loadImage(maxPixelSize: maxPixelSize, speculative: !isCurrent)
        }
        .onDisappear(perform: releaseImage)
    }

    private func failure(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text("Sayfa yüklenemedi")
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button {
                attempt += 1
            } label: {
                Text("Tekrar Dene")
                    .foregroundStyle(.black)
            }
            .buttonStyle(.borderedProminent)
        }
        .foregroundStyle(.white)
        .padding(32)
        .frame(maxWidth: 420)
    }

    /// Loads the page. A neighbour (`speculative`) prefetch warms the cache on unmetered networks and is
    /// silently skipped otherwise; the page the user is on (`speculative == false`) always loads and surfaces
    /// errors.
    private func loadImage(maxPixelSize: CGFloat, speculative: Bool) async {
        guard maxPixelSize > 0, image == nil || loadedPixelSize < maxPixelSize else { return }
        if !speculative {
            errorMessage = nil
        }
        do {
            let loaded = try await environment.fileLoader.image(from: url, maxPixelSize: maxPixelSize, speculative: speculative)
            // Cancelled because the page left the screen: do not keep a large image for it.
            guard !Task.isCancelled else { return }
            image = loaded
            loadedPixelSize = maxPixelSize
        } catch {
            guard !Task.isCancelled, !(error is CancellationError) else { return }
            // A skipped neighbour prefetch (e.g. on cellular) is expected; it loads for real when swiped to.
            guard !speculative else { return }
            Logger.files.error("Full-screen page \(pageNumber) failed: \(error.localizedDescription, privacy: .public)")
            // With a preview on screen the page stays readable; only an empty page shows the error.
            errorMessage = error.userMessage
        }
    }

    private func releaseImage() {
        // Evict the large full-screen bitmap from the shared cache too, not just this view's state: otherwise
        // closed pages keep occupying the decoded-image budget and thrash the small list thumbnails.
        if loadedPixelSize > 0 {
            environment.fileLoader.releaseImage(from: url, maxPixelSize: loadedPixelSize)
        }
        image = nil
        loadedPixelSize = 0
    }
}

private struct LoadRequest: Hashable {
    let url: URL
    let pixelSize: CGFloat
    let attempt: Int
    let isCurrent: Bool
}

// MARK: - Viewer chrome

extension View {
    /// A translucent floating surface for controls over content: Liquid Glass on iOS 26, a material before.
    /// Shared by the exam viewers.
    @ViewBuilder
    func viewerSurface(in shape: some Shape, interactive: Bool = false) -> some View {
        if #available(iOS 26.0, *) {
            glassEffect(.regular.interactive(interactive), in: shape)
        } else {
            background(.regularMaterial, in: shape)
        }
    }
}

extension View {
    /// The 44 pt icon of a round viewer control. Shared by the exam viewers.
    func viewerControlLabel() -> some View {
        font(.body.weight(.semibold))
            .frame(width: 44, height: 44)
            .contentShape(.circle)
    }
}

#if DEBUG
#Preview {
    FullScreenPagerView(document: ExamPreviewFixtures.imagesDocument, initialPage: 1)
        .environment(AppEnvironment.mock())
        .environment(Router())
}
#endif
