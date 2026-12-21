import UIKit

extension ReminderListViewController {
    /// Sets the text, completion button, and background for one reminder cell.
    func cellRegistrationHandler(
        cell: UICollectionViewListCell,
        indexPath: IndexPath,
        id: Reminder.ID
    ) {
        let reminder = reminder(withId: id)

        var contentConfiguration = cell.defaultContentConfiguration()
        contentConfiguration.text = reminder.title
        contentConfiguration.secondaryText = reminder.dueDate.dayandTimeText
        contentConfiguration.secondaryTextProperties.font =
            UIFont.preferredFont(forTextStyle: .caption1)
        cell.contentConfiguration = contentConfiguration

        var buttonConfiguration = doneButtonConfiguration(for: reminder)
        buttonConfiguration.tintColor = .systemBlue
        cell.accessories = [
            .customView(configuration: buttonConfiguration),
            .disclosureIndicator(displayed: .always)
        ]

        var backgroundConfiguration = UIBackgroundConfiguration.listCell()
        backgroundConfiguration.backgroundColor = .secondarySystemGroupedBackground
        cell.backgroundConfiguration = backgroundConfiguration
    }

    /// Returns the reminder with the requested stable ID.
    func reminder(withId id: Reminder.ID) -> Reminder {
        guard let reminder = reminders.first(where: { $0.id == id }) else {
            fatalError("No reminder found with the requested ID.")
        }
        return reminder
    }

    /// Toggles a reminder's completion state and asks the data source to refresh its cell.
    func completeReminder(withId id: Reminder.ID) {
        guard let index = reminders.firstIndex(where: { $0.id == id }) else {
            return
        }

        reminders[index].isComplete.toggle()
        updateSnapshot(reloading: [id])
    }

    /// Rebuilds the snapshot from current reminders and reloads any changed identifiers.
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
        let symbolName = reminder.isComplete ? "square.fill" : "square"
        let symbolConfiguration = UIImage.SymbolConfiguration(textStyle: .title1)
        let button = ReminderDoneButton()
        button.id = reminder.id
        button.setImage(
            UIImage(systemName: symbolName, withConfiguration: symbolConfiguration),
            for: .normal
        )
        button.addTarget(
            self,
            action: #selector(didPressDoneButton(_:)),
            for: .touchUpInside
        )

        return UICellAccessory.CustomViewConfiguration(
            customView: button,
            placement: .leading(displayed: .always)
        )
    }
}
