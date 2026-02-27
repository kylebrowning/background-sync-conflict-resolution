import Fluent
import JWT
import LandmarksShared
import Vapor

struct AuthController: RouteCollection {
    func boot(routes: RoutesBuilder) throws {
        let auth = routes.grouped("auth")

        auth.post("signup", use: signup)
        auth.post("login", use: login)

        let protected = auth.grouped(JWTAuthMiddleware())
        protected.get("me", use: me)
    }

    @Sendable
    func signup(req: Request) async throws -> TokenResponse {
        let input = try req.content.decode(AuthInput.self)

        // Check for existing user
        let existing = try await User.query(on: req.db)
            .filter(\.$email == input.email)
            .first()

        guard existing == nil else {
            throw Abort(.conflict, reason: "A user with that email already exists")
        }

        let passwordHash = try Bcrypt.hash(input.password)
        let user = User(email: input.email, passwordHash: passwordHash)
        try await user.save(on: req.db)

        let payload = UserPayload(
            subject: .init(value: user.id!.uuidString),
            expiration: .init(value: Date().addingTimeInterval(60 * 60 * 24 * 7)) // 7 days
        )

        let token = try await req.jwt.sign(payload)
        return TokenResponse(token: token)
    }

    @Sendable
    func login(req: Request) async throws -> TokenResponse {
        let input = try req.content.decode(AuthInput.self)

        guard let user = try await User.query(on: req.db)
            .filter(\.$email == input.email)
            .first()
        else {
            throw Abort(.unauthorized, reason: "Invalid email or password")
        }

        guard try Bcrypt.verify(input.password, created: user.passwordHash) else {
            throw Abort(.unauthorized, reason: "Invalid email or password")
        }

        let payload = UserPayload(
            subject: .init(value: user.id!.uuidString),
            expiration: .init(value: Date().addingTimeInterval(60 * 60 * 24 * 7)) // 7 days
        )

        let token = try await req.jwt.sign(payload)
        return TokenResponse(token: token)
    }

    @Sendable
    func me(req: Request) async throws -> UserApiModel {
        let authUser = try req.auth.require(AuthenticatedUser.self)

        guard let user = try await User.find(authUser.id, on: req.db) else {
            throw Abort(.notFound, reason: "User not found")
        }

        return UserApiModel(id: user.id!, email: user.email)
    }
}
