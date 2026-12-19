import UIKit

protocol MediaHomeViewControllerCoordinator: AnyObject {
    func showAudioPlayer()
    func showYouTubePlayer()
    func showAudioRecorder()
}

final class MediaHomeViewController: UIViewController {

    weak var coordinator: MediaHomeViewControllerCoordinator?

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = L10n.tr("nav.media")
        label.font = .systemFont(ofSize: 28, weight: .bold)
        label.textAlignment = .center
        label.textColor = AppTheme.Color.textPrimary
        return label
    }()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = L10n.tr("media.subtitle")
        label.font = .systemFont(ofSize: 16)
        label.textColor = AppTheme.Color.textSecondary
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    private lazy var audioButton = CustomButton(
        title: L10n.tr("action.audio_player"),
        backgroundColor: AppTheme.Color.primaryButton
    ) { [weak self] in
        self?.coordinator?.showAudioPlayer()
    }

    private lazy var videoButton = CustomButton(
        title: L10n.tr("action.youtube_video"),
        backgroundColor: AppTheme.Color.negativeButton
    ) { [weak self] in
        self?.coordinator?.showYouTubePlayer()
    }

    private lazy var recorderButton = CustomButton(
        title: L10n.tr("action.voice_recording"),
        backgroundColor: AppTheme.Color.accentButton
    ) { [weak self] in
        self?.coordinator?.showAudioRecorder()
    }

    private lazy var stackView: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [
            titleLabel,
            subtitleLabel,
            audioButton,
            videoButton,
            recorderButton
        ])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Media"
        view.backgroundColor = AppTheme.Color.background
        setupUI()
    }

    private func setupUI() {
        view.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            audioButton.heightAnchor.constraint(equalToConstant: 52),
            videoButton.heightAnchor.constraint(equalToConstant: 52),
            recorderButton.heightAnchor.constraint(equalToConstant: 52)
        ])
    }
}
