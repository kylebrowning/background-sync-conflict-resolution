import LandmarksShared
import Vapor

extension LandmarkApiModel: @retroactive Content {}
extension CategoryApiModel: @retroactive Content {}
extension AuthInput: @retroactive Content {}
extension TokenResponse: @retroactive Content {}
extension UserApiModel: @retroactive Content {}
extension DeviceRegistrationInput: @retroactive Content {}
extension PushNotificationPayload: @retroactive Content {}
