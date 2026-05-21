import Vapor
import Fluent
import FluentSQLiteDriver
import Leaf

final class User: Model, Content {
    static let schema = "users"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "username")
    var username: String

    @Field(key: "displayName")
    var displayName: String

    @Field(key: "passwordHash")
    var passwordHash: String

    init() {}

    init(id: UUID? = nil, username: String, displayName: String, passwordHash: String) {
        self.id = id
        self.username = username
        self.displayName = displayName
        self.passwordHash = passwordHash
    }

    struct Public: Content {
        let id: UUID?
        let username: String
        let displayName: String
    }

    func asPublic() -> Public {
        Public(id: id, username: username, displayName: displayName)
    }
}

struct CreateUser: Migration {
    func prepare(on database: Database) -> EventLoopFuture<Void> {
        database.schema(User.schema)
            .id()
            .field("username", .string, .required)
            .field("displayName", .string, .required)
            .field("passwordHash", .string, .required)
            .unique(on: "username")
            .create()
    }

    func revert(on database: Database) -> EventLoopFuture<Void> {
        database.schema(User.schema).delete()
    }
}

struct IndexContext: Encodable {
    let title: String
    let message: String
    let users: [User.Public]
}

func routes(_ app: Application) throws {
    app.get { req in
        User.query(on: req.db).all().flatMap { users in
            let context = IndexContext(
                title: "Vapor Demo",
                message: "ORM, Leaf templating, and WebSockets in one app.",
                users: users.map { $0.asPublic() }
            )
            return req.view.render("index", context)
        }
    }

    app.get("users") { req in
        User.query(on: req.db).all().map { users in
            users.map { $0.asPublic() }
        }
    }

    app.post("users") { req -> EventLoopFuture<User.Public> in
        let user = try req.content.decode(User.self)
        return user.save(on: req.db).map { user.asPublic() }
    }

    app.webSocket("ws") { req, ws in
        ws.send("Connected to Vapor WebSocket!")
        ws.onText { ws, text in
            ws.send("Echo: \(text)")
        }
    }
}

@main
struct VaporServerApp {
    static func main() throws {
        var env = try Environment.detect()
        try LoggingSystem.bootstrap(from: &env)
        let app = Application(env)
        defer { app.shutdown() }

        app.views.use(.leaf)
        app.databases.use(.sqlite(.memory), as: .sqlite)
        app.migrations.add(CreateUser())

        try routes(app)
        try app.autoMigrate().wait()

        app.logger.info("Starting Vapor server on http://127.0.0.1:8080")
        try app.run()
    }
}
