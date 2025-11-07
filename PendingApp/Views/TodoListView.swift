//
//  TodoListView.swift
//  PendingApp
//
//  Created by Bryan Meza on 06/11/25.
//


import SwiftUI

struct TodoListView: View {
    @StateObject private var viewModel = TodoViewModel()
    @State private var showingAddTodo = false
    @State private var selectedTodo: Todo?
    @State private var showingEditTodo = false
    
    var body: some View {
        NavigationView {
            VStack {
                if viewModel.isLoading {
                    ProgressView("Cargando pendientes...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.todos.isEmpty {
                    VStack {
                        Image(systemName: "list.clipboard")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text("No hay pendientes")
                            .font(.title2)
                            .foregroundColor(.gray)
                        Text("Agrega tu primer pendiente")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(viewModel.todos) { todo in
                            TodoRowView(todo: todo) {
                                selectedTodo = todo
                                showingEditTodo = true
                            }
                        }
                        .onDelete(perform: deleteTodos)
                    }
                    .refreshable {
                        viewModel.loadTodos()
                    }
                }
                
                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .padding()
                }
            }
            .navigationTitle("Pendientes")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Actualizar") {
                        viewModel.loadTodos()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Agregar") {
                        showingAddTodo = true
                    }
                }
            }
            .sheet(isPresented: $showingAddTodo) {
                AddTodoView(viewModel: viewModel)
            }
            .sheet(item: $selectedTodo) { todo in
                EditTodoView(todo: todo, viewModel: viewModel)
            }
        }
    }
    
    private func deleteTodos(offsets: IndexSet) {
        for index in offsets {
            let todo = viewModel.todos[index]
            viewModel.deleteTodo(todo)
        }
    }
}

#Preview {
    TodoListView()
}