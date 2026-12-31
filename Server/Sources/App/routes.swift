import Fluent
import Vapor

func routes(_ app: Application) throws {
    app.get { req async in
        "Landmarks API is running."
    }

    try app.register(collection: LandmarkController())
    try app.register(collection: AuthController())
    try app.register(collection: NotificationController())
    try app.register(collection: ReservationController())
}
