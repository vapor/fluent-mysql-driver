import FluentBenchmark
import FluentSQL
import Logging
import MySQLKit
import MySQLNIO
import NIOCore
import NIOSSL
import SQLKit
import Testing

@testable import FluentMySQLDriver

@Suite(.serialized)
struct FluentMySQLDriverTests {
    @Test func aggregate() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testAggregate() }
    @Test func array() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testArray() }
    @Test func batch() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testBatch() }
    @Test func child() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testChild() }
    @Test func children() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testChildren() }
    @Test func codable() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testCodable() }
    @Test func chunk() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testChunk() }
    @Test func compositeID() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testCompositeID() }
    @Test func crud() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testCRUD() }
    @Test func eagerLoad() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testEagerLoad() }
    @Test func `enum`() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testEnum() }
    @Test func filter() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testFilter() }
    @Test func group() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testGroup() }
    @Test func id() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testID() }
    @Test func join() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testJoin() }
    @Test func middleware() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testMiddleware() }
    @Test func migrator() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testMigrator() }
    @Test func model() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testModel() }
    @Test func optionalParent() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testOptionalParent() }
    @Test func pagination() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testPagination() }
    @Test func parent() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testParent() }
    @Test func performance() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testPerformance() }
    @Test func range() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testRange() }
    @Test func schema() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testSchema() }
    @Test func set() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testSet() }
    @Test func siblings() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testSiblings() }
    @Test func softDelete() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testSoftDelete() }
    @Test func sort() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testSort() }
    @Test func sql() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testSQL() }
    @Test func timestamp() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testTimestamp() }
    @Test func transaction() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testTransaction() }
    @Test func unique() throws { let dbs = try self.setup(); defer { dbs.shutdown() }; try FluentBenchmarker(databases: dbs).testUnique() }

    #if swift(>=6.4)
    @Test
    func databaseError() async throws {
        let dbs = try self.setup(); defer { await dbs.shutdownAsync() }; let db = dbs.database(logger: .init(label: ""), on: self.eventLoopGroup.any())!
        let sql = db as! any SQLDatabase, mysql = db as! any MySQLDatabase

        let error1 = try await #require(throws: (any Error).self) { try await sql.raw("asdf").run() }
        #expect(((error1 as? any DatabaseError)?.isSyntaxError ?? false))
        #expect(!((error1 as? any DatabaseError)?.isConstraintFailure ?? true))
        #expect(!((error1 as? any DatabaseError)?.isConnectionClosed ?? true))

        try await sql.drop(table: "foo").ifExists().run()
        try await sql.create(table: "foo").column("name", type: .text, .unique).run()
        try await sql.insert(into: "foo").columns("name").values("bar").run()

        let error2 = try await #require(throws: (any Error).self) { try await sql.insert(into: "foo").columns("name").values("bar").run() }
        #expect(!((error2 as? any DatabaseError)?.isSyntaxError ?? true))
        #expect(((error2 as? any DatabaseError)?.isConstraintFailure ?? false))
        #expect(!((error2 as? any DatabaseError)?.isConnectionClosed ?? true))

        let error3 = try await #require(throws: (any Error).self) {
            try await mysql.withConnection { conn in
                conn.close().flatMap {
                    conn.sql().insert(into: "foo").columns("name").values("bar").run()
                }
            }.get()
        }
        #expect(!((error3 as? any DatabaseError)?.isSyntaxError ?? true))
        #expect(!((error3 as? any DatabaseError)?.isConstraintFailure ?? true))
        #expect(((error3 as? any DatabaseError)?.isConnectionClosed ?? false))
    }
    #endif

    #if swift(>=6.4)
    @Test
    func clarityModel() async throws {
        final class Clarity: Model, @unchecked Sendable {
            static let schema = "clarities"

            @ID(custom: .id, generatedBy: .database) var id: Int?
            @Field(key: "at") var at: Date
            @Field(key: "cloud_condition") var cloudCondition: Int
            @Field(key: "wind_condition") var windCondition: Int
            @Field(key: "rain_condition") var rainCondition: Int
            @Field(key: "day_condition") var daylightCondition: Int
            @Field(key: "sky_temperature") var skyTemperature: Double?
            @Field(key: "sensor_temperature") var sensorTemperature: Double?
            @Field(key: "ambient_temperature") var ambientTemperature: Double
            @Field(key: "dewpoint_temperature") var dewpointTemperature: Double
            @Field(key: "wind_speed") var windSpeed: Double?
            @Field(key: "humidity") var humidity: Double
            @Field(key: "daylight") var daylight: Int
            @Field(key: "rain") var rain: Bool
            @Field(key: "wet") var wet: Bool
            @Field(key: "heater") var heater: Double
            @Field(key: "close_requested") var closeRequested: Bool

            init() {}
        }

        struct CreateClarity: AsyncMigration {
            func prepare(on database: any Database) async throws {
                try await database.schema("clarities")
                    .field("id", .int, .identifier(auto: true))
                    .field("at", .datetime, .required)
                    .field("cloud_condition", .int, .required)
                    .field("wind_condition", .int, .required)
                    .field("rain_condition", .int, .required)
                    .field("day_condition", .int, .required)
                    .field("sky_temperature", .float)
                    .field("sensor_temperature", .float)
                    .field("ambient_temperature", .float, .required)
                    .field("dewpoint_temperature", .float, .required)
                    .field("wind_speed", .float)
                    .field("humidity", .double, .required)
                    .field("daylight", .int, .required)
                    .field("rain", .bool, .required)
                    .field("wet", .bool, .required)
                    .field("heater", .float, .required)
                    .field("close_requested", .bool, .required)
                    .create()
            }

            func revert(on database: any Database) async throws {
                try await database.schema("clarities").delete()
            }
        }

        let dbs = try self.setup(); defer { await dbs.shutdownAsync() }; let db = dbs.database(logger: .init(label: ""), on: self.eventLoopGroup.any())!

        try await CreateClarity().prepare(on: db)

        do {
            let now = Date()
            let clarity = Clarity()
            clarity.at = now
            clarity.cloudCondition = 1
            clarity.windCondition = 2
            clarity.rainCondition = 3
            clarity.daylightCondition = 4
            clarity.skyTemperature = nil
            clarity.sensorTemperature = nil
            clarity.ambientTemperature = 20.0
            clarity.dewpointTemperature = -3.0
            clarity.windSpeed = nil
            clarity.humidity = 59.1
            clarity.daylight = 12
            clarity.rain = false
            clarity.wet = true
            clarity.heater = 10
            clarity.closeRequested = false
            try await clarity.create(on: db)

            let dbClarity = try await Clarity.query(on: db).first()
            #expect(dbClarity?.at.description == now.description)
            #expect(dbClarity?.cloudCondition == 1)
            #expect(dbClarity?.windCondition == 2)
            #expect(dbClarity?.rainCondition == 3)
            #expect(dbClarity?.daylightCondition == 4)
            #expect(dbClarity?.skyTemperature == nil)
            #expect(dbClarity?.sensorTemperature == nil)
            #expect(dbClarity?.ambientTemperature == 20.0)
            #expect(dbClarity?.dewpointTemperature == -3.0)
            #expect(dbClarity?.windSpeed == nil)
            #expect(dbClarity?.humidity == 59.1)
            #expect(dbClarity?.daylight == 12)
            #expect(dbClarity?.rain == false)
            #expect(dbClarity?.wet == true)
            #expect(dbClarity?.heater == 10)
            #expect(dbClarity?.closeRequested == false)
        } catch {
            try? await CreateClarity().revert(on: db)
            throw error
        }
        try await CreateClarity().revert(on: db)
    }
    #endif

    #if swift(>=6.4)
    @Test
    func boolFilter() async throws {
        final class Clarity: Model, @unchecked Sendable {
            static let schema = "clarities"

            @ID(custom: .id, generatedBy: .database)
            var id: Int?

            @Field(key: "rain")
            var rain: Bool

            init() {}

            init(rain: Bool) {
                self.rain = rain
            }
        }

        struct CreateClarity: AsyncMigration {
            func prepare(on database: any Database) async throws {
                try await database.schema("clarities")
                    .field("id", .int, .identifier(auto: true))
                    .field("rain", .bool, .required)
                    .create()
            }

            func revert(on database: any Database) async throws {
                try await database.schema("clarities").delete()
            }
        }

        let dbs = try self.setup(); defer { await dbs.shutdownAsync() }; let db = dbs.database(logger: .init(label: ""), on: self.eventLoopGroup.any())!

        try await CreateClarity().prepare(on: db)

        do {
            let trueValue = Clarity(rain: true)
            let falseValue = Clarity(rain: false)

            try await trueValue.save(on: db)
            try await falseValue.save(on: db)

            #expect(try await Clarity.query(on: db).count() == 2)
            #expect(try await Clarity.query(on: db).filter(\.$rain == true).first()?.id == trueValue.id)
            #expect(try await Clarity.query(on: db).filter(\.$rain == false).first()?.id == falseValue.id)
        } catch {
            try? await CreateClarity().revert(on: db)
            throw error
        }
        try await CreateClarity().revert(on: db)
    }
    #endif

    #if swift(>=6.4)
    @Test
    func dateDecoding() async throws {
        final class Clarity: Model, @unchecked Sendable {
            static let schema = "clarities"

            @ID(custom: .id, generatedBy: .database)
            var id: Int?

            @Field(key: "date")
            var date: Date

            init() {}

            init(date: Date) {
                self.date = date
            }
        }

        struct CreateClarity: AsyncMigration {
            func prepare(on database: any Database) async throws {
                try await database.schema("clarities")
                    .field("id", .int, .identifier(auto: true))
                    .field("date", .date, .required)
                    .create()
            }

            func revert(on database: any Database) async throws {
                try await database.schema("clarities").delete()
            }
        }

        let dbs = try self.setup(); defer { await dbs.shutdownAsync() }; let db = dbs.database(logger: .init(label: ""), on: self.eventLoopGroup.any())!

        try await CreateClarity().prepare(on: db)

        do {
            let formatter = DateFormatter()
            formatter.timeZone = TimeZone(secondsFromGMT: 0)!
            formatter.dateFormat = "yyyy-MM-dd"

            let firstDate = formatter.date(from: "2020-01-01")!
            let secondDate = formatter.date(from: "1994-05-23")!
            let trueValue = Clarity(date: firstDate)
            let falseValue = Clarity(date: secondDate)

            try await trueValue.save(on: db)
            try await falseValue.save(on: db)

            let receivedModels = try await Clarity.query(on: db).all()
            #expect(receivedModels.count == 2)
            #expect(receivedModels[0].date == firstDate)
            #expect(receivedModels[1].date == secondDate)
        } catch {
            try? await CreateClarity().revert(on: db)
            throw error
        }
        try await CreateClarity().revert(on: db)
    }
    #endif

    #if swift(>=6.4)
    @Test
    func char36UUID() async throws {
        final class Foo: Model, @unchecked Sendable {
            static let schema = "foos"

            @ID(key: .id)
            var id: UUID?

            @Field(key: "bar")
            var _bar: String

            var bar: UUID {
                get { UUID(uuidString: self._bar)! }
                set { self._bar = newValue.uuidString }
            }

            init() {}

            init(id: UUID? = nil, bar: UUID) {
                self.id = id
                self.bar = bar
            }
        }

        let dbs = try self.setup(); defer { await dbs.shutdownAsync() }; let db = dbs.database(logger: .init(label: ""), on: self.eventLoopGroup.any())!
        let mysql = db as! any MySQLDatabase

        try await mysql.sql().drop(table: "foos").ifExists().run()
        try await db.schema("foos")
            .id()
            .field("bar", .sql(unsafeRaw: "CHAR(36)"), .required)
            .create()

        do {
            let foo = Foo(bar: .init())
            try await foo.create(on: db)
            #expect(foo.id != nil)

            let fetched = try await Foo.find(foo.id, on: db)
            #expect(fetched?.bar == foo.bar)
        } catch {
            try? await db.schema("foos").delete()
        }
        try await db.schema("foos").delete()
    }
    #endif

    #if swift(>=6.4)
    @Test
    func bindingEncodeFailures() async throws {
        struct FailingDataType: Codable, MySQLDataConvertible, Equatable {
            init() {}
            init?(mysqlData: MySQLData) { nil }
            var mysqlData: MySQLData? { nil }
        }
        final class M: Model, @unchecked Sendable {
            static let schema = "s"
            @ID var id
            @Field(key: "f") var f: FailingDataType
            init() { self.f = .init() }
        }

        let dbs = try self.setup(); defer { await dbs.shutdownAsync() }; let db = dbs.database(logger: .init(label: ""), on: self.eventLoopGroup.any())!

        await #expect(throws: EncodingError.self) { try await M.query(on: db).filter(\.$f == .init()).all() }
        await #expect(throws: EncodingError.self) { try await M().create(on: db) }
        await #expect(throws: EncodingError.self) { try await db.schema("s").field("f", .custom(SQLBind(FailingDataType()))).create() }
    }
    #endif

    #if swift(>=6.4)
    @Test
    func miscSQLDatabaseSupport() async throws {
        let dbs = try self.setup(); defer { await dbs.shutdownAsync() }; let db = dbs.database(logger: .init(label: ""), on: self.eventLoopGroup.any())!

        #expect((db as? any SQLDatabase)?.queryLogLevel == .debug)
        #expect(try await (db as? any SQLDatabase)?.withSession { $0.dialect.name } == (db as? any SQLDatabase)?.dialect.name)

        final class M: Model, @unchecked Sendable {
            static let schema = "s"
            @ID var id
            @OptionalField(key: "k") var k: Int?
            init() {}
        }
        try await (db as? any SQLDatabase)?.drop(table: M.schema).ifExists().run()
        try await (db as? any SQLDatabase)?.create(table: M.schema).column(
            "id", type: .custom(SQLRaw("varbinary(16)")), .primaryKey(autoIncrement: false)
        ).run()
        #expect(try await (db as? any SQLDatabase)?.select().column("id").from(M.schema).first(decodingFluent: M.self)?.k == nil)
        try await (db as? any SQLDatabase)?.drop(table: M.schema).run()
    }
    #endif

    @Test
    func lastInsertRow() throws {
        #expect(!LastInsertRow(lastInsertID: 0, customIDKey: nil).description.isEmpty)
        let row = LastInsertRow(lastInsertID: nil, customIDKey: nil)
        #expect(!row.description.isEmpty)
        #expect(row.schema("").description == row.description)
        #expect(try row.decodeNil(.id) == false)
        #expect(throws: DecodingError.self) { try row.decode(.id, as: String.self) }
        #expect(throws: DecodingError.self) { try row.decode("foo", as: Int.self) }
        #expect(throws: DecodingError.self) { try row.decode(.id, as: Int.self) }
    }

    #if swift(>=6.4)
    @Test
    func neverInvokedDatabaseOutputCodePath() async throws {
        final class M: Model, @unchecked Sendable {
            static let schema = "s"
            @ID var id
            init() {}
        }

        let dbs = try self.setup(); defer { await dbs.shutdownAsync() }; let db = dbs.database(logger: .init(label: ""), on: self.eventLoopGroup.any())!

        try await (db as? any SQLDatabase)?.drop(table: M.schema).ifExists().run()
        try await db.schema(M.schema).id().create()
        do {
            try await M().create(on: db)
            try await db.execute(
                query: M.query(on: db).field(\.$id).query, onOutput: { XCTAssert((try? $0.decodeNil("not a real key")) ?? false) }
            ).get()
        } catch {
            try? await db.schema(M.schema).delete()
            throw error
        }
        try await db.schema(M.schema).delete()
    }
    #endif

    @Test
    func miscConfigMethods() throws {
        #expect((try DatabaseConfigurationFactory.mysql(unixDomainSocketPath: "/", username: "", password: "").make() as? FluentMySQLConfiguration) != nil)
        #expect(throws: Never.self) { try DatabaseConfigurationFactory.mysql(url: "mysql://user@host/db") }
        #expect(throws: (any Error).self) { try DatabaseConfigurationFactory.mysql(url: "notmysql://foo@bar") }
        #expect(throws: (any Error).self) { try DatabaseConfigurationFactory.mysql(url: "not$a$valid$url://") }
        #expect(throws: Never.self) { try DatabaseConfigurationFactory.mysql(url: .init(string: "mysql://user@host/db")!) }
        #expect(throws: (any Error).self) { try DatabaseConfigurationFactory.mysql(url: .init(string: "notmysql://foo@bar")!) }
        #expect(DatabaseID.mysql.string == "mysql")
    }

    #if swift(>=6.4)
    @Test
    func nestedTransaction() async throws {
        let dbs = try self.setup(); defer { await dbs.shutdownAsync() }; let db = dbs.database(logger: .init(label: ""), on: self.eventLoopGroup.any())!

        #expect(try await db.transaction { try await ($0 as! FluentMySQLDatabase).transaction { _ in 1 } } == 1)
    }
    #endif

    @Test
    func testCoverageOfConfigMethods() throws {
        #expect(try DatabaseConfigurationFactory.mysql(unixDomainSocketPath: "/", username: "", password: "", database: "", maxConnectionsPerEventLoop: 0, connectionPoolTimeout: .zero, pruneInterval: nil, maxIdleTimeBeforePruning: .zero, encoder: .init(), decoder: .init(), sqlLogLevel: .debug).make().middleware.isEmpty)
        #expect(try DatabaseConfigurationFactory.mysql(unixDomainSocketPath: "/", username: "", password: "", database: "", maxConnectionsPerEventLoop: 0, connectionPoolTimeout: .zero, encoder: .init(), decoder: .init(), sqlLogLevel: .debug).make().middleware.isEmpty)

        #expect(try DatabaseConfigurationFactory.mysql(url: "mysql://u:p@h:1/d", maxConnectionsPerEventLoop: 0, connectionPoolTimeout: .zero, pruneInterval: nil, maxIdleTimeBeforePruning: .zero, encoder: .init(), decoder: .init(), sqlLogLevel: .debug).make().middleware.isEmpty)
        #expect(try DatabaseConfigurationFactory.mysql(url: "mysql://u:p@h:1/d", maxConnectionsPerEventLoop: 0, connectionPoolTimeout: .zero, encoder: .init(), decoder: .init(), sqlLogLevel: .debug).make().middleware.isEmpty)

        #expect(try DatabaseConfigurationFactory.mysql(url: URL(string: "mysql://u:p@h:1/d")!, maxConnectionsPerEventLoop: 0, connectionPoolTimeout: .zero, pruneInterval: nil, maxIdleTimeBeforePruning: .zero, encoder: .init(), decoder: .init(), sqlLogLevel: .debug).make().middleware.isEmpty)
        #expect(try DatabaseConfigurationFactory.mysql(url: URL(string: "mysql://u:p@h:1/d")!, maxConnectionsPerEventLoop: 0, connectionPoolTimeout: .zero, encoder: .init(), decoder: .init(), sqlLogLevel: .debug).make().middleware.isEmpty)

        #expect(DatabaseConfigurationFactory.mysql(hostname: "", port: 0, username: "", password: "", database: "", tlsConfiguration: nil, maxConnectionsPerEventLoop: 0, connectionPoolTimeout: .zero, pruneInterval: nil, maxIdleTimeBeforePruning: .zero, encoder: .init(), decoder: .init(), sqlLogLevel: .debug).make().middleware.isEmpty)
        #expect(DatabaseConfigurationFactory.mysql(hostname: "", port: 0, username: "", password: "", database: "", tlsConfiguration: nil, maxConnectionsPerEventLoop: 0, connectionPoolTimeout: .zero, encoder: .init(), decoder: .init(), sqlLogLevel: .debug).make().middleware.isEmpty)

        #expect(DatabaseConfigurationFactory.mysql(configuration: .init(hostname: "", port: 0, username: "", password: "", database: "", tlsConfiguration: nil), maxConnectionsPerEventLoop: 0, connectionPoolTimeout: .zero, pruneInterval: nil, maxIdleTimeBeforePruning: .zero, encoder: .init(), decoder: .init(), sqlLogLevel: .debug).make().middleware.isEmpty)
        #expect(DatabaseConfigurationFactory.mysql(configuration: .init(hostname: "", port: 0, username: "", password: "", database: "", tlsConfiguration: nil), maxConnectionsPerEventLoop: 0, connectionPoolTimeout: .zero, encoder: .init(), decoder: .init(), sqlLogLevel: .debug).make().middleware.isEmpty)
    }

    var eventLoopGroup: any EventLoopGroup { MultiThreadedEventLoopGroup.singleton }
    var threadPool: NIOThreadPool { .singleton }

    func setup() throws -> Databases {
        #expect(isLoggingConfigured)
        let dbs = Databases(threadPool: self.threadPool, on: self.eventLoopGroup)

        var tls = TLSConfiguration.makeClientConfiguration()
        tls.certificateVerification = .none
        let databaseA = env("MYSQL_DATABASE_A") ?? "test_database"
        let databaseB = env("MYSQL_DATABASE_B") ?? "test_database"
        dbs.use(
            .mysql(
                hostname: env("MYSQL_HOSTNAME_A") ?? "localhost",
                port: env("MYSQL_PORT_A").flatMap(Int.init) ?? 3306,
                username: env("MYSQL_USERNAME_A") ?? "test_username",
                password: env("MYSQL_PASSWORD_A") ?? "test_password",
                database: databaseA,
                tlsConfiguration: tls,
                connectionPoolTimeout: .seconds(10),
                pruneInterval: .seconds(30),
                maxIdleTimeBeforePruning: .seconds(60)
            ), as: .a)

        dbs.use(
            .mysql(
                hostname: env("MYSQL_HOSTNAME_B") ?? "localhost",
                port: env("MYSQL_PORT_B").flatMap(Int.init) ?? 3306,
                username: env("MYSQL_USERNAME_B") ?? "test_username",
                password: env("MYSQL_PASSWORD_B") ?? "test_password",
                database: databaseB,
                tlsConfiguration: tls,
                connectionPoolTimeout: .seconds(10),
                pruneInterval: .seconds(30),
                maxIdleTimeBeforePruning: .seconds(60)
            ), as: .b)

        return dbs
    }
}

extension DatabaseID {
    static let a = DatabaseID(string: "mysql_a")
    static let b = DatabaseID(string: "mysql_b")
}

func env(_ name: String) -> String? {
    ProcessInfo.processInfo.environment[name]
}

let isLoggingConfigured: Bool = {
    LoggingSystem.bootstrap { label in
        var handler = StreamLogHandler.standardOutput(label: label)
        handler.logLevel = env("LOG_LEVEL").flatMap { .init(rawValue: $0) } ?? .info
        return handler
    }
    return true
}()
