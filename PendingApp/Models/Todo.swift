import Foundation

// Modelo para un pendiente individual
struct Todo: Codable, Identifiable {
    let id: Int
    let nombre: String
    let descripcion: String
    let fecha: String
}

// Modelo para la respuesta de la API
struct TodosResponse: Codable {
    let todos: [Todo]
}

struct TodoResponse: Codable {
    let todo: [Todo]
}