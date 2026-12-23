import UIKit

/// Displays reminders, opens their details, and coordinates create and update actions.
class ReminderListViewController: UICollectionViewController {
    typealias DataSource = UICollectionViewDiffableDataSource<Int, Reminder.ID>
    typealias Snapshot = NSDiffableDataSourceSnapshot<Int, Reminder.ID>

    var dataSource: DataSource?
    var reminders: [Reminder] = []

    /// Loads saved reminders, configures the list, and adds the create-reminder action.
    override func viewDidLoad() {
        super.viewDidLoad()

        reminders = ReminderStore.shared.load()
        navigationItem.title = NSLocalizedString("Reminders", comment: "Reminder list navigation title")
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            systemItem: .add,
            primaryAction: UIAction { [weak self] _ in
                self?.presentReminderEditor()
            }
        )
        navigationItem.rightBarButtonItem?.accessibilityLabel = NSLocalizedString(
            "Add Reminder",
            comment: "Accessibility label for the add reminder button"
        )

        collectionView.collectionViewLayout = listLayout()
        let cellRegistration = UICollectionView.CellRegistration(handler: cellRegistrationHandler)
        dataSource = DataSource(collectionView: collectionView) {
            collectionView, indexPath, id in
            collectionView.dequeueConfiguredReusableCell(
                using: cellRegistration,
                for: indexPath,
                item: id
            )
        }

        updateSnapshot()
    }

    /// Opens the detail screen for the reminder identified by the selected collection item.
    override func collectionView(
        _ collectionView: UICollectionView,
        shouldSelectItemAt indexPath: IndexPath
    ) -> Bool {
        guard let id = dataSource?.itemIdentifier(for: indexPath) else {
            return false
        }
        pushDetailViewForReminder(withId: id)
        return false
    }

    /// Finds a reminder by ID and pushes its detail controller onto the navigation stack.
    func pushDetailViewForReminder(withId id: Reminder.ID) {
        guard let selectedReminder = reminders.first(where: { $0.id == id }) else {
            return
        }

        let detailViewController = ReminderViewController(reminder: selectedReminder) { [weak self] updatedReminder in
            self?.saveReminder(updatedReminder) ?? false
        }
        navigationController?.pushViewController(detailViewController, animated: true)
    }

    /// Presents the shared form for adding a reminder or editing an existing one.
    func presentReminderEditor(for reminder: Reminder? = nil) {
        let editor = ReminderEditorViewController(reminder: reminder) { [weak self] savedReminder in
            self?.saveReminder(savedReminder) ?? false
        }
        present(UINavigationController(rootViewController: editor), animated: true)
    }

    /// Inserts or replaces a reminder, persists the collection, and refreshes the appropriate rows.
    @discardableResult
    func saveReminder(_ reminder: Reminder) -> Bool {
        var updatedReminders = reminders
        let existingIndex = updatedReminders.firstIndex(where: { $0.id == reminder.id })
        if let existingIndex {
            updatedReminders[existingIndex] = reminder
        } else {
            updatedReminders.append(reminder)
        }

        do {
            try ReminderStore.shared.save(updatedReminders)
            reminders = updatedReminders
            let changedIDs = existingIndex == nil ? [] : [reminder.id]
            updateSnapshot(reloading: changedIDs)
            return true
        } catch {
            return false
        }
    }

    /// Displays a useful message if persistence fails during a completion toggle.
    func presentStorageError() {
        let alert = UIAlertController(
            title: NSLocalizedString("Couldn't Save Reminder", comment: "Reminder storage failure title"),
            message: NSLocalizedString(
                "Your reminder is still on screen, but it couldn't be saved. Please try again.",
                comment: "Reminder storage failure message"
            ),
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(
            title: NSLocalizedString("OK", comment: "Dismiss alert button"),
            style: .default
        ))
        present(alert, animated: true)
    }

    /// Builds the grouped layout used by the reminder collection view.
    private func listLayout() -> UICollectionViewCompositionalLayout {
        var listConfiguration = UICollectionLayoutListConfiguration(appearance: .grouped)
        listConfiguration.showsSeparators = false
        listConfiguration.backgroundColor = .clear
        return UICollectionViewCompositionalLayout.list(using: listConfiguration)
    }
}
