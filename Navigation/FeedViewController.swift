import UIKit
import StorageService

protocol FeedViewControllerCoordinator: AnyObject {
    func showPost(_ post: Post)
}

final class FeedViewController: UIViewController {

    // MARK: - Dependencies
    private let viewModel: FeedViewModel
    weak var coordinator: FeedViewControllerCoordinator?

    // MARK: - Timer
    private var feedTimer: Timer?
    private var elapsedSeconds = 0
    private let breakReminderThreshold = 30

    // Полезный сценарий Timer: считаем непрерывное время, проведённое пользователем
    // на экране Feed, и через 30 секунд напоминаем сделать короткий перерыв для глаз.
    // Таймер добавляется в RunLoop.main в режиме .common, поэтому продолжает работать
    // во время взаимодействия с интерфейсом. При уходе с Feed таймер инвалидируется.

    // MARK: - UI
    private let stackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.distribution = .fill
        stackView.alignment = .fill
        stackView.spacing = 10
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()

    private let sessionTimerLabel: UILabel = {
        let label = UILabel()
        label.text = L10n.tr("feed.elapsed_zero")
        label.textAlignment = .center
        label.font = .monospacedDigitSystemFont(ofSize: 17, weight: .semibold)
        label.textColor = AppTheme.Color.textPrimary
        return label
    }()

    private let breakReminderLabel: UILabel = {
        let label = UILabel()
        label.text = L10n.tr("feed.break")
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = .systemFont(ofSize: 15, weight: .medium)
        label.textColor = AppTheme.Color.warning
        label.isHidden = true
        return label
    }()

    private lazy var firstPostButton = CustomButton(
        title: L10n.tr("action.first_post"),
        backgroundColor: AppTheme.Color.primaryButton,
        cornerRadius: 8
    ) { [weak self] in
        self?.openPost(at: 0)
    }

    private lazy var secondPostButton = CustomButton(
        title: L10n.tr("action.second_post"),
        backgroundColor: AppTheme.Color.positiveButton,
        cornerRadius: 8
    ) { [weak self] in
        self?.openPost(at: 1)
    }

    private let guessTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = L10n.tr("feed.secret_placeholder")
        textField.borderStyle = .roundedRect
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.clearButtonMode = .whileEditing
        textField.backgroundColor = AppTheme.Color.fieldBackground
        textField.textColor = AppTheme.Color.textPrimary
        textField.tintColor = AppTheme.Color.primary
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()

    private lazy var checkGuessButton = CustomButton(
        title: L10n.tr("action.check_word"),
        backgroundColor: AppTheme.Color.accentButton
    ) { [weak self] in
        self?.viewModel.checkGuess(self?.guessTextField.text)
    }

    private let resultLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = .systemFont(ofSize: 16, weight: .medium)
        return label
    }()

    // MARK: - Initialization
    init(viewModel: FeedViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = AppTheme.Color.background
        title = "Feed"

        setupUI()
        setupConstraints()
        bindViewModel()
        render(viewModel.state)
        applyTheme()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        startFeedTimer()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        stopFeedTimer()
    }

    deinit {
        stopFeedTimer()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if previousTraitCollection?.hasDifferentColorAppearance(comparedTo: traitCollection) == true {
            applyTheme()
        }
    }

    private func applyTheme() {
        view.backgroundColor = AppTheme.Color.background
        sessionTimerLabel.textColor = AppTheme.Color.textPrimary
        breakReminderLabel.textColor = AppTheme.Color.warning
        guessTextField.backgroundColor = AppTheme.Color.fieldBackground
        guessTextField.textColor = AppTheme.Color.textPrimary
        guessTextField.tintColor = AppTheme.Color.primary
        guessTextField.attributedPlaceholder = NSAttributedString(
            string: L10n.tr("feed.secret_placeholder"),
            attributes: [.foregroundColor: AppTheme.Color.placeholder]
        )
        firstPostButton.backgroundColor = AppTheme.Color.primaryButton
        secondPostButton.backgroundColor = AppTheme.Color.positiveButton
        checkGuessButton.backgroundColor = AppTheme.Color.accentButton
    }

    // MARK: - Setup
    private func setupUI() {
        view.addSubview(stackView)

        stackView.addArrangedSubview(sessionTimerLabel)
        stackView.addArrangedSubview(breakReminderLabel)
        stackView.setCustomSpacing(20, after: breakReminderLabel)
        stackView.addArrangedSubview(firstPostButton)
        stackView.addArrangedSubview(secondPostButton)
        stackView.setCustomSpacing(24, after: secondPostButton)
        stackView.addArrangedSubview(guessTextField)
        stackView.addArrangedSubview(checkGuessButton)
        stackView.addArrangedSubview(resultLabel)
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            firstPostButton.heightAnchor.constraint(equalToConstant: 50),
            secondPostButton.heightAnchor.constraint(equalToConstant: 50),
            guessTextField.heightAnchor.constraint(equalToConstant: 50),
            checkGuessButton.heightAnchor.constraint(equalToConstant: 50),
            resultLabel.heightAnchor.constraint(greaterThanOrEqualToConstant: 24)
        ])
    }

    // MARK: - Timer
    private func startFeedTimer() {
        stopFeedTimer()

        elapsedSeconds = 0
        breakReminderLabel.isHidden = true
        updateTimerLabel()

        let timer = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.handleTimerTick()
        }
        feedTimer = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    private func stopFeedTimer() {
        feedTimer?.invalidate()
        feedTimer = nil
    }

    private func handleTimerTick() {
        elapsedSeconds += 1
        updateTimerLabel()

        if elapsedSeconds >= breakReminderThreshold {
            breakReminderLabel.isHidden = false
        }
    }

    private func updateTimerLabel() {
        let minutes = elapsedSeconds / 60
        let seconds = elapsedSeconds % 60
        sessionTimerLabel.text = String(
            format: L10n.tr("feed.elapsed.format"),
            minutes,
            seconds
        )
    }

    // MARK: - Binding
    private func bindViewModel() {
        viewModel.onStateChanged = { [weak self] state in
            self?.render(state)
        }
    }

    private func render(_ state: FeedViewModel.GuessState) {
        switch state {
        case .idle:
            resultLabel.text = L10n.tr("feed.enter_for_check")
            resultLabel.textColor = AppTheme.Color.textSecondary
        case .empty:
            resultLabel.text = L10n.tr("feed.enter_word")
            resultLabel.textColor = AppTheme.Color.textSecondary
        case .correct:
            resultLabel.text = L10n.tr("feed.correct")
            resultLabel.textColor = AppTheme.Color.positive
        case .incorrect:
            resultLabel.text = L10n.tr("feed.incorrect")
            resultLabel.textColor = AppTheme.Color.negative
        }
    }

    // MARK: - Navigation intent
    private func openPost(at index: Int) {
        guard let post = viewModel.post(at: index) else { return }
        coordinator?.showPost(post)
    }
}
