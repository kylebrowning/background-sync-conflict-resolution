import Fluent
import Vapor

final class DeviceToken: Model, @unchecked Sendable {
    static let schema = "device_tokens"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "token")
    var token: String

    @Field(key: "platform")
    var platform: String

    @Parent(key: "user_id")
    var user: User

    init() { }

    init(id: UUID? = nil, token: String, platform: String, userID: UUID) {
        self.id = id
        self.token = token
        self.platform = platform
        self.$user.id = userID
    }
}
