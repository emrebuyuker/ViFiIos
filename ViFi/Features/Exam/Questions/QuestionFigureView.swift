import UIKit

/// A question figure, downloaded only once it reaches the screen (`didMoveToWindow`) through `RemoteFileLoader`.
/// The placeholder keeps the figure's aspect ratio (or 3:2 when unknown), so the card does not jump on load.
/// A tap on the figure or on the "Büyüt" hint below it opens it full screen (`onOpen`); the hint sits outside the
/// figure so it never covers exam content.
final class QuestionFigureView: UIView {
    /// Called with the loaded image when the figure is tapped.
    var onOpen: ((UIImage) -> Void)?

    /// The white page behind the image.
    private let page = UIView()
    private let hint = UIStackView()
    private let imageView = UIImageView()
    private let spinner = UIActivityIndicatorView(style: .medium)
    private let failureLabel = UILabel()
    private let url: URL?
    private let loader: any RemoteFileLoading
    private var task: Task<Void, Never>?

    init(figure: QuestionFigure, number: Int, url: URL?, loader: any RemoteFileLoading, hintFont: UIFont) {
        self.url = url
        self.loader = loader
        super.init(frame: .zero)
        // Opaque white like an exam page.
        page.backgroundColor = .white
        page.isOpaque = true
        page.layer.cornerRadius = 8
        page.clipsToBounds = true
        configureHint(font: hintFont)
        for view in [page, hint] {
            view.translatesAutoresizingMaskIntoConstraints = false
            addSubview(view)
        }

        isAccessibilityElement = true
        accessibilityTraits = .image
        accessibilityLabel = String(localized: "Şekil \(number)")
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(open)))

        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        page.addSubview(imageView)
        spinner.color = .darkGray
        spinner.translatesAutoresizingMaskIntoConstraints = false
        page.addSubview(spinner)
        failureLabel.text = String(localized: "Şekil yüklenemedi")
        failureLabel.font = .preferredFont(forTextStyle: .footnote)
        failureLabel.textColor = .darkGray
        failureLabel.textAlignment = .center
        failureLabel.numberOfLines = 0
        failureLabel.isHidden = true
        failureLabel.translatesAutoresizingMaskIntoConstraints = false
        page.addSubview(failureLabel)

        let ratio: CGFloat
        if let width = figure.width, let height = figure.height, width > 0, height > 0 {
            ratio = CGFloat(height) / CGFloat(width)
        } else {
            ratio = 2.0 / 3.0
        }
        NSLayoutConstraint.activate([
            page.topAnchor.constraint(equalTo: topAnchor),
            page.leadingAnchor.constraint(equalTo: leadingAnchor),
            page.trailingAnchor.constraint(equalTo: trailingAnchor),
            page.heightAnchor.constraint(equalTo: page.widthAnchor, multiplier: min(max(ratio, 0.1), 2)),
            hint.topAnchor.constraint(equalTo: page.bottomAnchor, constant: 6),
            hint.trailingAnchor.constraint(equalTo: trailingAnchor),
            hint.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor),
            hint.bottomAnchor.constraint(equalTo: bottomAnchor),
            imageView.topAnchor.constraint(equalTo: page.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: page.bottomAnchor),
            imageView.leadingAnchor.constraint(equalTo: page.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: page.trailingAnchor),
            spinner.centerXAnchor.constraint(equalTo: page.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: page.centerYAnchor),
            failureLabel.centerYAnchor.constraint(equalTo: page.centerYAnchor),
            failureLabel.leadingAnchor.constraint(equalTo: page.leadingAnchor, constant: 8),
            failureLabel.trailingAnchor.constraint(equalTo: page.trailingAnchor, constant: -8),
        ])
    }

    /// "Büyüt" with a magnifier, in the secondary colour.
    private func configureHint(font: UIFont) {
        let icon = UIImageView(image: UIImage(
            systemName: "plus.magnifyingglass", withConfiguration: UIImage.SymbolConfiguration(font: font)
        ))
        icon.tintColor = .secondaryLabel
        let label = UILabel()
        label.text = String(localized: "Büyüt")
        label.font = font
        label.textColor = .secondaryLabel
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        hint.alpha = 0
        hint.spacing = 4
        hint.alignment = .center
        hint.addArrangedSubview(icon)
        hint.addArrangedSubview(label)
    }

    @objc private func open() {
        guard let image = imageView.image else { return }
        onOpen?(image)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    deinit {
        task?.cancel()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard window != nil, imageView.image == nil, task == nil else { return }
        load()
    }

    private func load() {
        guard let url else {
            showFailure()
            return
        }
        failureLabel.isHidden = true
        spinner.startAnimating()
        let loader = loader
        task = Task { [weak self] in
            let image = try? await loader.image(from: url, maxPixelSize: 1600)
            guard !Task.isCancelled, let self else { return }
            self.task = nil
            self.spinner.stopAnimating()
            if let image {
                self.show(image)
            } else {
                self.showFailure()
            }
        }
    }

    /// Only a loaded figure offers to open; the hint keeps its space before that, so the card does not jump.
    private func show(_ image: UIImage) {
        imageView.image = image
        hint.alpha = 1
        accessibilityTraits = [.image, .button]
        accessibilityHint = String(localized: "Şekli tam ekran açar")
    }

    private func showFailure() {
        spinner.stopAnimating()
        failureLabel.isHidden = false
    }
}
