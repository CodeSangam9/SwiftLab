import UIKit

extension ReminderViewController {
    /// Identifies a reminder detail row or a heading row used in editing mode.
    nonisolated enum Row: Hashable, Sendable {
        case date
        case notes
        case time
        case title
        case header(String)

        /// Returns an SF Symbol name for rows that benefit from an icon.
        var imageName: String? {
            switch self {
            case .date:
                return "calendar.circle"
            case .notes:
                return "square.and.pencil"
            case .time:
                return "clock"
            case .title, .header:
                return nil
            }
        }

        /// Builds the row's icon at a text style that follows the user's preferred font size.
        var image: UIImage? {
            guard let imageName else {
                return nil
            }

            let configuration = UIImage.SymbolConfiguration(textStyle: .headline)
            return UIImage(systemName: imageName, withConfiguration: configuration)
        }

        /// Highlights the reminder title and uses a standard style for the other details.
        var textStyle: UIFont.TextStyle {
            switch self {
            case .title:
                return .headline
            case .date, .notes, .time, .header:
                return .subheadline
            }
        }
    }
}
