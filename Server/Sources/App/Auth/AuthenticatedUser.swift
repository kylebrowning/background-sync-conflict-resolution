import Vapor
import Foundation

struct AuthenticatedUser: Authenticatable {
    let id: UUID
}
