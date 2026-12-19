import UIKit


class ReminderListViewController: UICollectionViewController {
    typealias DataSource = UICollectionViewDiffableDataSource<Int, String>
    typealias Snapshot = NSDiffableDataSourceSnapshot<Int, String>

    
    var dataSource: DataSource?

    
    override func viewDidLoad() {
        super.viewDidLoad()


        let listLayout = listLayout()
        collectionView.collectionViewLayout = listLayout


        let cellRegistration = UICollectionView.CellRegistration {
            (cell: UICollectionViewListCell, indexPath: IndexPath, itemIdentifier: String) in
            guard let reminder = Reminder.sampleData.first(where: { $0.title == itemIdentifier }) else {
                var fallbackConfiguration = UIListContentConfiguration.subtitleCell()
                fallbackConfiguration.text = itemIdentifier
                cell.contentConfiguration = fallbackConfiguration
                return
            }

            var contentConfiguration = UIListContentConfiguration.subtitleCell()
            contentConfiguration.text = reminder.title

            let dueDate = reminder.dueDate.formatted(date: .abbreviated, time: .shortened)
            let notes = reminder.notes ?? String(localized: "No notes", comment: "Placeholder shown when a reminder has no notes.")
            let status = reminder.isComplete
                ? String(localized: "Completed", comment: "Status of a reminder that is finished.")
                : String(localized: "Not completed", comment: "Status of a reminder that is not finished.")
            contentConfiguration.secondaryText = String(
                localized: "Due: \(dueDate)\nNotes: \(notes)\nStatus: \(status)",
                comment: "The due date, notes, and completion status shown below a reminder title."
            )
            contentConfiguration.secondaryTextProperties.numberOfLines = 0
            contentConfiguration.prefersSideBySideTextAndSecondaryText = false
            cell.contentConfiguration = contentConfiguration
        }


        dataSource = DataSource(collectionView: collectionView) {
            (collectionView: UICollectionView, indexPath: IndexPath, itemIdentifier: String) in
            return collectionView.dequeueConfiguredReusableCell(
                using: cellRegistration, for: indexPath, item: itemIdentifier)
        }


        var snapshot = Snapshot()
        snapshot.appendSections([0])
        snapshot.appendItems(Reminder.sampleData.map { $0.title })
        dataSource?.apply(snapshot)
    }


    private func listLayout() -> UICollectionViewCompositionalLayout {
        var listConfiguration = UICollectionLayoutListConfiguration(appearance: .grouped)
        listConfiguration.showsSeparators = false
        listConfiguration.backgroundColor = .clear
        return UICollectionViewCompositionalLayout.list(using: listConfiguration)
    }
}

