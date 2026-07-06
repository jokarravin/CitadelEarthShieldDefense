import Foundation

final class AccessStorage {

    static let shared = AccessStorage()

    private let store = UserDefaults.standard
    private let tokenKey = "ce.access.token"
    private let destinationKey = "ce.access.destination"
    private let reviewRequestedKey = "ce.access.reviewRequested"

    private init() {}

    var reviewRequested: Bool {
        get { store.bool(forKey: reviewRequestedKey) }
        set { store.setValue(newValue, forKey: reviewRequestedKey) }
    }

    var token: String? {
        get { store.string(forKey: tokenKey) }
        set { store.setValue(newValue, forKey: tokenKey) }
    }

    var destination: String? {
        get { store.string(forKey: destinationKey) }
        set { store.setValue(newValue, forKey: destinationKey) }
    }

    var hasToken: Bool {
        guard let value = token else { return false }
        return !value.isEmpty
    }

    func persist(token: String, destination: String) {
        self.token = token
        self.destination = destination
    }
}
