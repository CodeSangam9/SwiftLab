import UIKit

extension ReminderListViewController {
    /// Handles taps on a reminder's completion button.
    @objc func didPressDoneButton(_ sender: ReminderDoneButton) {
        guard let id = sender.id,
              let index = reminders.firstIndex(where: { $0.id == id }) else {
            return
        }

        reminders[index].isComplete.toggle()
        do {
            try ReminderStore.shared.save(reminders)
            updateSnapshot(reloading: [id])
        } catch {
            reminders[index].isComplete.toggle()
            presentStorageError()
        }
    }
}

/// A reminder completion button that carries the ID of the reminder it controls.
final class ReminderDoneButton: UIButton {
    var id: Reminder.ID?
}
