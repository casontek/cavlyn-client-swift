import Foundation

internal final class EventDispatcher: @unchecked Sendable {
    private let api: EventApiProtocol
    private let queue: DispatchQueue

    init(api: EventApiProtocol, queue: DispatchQueue = DispatchQueue(label: "com.cavlyn.sdk.dispatcher", qos: .utility)) {
        self.api = api
        self.queue = queue
    }

    func dispatch(_ request: EventRequest) {
        let idempotencyKey: String
        if request.type == .install {
            idempotencyKey = "install:\(request.installationId):\(request.link.linkId.uuidString.lowercased())"
        } else {
            idempotencyKey = UUID().uuidString.lowercased()
        }

        queue.async { [weak self] in
            self?.api.send(request: request, idempotencyKey: idempotencyKey)
        }
    }
}
