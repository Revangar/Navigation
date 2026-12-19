import UIKit

final class InfoViewController: UIViewController {

    private let dataService = InfoDataService()
    private var residents: [Resident] = []

    private let todoTitleLabel: UILabel = {
        let label = UILabel()
        label.text = L10n.tr("info.todo_loading")
        label.font = .systemFont(ofSize: 17, weight: .semibold)
        label.numberOfLines = 0
        label.textColor = AppTheme.Color.textPrimary
        return label
    }()

    private let orbitalPeriodLabel: UILabel = {
        let label = UILabel()
        label.text = L10n.tr("info.planet_loading")
        label.font = .systemFont(ofSize: 17, weight: .semibold)
        label.numberOfLines = 0
        label.textColor = AppTheme.Color.textPrimary
        return label
    }()

    private let residentsTitleLabel: UILabel = {
        let label = UILabel()
        label.text = L10n.tr("info.residents_loading")
        label.font = .systemFont(ofSize: 18, weight: .bold)
        label.textColor = AppTheme.Color.textPrimary
        return label
    }()

    private let tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.rowHeight = 48
        return tableView
    }()

    private lazy var showAlertButton = CustomButton(
        title: L10n.tr("action.info_alert"),
        titleColor: AppTheme.Color.primary,
        backgroundColor: .clear,
        cornerRadius: 0
    ) { [weak self] in
        self?.showAlert()
    }

    private lazy var headerStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [
            todoTitleLabel,
            orbitalPeriodLabel,
            residentsTitleLabel
        ])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        title = L10n.tr("nav.info")
        view.backgroundColor = AppTheme.Color.background
        tableView.backgroundColor = AppTheme.Color.background
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: L10n.tr("action.close"),
            style: .plain,
            target: self,
            action: #selector(closeVC)
        )

        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "ResidentCell")

        setupUI()
        loadRemoteData()
    }

    private func setupUI() {
        view.addSubview(headerStack)
        view.addSubview(tableView)
        view.addSubview(showAlertButton)

        NSLayoutConstraint.activate([
            headerStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            headerStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            headerStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            tableView.topAnchor.constraint(equalTo: headerStack.bottomAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: showAlertButton.topAnchor, constant: -8),

            showAlertButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            showAlertButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            showAlertButton.widthAnchor.constraint(equalToConstant: 200),
            showAlertButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    private func loadRemoteData() {
        loadTodo()
        loadPlanet()
    }

    private func loadTodo() {
        dataService.loadTodo { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }

                switch result {
                case .success(let todo):
                    self.todoTitleLabel.text = L10n.format("info.todo.title", todo.title)

                case .failure(let error):
                    self.todoTitleLabel.text = L10n.format("info.todo.error", error.localizedDescription)
                }
            }
        }
    }

    private func loadPlanet() {
        dataService.loadPlanet { [weak self] result in
            guard let self else { return }

            switch result {
            case .success(let planet):
                DispatchQueue.main.async {
                    self.orbitalPeriodLabel.text = L10n.format("info.orbit", planet.name, planet.orbitalPeriod)
                }
                self.loadResidents(from: planet.residents)

            case .failure(let error):
                DispatchQueue.main.async {
                    self.orbitalPeriodLabel.text = L10n.format("info.planet.error", error.localizedDescription)
                    self.residentsTitleLabel.text = L10n.tr("info.residents_unavailable")
                }
            }
        }
    }

    private func loadResidents(from urls: [String]) {
        dataService.loadResidents(from: urls) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }

                switch result {
                case .success(let residents):
                    self.residents = residents
                    self.residentsTitleLabel.text = L10n.format("info.residents.count", residents.count)
                    self.tableView.reloadData()

                case .failure(let error):
                    self.residents = []
                    self.residentsTitleLabel.text = L10n.format("info.residents.error", error.localizedDescription)
                    self.tableView.reloadData()
                }
            }
        }
    }

    @objc private func closeVC() {
        dismiss(animated: true)
    }

    private func showAlert() {
        let alert = UIAlertController(
            title: L10n.tr("nav.info"),
            message: L10n.tr("info.alert_text"),
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: L10n.tr("action.ok"), style: .default))
        alert.addAction(UIAlertAction(title: L10n.tr("action.cancel.en"), style: .cancel))

        present(alert, animated: true)
    }
}

extension InfoViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        residents.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ResidentCell", for: indexPath)
        var content = cell.defaultContentConfiguration()
        content.text = residents[indexPath.row].name
        content.image = UIImage(systemName: "person.fill")
        cell.contentConfiguration = content
        cell.selectionStyle = .none
        return cell
    }
}
