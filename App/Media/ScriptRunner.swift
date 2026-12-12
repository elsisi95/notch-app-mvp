import Foundation

/// Runs AppleScript off the main thread, one script at a time.
final class ScriptRunner {
    struct Result {
        var descriptor: NSAppleEventDescriptor?
        var errorNumber: Int?
    }

    private let queue = DispatchQueue(label: "lintel.applescript", qos: .userInitiated)

    func run(_ source: String, completion: @escaping (Result) -> Void) {
        queue.async {
            var error: NSDictionary?
            let descriptor = NSAppleScript(source: source)?.executeAndReturnError(&error)
            let result: Result
            if let error {
                let number = (error[NSAppleScript.errorNumber] as? NSNumber)?.intValue ?? -1
                result = Result(descriptor: nil, errorNumber: number)
            } else {
                result = Result(descriptor: descriptor, errorNumber: nil)
            }
            DispatchQueue.main.async { completion(result) }
        }
    }
}
