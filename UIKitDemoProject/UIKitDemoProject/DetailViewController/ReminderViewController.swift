import UIKit

/// Displays a reminder's details and opens the shared editor when the user taps Edit.
final class ReminderViewController: UICollectionViewController {
    private typealias DataSource = UICollectionViewDiffableDataSource<Int, Row>
    private typealias Snapshot = NSDiffableDataSourceSnapshot<Int, Row>

    private var reminder: Reminder
    private let onSave: (Reminder) -> Bool
    private var dataSource: DataSource?

    /// Creates a detail list for the selected reminder and receives updates after saving.
    init(reminder: Reminder, onSave: @escaping (Reminder) -> Bool) {
        self.reminder = reminder
        self.onSave = onSave

        var listConfiguration = UICollectionLayoutListConfiguration(appearance: .insetGrouped)
        listConfiguration.showsSeparators = false
        listConfiguration.headerMode = .firstItemInSection
        super.init(collectionViewLayout: UICollectionViewCompositionalLayout.list(using: listConfiguration))
    }

    /// This controller is created in code with a reminder and update callback.
    required init?(coder: NSCoder) {
        fatalError("Always initialize ReminderViewController using init(reminder:onSave:)")
    }

    /// Configures the detail rows and the Edit navigation action.
    override func viewDidLoad() {
        super.viewDidLoad()

        let cellRegistration = UICollectionView.CellRegistration(handler: cellRegistrationHandler)
        dataSource = DataSource(collectionView: collectionView) {
            collectionView, indexPath, row in
            collectionView.dequeueConfiguredReusableCell(
                using: cellRegistration,
                for: indexPath,
                item: row
            )
        }

        navigationItem.title = NSLocalizedString(
            "Reminder",
            comment: "Navigation bar title for a reminder's detail screen"
        )
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: NSLocalizedString("Edit", comment: "Edit reminder button"),
            style: .plain,
            target: self,
            action: #selector(editReminder)
        )
        updateSnapshot()
    }

    /// Configures a detail cell with the selected reminder's value, font, and optional symbol.
    private func cellRegistrationHandler(
        cell: UICollectionViewListCell,
        indexPath: IndexPath,
        row: Row
    ) {
        guard case .header = row else {
            var contentConfiguration = cell.defaultContentConfiguration()
            contentConfiguration.text = text(for: row)
            contentConfiguration.textProperties.font = UIFont.preferredFont(forTextStyle: row.textStyle)
            contentConfiguration.image = row.image
            cell.contentConfiguration = contentConfiguration
            return
        }

        cell.contentConfiguration = cell.defaultContentConfiguration()
    }

    /// Returns the selected reminder's value for the requested detail row.
    private func text(for row: Row) -> String? {
        switch row {
        case .date:
            return reminder.dueDate.datText
        case .notes:
            return reminder.notes
        case .time:
            return reminder.dueDate.formatted(date: .omitted, time: .shortened)
        case .title, .header:
            return reminder.title
        }
    }

    /// Presents the editor and refreshes this screen after the list confirms a successful save.
    @objc private func editReminder() {
        let editor = ReminderEditorViewController(reminder: reminder) { [weak self] updatedReminder in
            guard let self, onSave(updatedReminder) else {
                return false
            }

            reminder = updatedReminder
            updateSnapshot(reloading: [.title, .date, .time, .notes])
            return true
        }
        present(UINavigationController(rootViewController: editor), animated: true)
    }

    /// Applies reminder detail rows and reloads values after an edit.
    private func updateSnapshot(reloading rows: [Row] = []) {
        var snapshot = Snapshot()
        snapshot.appendSections([0])
        snapshot.appendItems([.header(""), .title, .date, .time, .notes])
        let rowsToReload = rows.filter { $0 != .header("") }
        if !rowsToReload.isEmpty {
            snapshot.reloadItems(rowsToReload)
        }
        dataSource?.apply(snapshot)
    }
}
