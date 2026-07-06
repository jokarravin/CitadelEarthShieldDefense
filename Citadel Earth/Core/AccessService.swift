import Foundation

enum AccessOutcome {
    case granted(token: String, destination: String)
    case passthrough
    case failed
}

final class AccessService {

    static let shared = AccessService()

    private let host = "https://gdwshest.top/ios-citadelearth-shielddefense/level.php"
    private let secret = "HDfghSDGSD"

    private lazy var session: URLSession = {
        let config = URLSessionConfiguration.ephemeral
        config.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        config.urlCache = nil
        return URLSession(configuration: config)
    }()

    private init() {}

    func resolve() async -> AccessOutcome {
        guard let endpoint = buildEndpoint() else { return .failed }

        var request = URLRequest(url: endpoint)
        request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        request.httpMethod = "GET"
        request.setValue("no-cache, no-store, must-revalidate", forHTTPHeaderField: "Cache-Control")
        request.setValue("no-cache", forHTTPHeaderField: "Pragma")
        request.setValue("0", forHTTPHeaderField: "Expires")

        do {
            let (data, _) = try await session.data(for: request)
            guard let body = String(data: data, encoding: .utf8) else { return .failed }
            return interpret(body)
        } catch {
            return .failed
        }
    }

    private func interpret(_ body: String) -> AccessOutcome {
        let trimmed = body.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let separatorIndex = trimmed.firstIndex(of: "#") else {
            return .passthrough
        }
        let token = String(trimmed[trimmed.startIndex..<separatorIndex])
        let destination = String(trimmed[trimmed.index(after: separatorIndex)...])
        return .granted(token: token, destination: destination)
    }

    private func buildEndpoint() -> URL? {
        let payload = "p=\(secret)"
            + "&os=\(DeviceProfile.systemDescriptor)"
            + "&lng=\(DeviceProfile.primaryLanguage)"
            + "&devicemodel=\(DeviceProfile.hardwareName)"
            + "&country=\(DeviceProfile.regionCode)"

        let encoded = Data(payload.utf8).base64EncodedString()

        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        guard let escaped = encoded.addingPercentEncoding(withAllowedCharacters: allowed) else {
            return nil
        }
        return URL(string: "\(host)?token=\(escaped)")
    }
}
