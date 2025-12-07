import Vapor

struct Note: Content {
    var id: UUID?
    var title: String
    var body: String
}