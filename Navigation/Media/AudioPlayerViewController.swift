import UIKit
import AVFoundation

final class AudioPlayerViewController: UIViewController {

    private struct Track {
        let title: String
        let resourceName: String
    }

    private let tracks: [Track] = [
        Track(title: "Aurora", resourceName: "MediaTrack1"),
        Track(title: "Pulse", resourceName: "MediaTrack2"),
        Track(title: "Orbit", resourceName: "MediaTrack3"),
        Track(title: "Neon", resourceName: "MediaTrack4"),
        Track(title: "Horizon", resourceName: "MediaTrack5")
    ]

    private var player: AVAudioPlayer?
    private var currentTrackIndex = 0
    private var trackButtons: [CustomButton] = []

    private let trackTitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 24, weight: .bold)
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    private let stateLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.textColor = AppTheme.Color.textSecondary
        label.font = .systemFont(ofSize: 15)
        return label
    }()

    private lazy var playPauseButton = CustomButton(
        title: L10n.tr("action.play"),
        backgroundColor: AppTheme.Color.positiveButton
    ) { [weak self] in
        self?.togglePlayPause()
    }

    private lazy var stopButton = CustomButton(
        title: "Stop",
        backgroundColor: AppTheme.Color.negativeButton
    ) { [weak self] in
        self?.stopPlayback()
    }

    private let trackButtonsStack = UIStackView()

    private lazy var controlsStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [playPauseButton, stopButton])
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 12
        return stack
    }()

    private lazy var mainStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [
            trackTitleLabel,
            stateLabel,
            controlsStack,
            trackButtonsStack
        ])
        stack.axis = .vertical
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Audio"
        view.backgroundColor = AppTheme.Color.background

        configureTrackButtons()
        setupUI()
        configureAudioSession()
        loadTrack(at: 0)
    }

    private func configureTrackButtons() {
        trackButtonsStack.axis = .vertical
        trackButtonsStack.spacing = 8
        trackButtonsStack.distribution = .fillEqually

        for index in tracks.indices {
            let button = CustomButton(
                title: L10n.format("media.track.indexed", index + 1, tracks[index].title),
                backgroundColor: AppTheme.Color.neutralButton
            ) { [weak self] in
                self?.selectTrack(at: index)
            }
            trackButtons.append(button)
            trackButtonsStack.addArrangedSubview(button)
        }
    }

    private func setupUI() {
        view.addSubview(mainStack)

        NSLayoutConstraint.activate([
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            mainStack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            playPauseButton.heightAnchor.constraint(equalToConstant: 52),
            stopButton.heightAnchor.constraint(equalToConstant: 52)
        ])

        trackButtons.forEach {
            $0.heightAnchor.constraint(equalToConstant: 44).isActive = true
        }
    }

    private func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
        } catch {
            stateLabel.text = L10n.format("media.audio.session_error", error.localizedDescription)
        }
    }

    private func loadTrack(at index: Int) {
        guard tracks.indices.contains(index) else { return }

        let track = tracks[index]
        guard let url = Bundle.main.url(forResource: track.resourceName, withExtension: "wav") else {
            stateLabel.text = L10n.format("media.audio.file_not_found", track.resourceName)
            player = nil
            updateUI()
            return
        }

        do {
            let newPlayer = try AVAudioPlayer(contentsOf: url)
            newPlayer.delegate = self
            newPlayer.prepareToPlay()
            player = newPlayer
            currentTrackIndex = index
            stateLabel.text = L10n.tr("media.ready_to_play")
            updateUI()
        } catch {
            player = nil
            stateLabel.text = L10n.format("media.audio.error", error.localizedDescription)
            updateUI()
        }
    }

    private func selectTrack(at index: Int) {
        let shouldContinuePlaying = player?.isPlaying == true
        player?.stop()
        loadTrack(at: index)

        if shouldContinuePlaying {
            player?.play()
            stateLabel.text = L10n.tr("action.playback")
            updateUI()
        }
    }

    private func togglePlayPause() {
        guard let player else { return }

        if player.isPlaying {
            player.pause()
            stateLabel.text = L10n.tr("media.paused")
        } else {
            if player.currentTime >= player.duration {
                player.currentTime = 0
            }
            player.play()
            stateLabel.text = L10n.tr("action.playback")
        }

        updateUI()
    }

    private func stopPlayback() {
        guard let player else { return }
        player.stop()
        player.currentTime = 0
        player.prepareToPlay()
        stateLabel.text = L10n.tr("media.stopped")
        updateUI()
    }

    private func updateUI() {
        trackTitleLabel.text = L10n.format("media.audio.now", tracks[currentTrackIndex].title)
        playPauseButton.setTitle(player?.isPlaying == true ? L10n.tr("action.pause") : L10n.tr("action.play"), for: .normal)

        for (index, button) in trackButtons.enumerated() {
            button.backgroundColor = index == currentTrackIndex ? AppTheme.Color.primaryButton : AppTheme.Color.neutralButton
            button.setTitleColor(AppTheme.Color.buttonTitle, for: .normal)
        }
    }
}

extension AudioPlayerViewController: AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        player.currentTime = 0
        stateLabel.text = flag ? L10n.tr("media.completed") : L10n.tr("media.interrupted")
        updateUI()
    }
}
