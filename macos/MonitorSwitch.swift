import Cocoa
import Carbon

private let env = ProcessInfo.processInfo.environment
private let betterDisplayBin = env["BETTERDISPLAY_BIN"] ?? "/Applications/BetterDisplay.app/Contents/MacOS/BetterDisplay"
private let monitorName = env["MONITOR_NAME"] ?? "CHY"
private let hdmiValue = env["HDMI_VALUE"] ?? "15"
private let vgaValue = env["VGA_VALUE"] ?? "1"
private let hotKeySignature = OSType(0x4D535754) // "MSWT"

func switchMonitor(value: String) {
    DispatchQueue.global(qos: .userInitiated).async {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: betterDisplayBin)
        task.arguments = ["set", "-name=\(monitorName)", "-ddc", "-vcp=0x60", "-value=\(value)"]
        do {
            try task.run()
            task.waitUntilExit()
        } catch {
            fputs("MonitorSwitch error: \(error)\n", stderr)
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var hotKeyRef1: EventHotKeyRef?
    private var hotKeyRef2: EventHotKeyRef?
    private var eventHandlerRef: EventHandlerRef?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            if let img = NSImage(systemSymbolName: "display.2", accessibilityDescription: "Monitor Switch") {
                img.isTemplate = true
                button.image = img
            } else {
                button.title = "🖥"
            }
            button.toolTip = "Switch Monitor (Mac / Ubuntu)"
        }

        let menu = NSMenu()

        let macItem = NSMenuItem(title: "Mac (HDMI)", action: #selector(switchToMac), keyEquivalent: "1")
        macItem.keyEquivalentModifierMask = [.control, .option, .command]
        macItem.target = self
        menu.addItem(macItem)

        let ubuntuItem = NSMenuItem(title: "Ubuntu (VGA)", action: #selector(switchToUbuntu), keyEquivalent: "2")
        ubuntuItem.keyEquivalentModifierMask = [.control, .option, .command]
        ubuntuItem.target = self
        menu.addItem(ubuntuItem)

        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(title: "Quit MonitorSwitch", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu

        registerHotKeys()
    }

    private func registerHotKeys() {
        var eventSpec = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        let handler: EventHandlerUPP = { _, event, _ in
            var hotKeyID = EventHotKeyID()
            let status = GetEventParameter(
                event,
                EventParamName(kEventParamDirectObject),
                EventParamType(typeEventHotKeyID),
                nil,
                MemoryLayout<EventHotKeyID>.size,
                nil,
                &hotKeyID
            )
            if status == noErr && hotKeyID.signature == hotKeySignature {
                if hotKeyID.id == 1 {
                    switchMonitor(value: hdmiValue)
                } else if hotKeyID.id == 2 {
                    switchMonitor(value: vgaValue)
                }
            }
            return noErr
        }

        InstallEventHandler(
            GetApplicationEventTarget(),
            handler,
            1,
            &eventSpec,
            nil,
            &eventHandlerRef
        )

        let modifiers = UInt32(controlKey | optionKey | cmdKey)
        let id1 = EventHotKeyID(signature: hotKeySignature, id: 1)
        let id2 = EventHotKeyID(signature: hotKeySignature, id: 2)

        let st1 = RegisterEventHotKey(UInt32(kVK_ANSI_1), modifiers, id1, GetApplicationEventTarget(), 0, &hotKeyRef1)
        if st1 != noErr {
            fputs("MonitorSwitch: failed to register hotkey 1 (status \(st1))\n", stderr)
        }
        let st2 = RegisterEventHotKey(UInt32(kVK_ANSI_2), modifiers, id2, GetApplicationEventTarget(), 0, &hotKeyRef2)
        if st2 != noErr {
            fputs("MonitorSwitch: failed to register hotkey 2 (status \(st2))\n", stderr)
        }
    }

    @objc private func switchToMac() {
        switchMonitor(value: hdmiValue)
    }

    @objc private func switchToUbuntu() {
        switchMonitor(value: vgaValue)
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
