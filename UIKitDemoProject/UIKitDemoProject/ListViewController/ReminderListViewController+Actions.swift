import UIKit

extension ReminderListViewController {
    /// Handles taps on a reminder's completion button.
    @objc func didPressDoneButton(_ sender: ReminderDoneButton) {
        guard let id = sender.id else {
            return
        }

        completeReminder(withId: id)
    }
}
