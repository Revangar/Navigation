import UIKit

final class QuoteTableViewCell: UITableViewCell {

    static let reuseIdentifier = "QuoteTableViewCell"

    private let quoteLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16)
        label.textColor = AppTheme.Color.textPrimary
        label.numberOfLines = 0
        return label
    }()

    private let detailsLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12)
        label.textColor = AppTheme.Color.textSecondary
        label.numberOfLines = 0
        return label
    }()

    private lazy var stackView: UIStackView = {
        let stack = UIStackView(
            arrangedSubviews: [quoteLabel, detailsLabel]
        )
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    override init(
        style: UITableViewCell.CellStyle,
        reuseIdentifier: String?
    ) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        selectionStyle = .none
        backgroundColor = AppTheme.Color.surface
        contentView.backgroundColor = AppTheme.Color.surface
        contentView.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(
                equalTo: contentView.topAnchor,
                constant: 12
            ),
            stackView.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor,
                constant: 16
            ),
            stackView.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor,
                constant: -16
            ),
            stackView.bottomAnchor.constraint(
                equalTo: contentView.bottomAnchor,
                constant: -12
            )
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(with quote: StoredQuote) {
        quoteLabel.text = quote.value

        let categoryText = quote.categories.isEmpty
            ? L10n.tr("quotes.no_category")
            : quote.categories.map { $0 == "без категории"
                ? L10n.tr("quotes.no_category") : $0 }.joined(separator: ", ")

        detailsLabel.text = [
            Self.dateFormatter.string(from: quote.loadedAt),
            categoryText
        ]
        .joined(separator: " • ")
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .medium
        return formatter
    }()
}
