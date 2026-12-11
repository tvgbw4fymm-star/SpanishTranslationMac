import Foundation

/// Minimal DeepSeek chat client. Only the article excerpt / chunk text and the
/// learner's question are ever sent; the API key is never logged or embedded in
/// an error message.
final class DeepSeekClient {
    enum ClientError: LocalizedError {
        case invalidEndpoint
        case invalidResponse
        case emptyAnswer
        case httpError(status: Int, message: String)
        case network(String)
        case decoding(String)

        var errorDescription: String? {
            switch self {
            case .invalidEndpoint:
                return "云端接口地址无效。"
            case .invalidResponse:
                return "云端返回了无法识别的响应。"
            case .emptyAnswer:
                return "云端没有返回内容，请重试。"
            case .httpError(let status, let message):
                return "云端接口返回 \(status)：\(message)"
            case .network(let message):
                return "无法连接云端接口：\(message)"
            case .decoding(let message):
                return "无法解析云端响应：\(message)"
            }
        }
    }

    private let endpoint = URL(string: "https://api.deepseek.com/chat/completions")!
    private let model = "deepseek-chat"
    private let session: URLSession

    init() {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 90
        configuration.timeoutIntervalForResource = 120
        configuration.httpAdditionalHeaders = ["Accept": "application/json"]
        session = URLSession(configuration: configuration)
    }

    func complete(
        system: String,
        user: String,
        apiKey: String,
        temperature: Double = 0.3,
        maxTokens: Int = 900
    ) async throws -> String {
        guard endpoint.scheme == "https" else { throw ClientError.invalidEndpoint }

        let body = RequestBody(
            model: model,
            messages: [
                Message(role: "system", content: system),
                Message(role: "user", content: user)
            ],
            temperature: temperature,
            max_tokens: maxTokens,
            response_format: ResponseFormat(type: "json_object"),
            stream: false
        )

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONEncoder().encode(body)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw ClientError.network(Self.safeNetworkMessage(error))
        }

        guard let http = response as? HTTPURLResponse else {
            throw ClientError.invalidResponse
        }
        guard (200..<300).contains(http.statusCode) else {
            let message = Self.apiErrorMessage(from: data) ?? "请稍后重试"
            throw ClientError.httpError(status: http.statusCode, message: message)
        }

        let envelope: APIResponse
        do {
            envelope = try JSONDecoder().decode(APIResponse.self, from: data)
        } catch {
            throw ClientError.decoding("响应不是预期 JSON")
        }
        guard let content = envelope.choices.first?.message.content else {
            throw ClientError.emptyAnswer
        }
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw ClientError.emptyAnswer }
        return trimmed
    }

    private static func safeNetworkMessage(_ error: Error) -> String {
        let nsError = error as NSError
        // Deliberately excludes request headers and body.
        return nsError.localizedDescription
    }

    private static func apiErrorMessage(from data: Data) -> String? {
        guard
            let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let error = object["error"] as? [String: Any],
            let message = error["message"] as? String
        else { return nil }
        return String(message.prefix(300))
    }

    private struct RequestBody: Encodable {
        let model: String
        let messages: [Message]
        let temperature: Double
        let max_tokens: Int
        let response_format: ResponseFormat
        let stream: Bool
    }

    private struct ResponseFormat: Encodable {
        let type: String
    }

    private struct Message: Codable {
        let role: String
        let content: String
    }

    private struct APIResponse: Decodable {
        let choices: [Choice]
    }

    private struct Choice: Decodable {
        let message: Message
    }
}
