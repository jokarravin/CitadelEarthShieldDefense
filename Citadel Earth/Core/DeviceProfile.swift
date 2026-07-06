import UIKit

enum DeviceProfile {

    static var systemDescriptor: String {
        "iOS \(UIDevice.current.systemVersion)"
    }

    static var primaryLanguage: String {
        let preferred = Locale.preferredLanguages.first ?? "en"
        if let head = preferred.split(separator: "-").first {
            return String(head)
        }
        return preferred
    }

    static var hardwareName: String {
        var info = utsname()
        uname(&info)
        let mirror = Mirror(reflecting: info.machine)
        let value = mirror.children.reduce(into: "") { result, element in
            guard let code = element.value as? Int8, code != 0 else { return }
            result.append(Character(UnicodeScalar(UInt8(code))))
        }
        return value
    }

    static var regionCode: String {
        if #available(iOS 16.0, *) {
            return Locale.current.region?.identifier ?? "US"
        }
        return Locale.current.regionCode ?? "US"
    }
}
