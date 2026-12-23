import UIKit

extension ReminderListViewController {
    /// Sets the text, completion button, and background for one reminder cell.
    func cellRegistrationHandler(
        cell: UICollectionViewListCell,
        indexPath: IndexPath,
        id: Reminder.ID
    ) {
        guard let reminder = reminders.first(where: { $0.id == id }) else {
            return
        }

        var contentConfiguration = cell.defaultContentConfiguration()
        contentConfiguration.text = reminder.title
        contentConfiguration.secondaryText = reminder.dueDate.dayandTimeText
        contentConfiguration.secondaryTextProperties.font =
            UIFont.preferredFont(forTextStyle: .caption1)
        cell.contentConfiguration = contentConfiguration

        let buttonConfiguration = doneButtonConfiguration(for: reminder)
        cell.accessories = [
            .customView(configuration: buttonConfiguration),
            .disclosureIndicator(displayed: .always)
        ]

        var backgroundConfiguration = UIBackgroundConfiguration.listCell()
        backgroundConfiguration.backgroundColor = .secondarySystemGroupedBackground
        cell.backgroundConfiguration = backgroundConfiguration
    }

    /// Rebuilds the snapshot from current reminders and reloads only requested changed IDs.
    func updateSnapshot(reloading idsThatChanged: [Reminder.ID] = []) {
        var snapshot = Snapshot()
        snapshot.appendSections([0])
        snapshot.appendItems(reminders.map(\.id))

        let currentIDs = Set(reminders.map(\.id))
        let idsToReload = idsThatChanged.filter { currentIDs.contains($0) }
        if !idsToReload.isEmpty {
            snapshot.reloadItems(idsToReload)
        }
        dataSource?.apply(snapshot)
    }

    /// Creates the circular completion button and assigns it to the reminder's leading accessory.
    private func doneButtonConfiguration(
        for reminder: Reminder
    ) -> UICellAccessory.CustomViewConfiguration {
        let symbolName = reminder.isComplete ? "circle.fill" : "circle"
        let symbolConfiguration = UIImage.SymbolConfiguration(textStyle: .title1)
        let button = ReminderDoneButton()
        button.id = reminder.id
        button.setImage(
            UIImage(systemName: symbolName, withConfiguration: symbolConfiguration),
            for: .normal
        )
        button.accessibilityLabel = reminder.isComplete
            ? NSLocalizedString("Mark reminder incomplete", comment: "Accessibility label for completed reminder button")
            : NSLocalizedString("Mark reminder complete", comment: "Accessibility label for incomplete reminder button")
        button.addTarget(self, action: #selector(didPressDoneButton(_:)), for: .touchUpInside)

        return UICellAccessory.CustomViewConfiguration(
            customView: button,
            placement: .leading(displayed: .always)
        )
    }
}
