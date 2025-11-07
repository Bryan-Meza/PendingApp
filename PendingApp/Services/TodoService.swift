import Foundation
import Combine

class TodoService: ObservableObject {
    private let baseURL = "http://localhost:3000" // Cambia por tu URL
    
    func getAllTodos() -> AnyPublisher<[Todo], Error> {
        guard let url = URL(string: "\(baseURL)/pendientes") else {
            return Fail(error: URLError(.badURL))
                .eraseToAnyPublisher()
        }
        
        return URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: TodosResponse.self, decoder: JSONDecoder())
            .map(\.todos)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func getTodo(id: Int) -> AnyPublisher<Todo?, Error> {
        guard let url = URL(string: "\(baseURL)/pendientes/\(id)") else {
            return Fail(error: URLError(.badURL))
                .eraseToAnyPublisher()
        }
        
        return URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: TodoResponse.self, decoder: JSONDecoder())
            .map { response in
                response.todo.first
            }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func addTodo(nombre: String, descripcion: String, fecha: String) -> AnyPublisher<Todo?, Error> {
        guard let url = URL(string: "\(baseURL)/pendientes/add") else {
            return Fail(error: URLError(.badURL))
                .eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = [
            "nombre": nombre,
            "descripcion": descripcion,
            "fecha": fecha
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        } catch {
            return Fail(error: error)
                .eraseToAnyPublisher()
        }
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .map(\.data)
            .decode(type: TodoResponse.self, decoder: JSONDecoder())
            .map { response in
                response.todo.first
            }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func updateTodo(id: Int, nombre: String, descripcion: String, fecha: String) -> AnyPublisher<Todo?, Error> {
        guard let url = URL(string: "\(baseURL)/pendientes/update/\(id)") else {
            return Fail(error: URLError(.badURL))
                .eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = [
            "nombre": nombre,
            "descripcion": descripcion,
            "fecha": fecha
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        } catch {
            return Fail(error: error)
                .eraseToAnyPublisher()
        }
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .map(\.data)
            .decode(type: TodoResponse.self, decoder: JSONDecoder())
            .map { response in
                response.todo.first
            }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func deleteTodo(id: Int) -> AnyPublisher<Bool, Error> {
        guard let url = URL(string: "\(baseURL)/pendientes/delete/\(id)") else {
            return Fail(error: URLError(.badURL))
                .eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .tryMap { output in
                if let httpResponse = output.response as? HTTPURLResponse {
                    return httpResponse.statusCode == 200
                }
                return false
            }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}