import UIKit

/// Provides one validated form for creating and editing a reminder.
final class ReminderEditorViewController: UIViewController, UITextFieldDelegate, UITextViewDelegate {
    private enum Limits {
        static let titleLength = 80
        static let notesLength = 500
    }

    private let existingReminder: Reminder?
    private let onSave: (Reminder) -> Bool

    private let titleTextField = UITextField()
    private let dueDatePicker = UIDatePicker()
    private let notesTextView = UITextView()
    private let validationLabel = UILabel()

    /// Builds the editor with optional existing data and a save callback.
    init(reminder: Reminder? = nil, onSave: @escaping (Reminder) -> Bool) {
        self.existingReminder = reminder
        self.onSave = onSave
        super.init(nibName: nil, bundle: nil)
    }

    /// This screen is created in code so its save callback is always available.
    required init?(coder: NSCoder) {
        fatalError("Always initialize ReminderEditorViewController with init(reminder:onSave:)")
    }

    /// Sets up the form, preloads existing values, and installs Cancel and Save actions.
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        navigationItem.title = NSLocalizedString(
            existingReminder == nil ? "New Reminder" : "Edit Reminder",
            comment: "Title for creating or editing a reminder"
        )
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            systemItem: .cancel,
            primaryAction: UIAction { [weak self] _ in self?.dismiss(animated: true) }
        )
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: NSLocalizedString("Save", comment: "Save reminder button"),
            style: .plain,
            target: self,
            action: #selector(saveReminder)
        )

        configureFields()
        configureFormLayout()
        populateFields()
    }

    /// Configures text limits, date controls, accessibility labels, and the validation message.
    private func configureFields() {
        titleTextField.borderStyle = .roundedRect
        titleTextField.placeholder = NSLocalizedString(
            "Reminder title",
            comment: "Placeholder for the required reminder title field"
        )
        titleTextField.returnKeyType = .done
        titleTextField.clearButtonMode = .whileEditing
        titleTextField.delegate = self
        titleTextField.accessibilityLabel = NSLocalizedString(
            "Title",
            comment: "Accessibility label for the reminder title field"
        )

        dueDatePicker.datePickerMode = .dateAndTime
        dueDatePicker.preferredDatePickerStyle = .compact
        if existingReminder == nil {
            dueDatePicker.minimumDate = Date()
        }
        dueDatePicker.accessibilityLabel = NSLocalizedString(
            "Due date and time",
            comment: "Accessibility label for the reminder due date picker"
        )

        notesTextView.font = UIFont.preferredFont(forTextStyle: .body)
        notesTextView.adjustsFontForContentSizeCategory = true
        notesTextView.backgroundColor = .secondarySystemGroupedBackground
        notesTextView.layer.cornerRadius = 8
        notesTextView.layer.borderWidth = 1
        notesTextView.layer.borderColor = UIColor.separator.cgColor
        notesTextView.textContainerInset = UIEdgeInsets(top: 10, left: 8, bottom: 10, right: 8)
        notesTextView.delegate = self
        notesTextView.accessibilityLabel = NSLocalizedString(
            "Notes",
            comment: "Accessibility label for the optional reminder notes field"
        )

        validationLabel.font = UIFont.preferredFont(forTextStyle: .footnote)
        validationLabel.adjustsFontForContentSizeCategory = true
        validationLabel.textColor = .systemRed
        validationLabel.numberOfLines = 0
        validationLabel.isHidden = true
        validationLabel.accessibilityTraits = .staticText
    }

    /// Places the title, date, notes, and validation feedback in a scrollable form.
    private func configureFormLayout() {
        let stack = UIStackView(arrangedSubviews: [
            formLabel(NSLocalizedString("Title", comment: "Heading for the reminder title field")),
            titleTextField,
            formLabel(NSLocalizedString("Date and Time", comment: "Heading for reminder date and time")),
            dueDatePicker,
            formLabel(NSLocalizedString("Notes (Optional)", comment: "Heading for optional reminder notes")),
            notesTextView,
            validationLabel
        ])
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false

        let scrollView = UIScrollView()
        scrollView.keyboardDismissMode = .interactive
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)
        view.addSubview(scrollView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor),

            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -20),

            notesTextView.heightAnchor.constraint(greaterThanOrEqualToConstant: 120)
        ])
    }

    /// Restores values for an existing reminder or supplies a one-hour-ahead date for a new one.
    private func populateFields() {
        titleTextField.text = existingReminder?.title ?? ""
        dueDatePicker.date = existingReminder?.dueDate ?? Date().addingTimeInterval(3600)
        notesTextView.text = existingReminder?.notes ?? ""
    }

    /// Creates a consistent label for each input in the form.
    private func formLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = UIFont.preferredFont(forTextStyle: .headline)
        label.adjustsFontForContentSizeCategory = true
        return label
    }

    /// Validates inputs and saves only after the parent confirms persistence succeeded.
    @objc private func saveReminder() {
        let title = (titleTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let notes = notesTextView.text.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !title.isEmpty else {
            showValidationError(
                NSLocalizedString("Enter a title for this reminder.", comment: "Validation error for an empty reminder title")
            )
            titleTextField.becomeFirstResponder()
            return
        }

        guard title.count <= Limits.titleLength else {
            showValidationError(
                NSLocalizedString("The title must be 80 characters or fewer.", comment: "Validation error for an overly long reminder title")
            )
            return
        }

        guard notes.count <= Limits.notesLength else {
            showValidationError(
                NSLocalizedString("Notes must be 500 characters or fewer.", comment: "Validation error for overly long reminder notes")
            )
            return
        }

        var reminder = existingReminder ?? Reminder(title: title, dueDate: dueDatePicker.date)
        reminder.title = title
        reminder.dueDate = dueDatePicker.date
        reminder.notes = notes.isEmpty ? nil : notes

        guard onSave(reminder) else {
            showValidationError(
                NSLocalizedString("Couldn't save this reminder. Please try again.", comment: "Reminder save failure feedback")
            )
            return
        }
        dismiss(animated: true)
    }

    /// Displays a localized validation message and makes it available to assistive technology.
    private func showValidationError(_ message: String) {
        validationLabel.text = message
        validationLabel.isHidden = false
        UIAccessibility.post(notification: .announcement, argument: message)
    }

    /// Limits title input to the same maximum enforced during save.
    func textField(
        _ textField: UITextField,
        shouldChangeCharactersIn range: NSRange,
        replacementString string: String
    ) -> Bool {
        guard let currentText = textField.text,
              let textRange = Range(range, in: currentText) else {
            return false
        }

        let updatedText = currentText.replacingCharacters(in: textRange, with: string)
        return updatedText.count <= Limits.titleLength
    }

    /// Moves focus from the title field to the notes field when Done is pressed.
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        notesTextView.becomeFirstResponder()
    }

    /// Prevents notes input from exceeding the maximum accepted by validation.
    func textView(
        _ textView: UITextView,
        shouldChangeTextIn range: NSRange,
        replacementText text: String
    ) -> Bool {
        guard let currentText = textView.text,
              let textRange = Range(range, in: currentText) else {
            return false
        }

        let updatedText = currentText.replacingCharacters(in: textRange, with: text)
        return updatedText.count <= Limits.notesLength
    }
}
