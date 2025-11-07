//
//  TodoViewModel.swift
//  PendingApp
//
//  Created by Bryan Meza on 06/11/25.
//


import Foundation
import Combine

class TodoViewModel: ObservableObject {
    @Published var todos: [Todo] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let todoService = TodoService()
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadTodos()
    }
    
    func loadTodos() {
        isLoading = true
        errorMessage = nil
        
        todoService.getAllTodos()
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = "Error al cargar pendientes: \(error.localizedDescription)"
                    }
                },
                receiveValue: { [weak self] todos in
                    self?.todos = todos
                }
            )
            .store(in: &cancellables)
    }
    
    func addTodo(nombre: String, descripcion: String, fecha: String) -> AnyPublisher<Bool, Error> {
        return todoService.addTodo(nombre: nombre, descripcion: descripcion, fecha: fecha)
            .map { todo in
                if let newTodo = todo {
                    DispatchQueue.main.async {
                        self.todos.append(newTodo)
                    }
                    return true
                }
                return false
            }
            .eraseToAnyPublisher()
    }
    
    func updateTodo(id: Int, nombre: String, descripcion: String, fecha: String) -> AnyPublisher<Bool, Error> {
        return todoService.updateTodo(id: id, nombre: nombre, descripcion: descripcion, fecha: fecha)
            .map { updatedTodo in
                if let updatedTodo = updatedTodo {
                    DispatchQueue.main.async {
                        if let index = self.todos.firstIndex(where: { $0.id == id }) {
                            self.todos[index] = updatedTodo
                        }
                    }
                    return true
                }
                return false
            }
            .eraseToAnyPublisher()
    }
    
    func deleteTodo(_ todo: Todo) {
        todoService.deleteTodo(id: todo.id)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        print("Error al eliminar: \(error)")
                    }
                },
                receiveValue: { [weak self] success in
                    if success {
                        self?.todos.removeAll { $0.id == todo.id }
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    func formatDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd" // Ajusta según el formato de tu API
        
        if let date = formatter.date(from: dateString) {
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
        
        return dateString
    }
}