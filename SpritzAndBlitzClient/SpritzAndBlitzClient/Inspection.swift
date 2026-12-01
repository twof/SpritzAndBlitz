import Combine
import SwiftUI

/// Lets ViewInspector read a view's `@State` in tests.
/// Conforms to `InspectionEmissary` in the test target.
final class Inspection<V>: @unchecked Sendable {
    let notice = PassthroughSubject<UInt, Never>()
    var callbacks = [UInt: (V) -> Void]()

    func visit(_ view: V, _ line: UInt) {
        if let callback = callbacks.removeValue(forKey: line) {
            callback(view)
        }
    }
}
