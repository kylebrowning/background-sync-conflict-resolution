import JWT
import Vapor

struct JWTAuthMiddleware: AsyncMiddleware {
    func respond(to request: Request, chainingTo next: AsyncResponder) async throws -> Response {
        guard let token = request.headers.bearerAuthorization?.token else {
            throw Abort(.unauthorized, reason: "Missing authorization token")
        }

        let payload = try await request.jwt.verify(token, as: UserPayload.self)

        guard let userId = UUID(uuidString: payload.subject.value) else {
            throw Abort(.unauthorized, reason: "Invalid token subject")
        }

        request.auth.login(AuthenticatedUser(id: userId))
        return try await next.respond(to: request)
    }
}
