import Foundation

internal protocol EventApiProtocol: Sendable {
    func send(request: EventRequest, idempotencyKey: String)
}

internal final class HttpEventApi: EventApiProtocol, @unchecked Sendable {
    private let configuration: CavlynConfiguration
    private let session: URLSession

    init(configuration: CavlynConfiguration, session: URLSession = .shared) {
        self.configuration = configuration
        self.session = session
    }

    func send(request: EventRequest, idempotencyKey: String) {
        guard let url = URL(string: "\(configuration.apiBaseUrl)/api/v1/events") else {
            return
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.timeoutInterval = configuration.timeoutInterval
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue(configuration.apiKey, forHTTPHeaderField: "X-API-Key")
        urlRequest.setValue(idempotencyKey, forHTTPHeaderField: "Idempotency-Key")

        let jsonPayload = request.toJSONDictionary()
        guard let httpBody = try? JSONSerialization.data(withJSONObject: jsonPayload, options: []) else {
            return
        }
        urlRequest.httpBody = httpBody

        let task = session.dataTask(with: urlRequest) { _, _, _ in
            // Failures are deliberately non-fatal to host application runtime
        }
        task.resume()
    }
}
