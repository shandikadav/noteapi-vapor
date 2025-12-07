import Vapor

actor NotesStorage {
    var notes: [Note] = []

    func add(_ note: Note) {
        notes.append(note)
    }

    func getAll() ->[Note] {
        return notes
    }

    func delete(id: UUID) -> Bool {
        if let index = notes.firstIndex(where: {$0.id == id}) {
            notes.remove(at: index)
            return true
        }
        return false
    }

    func update(id: UUID, newNote: Note) -> Bool {
        if let index = notes.firstIndex(where: {$0.id == id}) {
            var newNoteData = newNote
            newNoteData.id = id

            notes[index] = newNoteData
            return true
        }
        return false
    }
}

let storage = NotesStorage()

func routes(_ app: Application) throws {
    app.get {
        req async in 
        "Server NoteAPI Ready!"
    }

    app.post("notes") { req async throws -> Note in
        var note = try req.content.decode(Note.self)

        note.id = UUID()
        await storage.add(note)
        return note
    }

    app.get("notes") { req async -> [Note] in
        return await storage.getAll()
    }

    app.delete("notes", ":noteID") { req async throws -> HTTPStatus in 
        guard let id = req.parameters.get("noteID", as: UUID.self) else {
            throw Abort(.badRequest, reason: "ID not valid!")
        }

        let deleteSuccess = await storage.delete(id: id)

        if deleteSuccess {
            return .ok
        } else {
            return .notFound
        }
    }

    app.put("notes", ":noteID") { req async throws -> HTTPStatus in 
        guard let id = req.parameters.get("noteID", as: UUID.self) else {
            throw Abort(.badRequest, reason: "ID Not valid!")
        }

        let newData = try req.content.decode(Note.self)
        let updateSuccess = await storage.update(id: id, newNote: newData)

        if updateSuccess {
            return .ok
        } else {
            return .notFound
        }
    }
}