import CryptoAgility
import CryptoAgilityUI
import SwiftUI

@main
struct DemoApp: App {
    /// Compiled into this build, owned by the app rather than the library:
    /// - `compiledFloor`: the weakest security class this binary will ever use,
    ///   whatever a server manifest says. `.classical` here so the demo can show
    ///   pre-PQ interop before manifest #3 raises the floor; ship `.hybridPostQuantum`
    ///   once every peer supports it.
    /// - `recordCount` / `windowBudget`: size of the at-rest migration demo.
    private static let configuration = LabConfiguration(
        compiledFloor: SecurityClass.classical,
        recordCount: 120,
        windowBudget: 40
    )

    var body: some Scene {
        WindowGroup {
            AgilityLabView(
                configuration: Self.configuration,
                initialTab: LaunchOptions.tab,
                autoRunWindows: LaunchOptions.autoRunWindows,
                scrollTarget: LaunchOptions.scrollTarget
            )
        }
    }
}

/// Launch arguments, used to open a specific screen for screenshots:
/// `-tab negotiation|attacks|rewrap`, `-autorun <windows>` and `-scrollTo <row id>`.
enum LaunchOptions {
    static var tab: LabTab {
        value(after: "-tab").flatMap(LabTab.init(rawValue:)) ?? .negotiation
    }

    static var autoRunWindows: Int {
        guard let text = value(after: "-autorun"), let count = Int(text) else { return 0 }
        return min(max(0, count), 10)
    }

    static var scrollTarget: String? { value(after: "-scrollTo") }

    private static func value(after flag: String) -> String? {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: flag) else { return nil }
        let next = arguments.index(after: index)
        guard next < arguments.endIndex else { return nil }
        return arguments[next]
    }
}
