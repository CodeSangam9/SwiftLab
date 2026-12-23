import Foundation

extension ReminderViewController {
    /// Identifies the collection view's viewing section or one of its editable detail sections.
    nonisolated enum Section: Int, Hashable, Sendable {
        case view
        case title
        case date
        case notes

        /// Returns the localized heading shown above an editing section.
        var name: String {
            switch self {
            case .view:
                return ""
            case .title:
                return NSLocalizedString("Title", comment: "Heading for the reminder title editing section")
            case .date:
                return NSLocalizedString("Date", comment: "Heading for the reminder date editing section")
            case .notes:
                return NSLocalizedString("Notes", comment: "Heading for the reminder notes editing section")
            }
        }
    }
}
