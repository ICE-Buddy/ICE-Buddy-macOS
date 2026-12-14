import AppKit

final class ConnectionStatusWindowController: NSWindowController {
    private let heading = NSTextField(wrappingLabelWithString: "")
    private let message = NSTextField(wrappingLabelWithString: "")
    private let retryButton = NSButton()
    private let onRetry: () -> Void

    init(onRetry: @escaping () -> Void) {
        self.onRetry = onRetry
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 420, height: 320),
                              styleMask: [.titled, .closable], backing: .buffered, defer: false)
        window.title = "Train Buddy"
        window.isReleasedWhenClosed = false
        super.init(window: window)

        let icon = NSImageView(image: NSApp.applicationIconImage)
        icon.imageScaling = .scaleProportionallyUpOrDown
        icon.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            icon.widthAnchor.constraint(equalToConstant: 80),
            icon.heightAnchor.constraint(equalToConstant: 80)
        ])
        heading.font = .systemFont(ofSize: 15, weight: .semibold)
        heading.preferredMaxLayoutWidth = 380
        heading.alignment = .center
        message.preferredMaxLayoutWidth = 380
        message.alignment = .center
        message.textColor = .secondaryLabelColor
        retryButton.title = NSLocalizedString("Try again", comment: "")
        retryButton.target = self
        retryButton.action = #selector(retry)
        retryButton.bezelStyle = .rounded
        retryButton.keyEquivalent = "\r"
        let closeButton = NSButton(title: NSLocalizedString("Close", comment: ""), target: self, action: #selector(closeWindow))
        closeButton.bezelStyle = .rounded
        closeButton.keyEquivalent = "\u{1b}"
        let buttons = NSStackView(views: [closeButton, retryButton])
        buttons.spacing = 8
        let content = NSStackView(views: [icon, heading, message, buttons])
        content.orientation = .vertical
        content.alignment = .centerX
        content.spacing = 16
        content.translatesAutoresizingMaskIntoConstraints = false
        window.contentView?.addSubview(content)
        if let root = window.contentView {
            NSLayoutConstraint.activate([
                content.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 20),
                content.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -20),
                content.topAnchor.constraint(equalTo: root.topAnchor, constant: 20),
                content.bottomAnchor.constraint(lessThanOrEqualTo: root.bottomAnchor, constant: -20),
                heading.widthAnchor.constraint(equalTo: content.widthAnchor),
                message.widthAnchor.constraint(equalTo: content.widthAnchor)
            ])
        }
        window.center()
        showChecking()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func showChecking() {
        heading.stringValue = NSLocalizedString("Looking for your train…", comment: "")
        message.stringValue = NSLocalizedString("Checking the onboard connection…", comment: "")
        retryButton.isEnabled = false
    }

    func showUnavailable() {
        heading.stringValue = NSLocalizedString("No supported train Wi-Fi found", comment: "")
        message.stringValue = NSLocalizedString("Connect to a supported train’s Wi-Fi and try again. Some onboard portals require signing in first. Train Buddy will automatically pop up in your menu bar once you’re connected to a train.", comment: "")
        retryButton.isEnabled = true
    }

    @objc private func retry() { onRetry() }
    @objc private func closeWindow() { close() }
}
