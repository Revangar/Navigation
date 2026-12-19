import UIKit

final class QuotesListViewController: UITableViewController {

    private let repository: QuoteRepository
    private var quotes: [StoredQuote] = []

    init(repository: QuoteRepository) {
        self.repository = repository
        super.init(style: .insetGrouped)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        title = L10n.tr("nav.all_quotes")
        view.backgroundColor = AppTheme.Color.background
        tableView.backgroundColor = AppTheme.Color.background
        tableView.separatorColor = AppTheme.Color.separator
        tableView.register(
            QuoteTableViewCell.self,
            forCellReuseIdentifier: QuoteTableViewCell.reuseIdentifier
        )
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadQuotes()
    }

    override func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        quotes.count
    }

    override func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        guard
            let cell = tableView.dequeueReusableCell(
                withIdentifier: QuoteTableViewCell.reuseIdentifier,
                for: indexPath
            ) as? QuoteTableViewCell
        else {
            return UITableViewCell()
        }

        cell.configure(with: quotes[indexPath.row])
        return cell
    }

    private func reloadQuotes() {
        do {
            quotes = try repository.allQuotes()
            tableView.reloadData()
            updateEmptyState()
        } catch {
            showError(error)
        }
    }

    private func updateEmptyState() {
        if quotes.isEmpty {
            let label = UILabel()
            label.text = L10n.tr("quotes.empty")
            label.textAlignment = .center
            label.textColor = AppTheme.Color.textSecondary
            tableView.backgroundView = label
        } else {
            tableView.backgroundView = nil
        }
    }

    private func showError(_ error: Error) {
        let alert = UIAlertController(
            title: L10n.tr("error.realm"),
            message: error.localizedDescription,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: L10n.tr("action.ok"), style: .default))
        present(alert, animated: true)
    }
}
