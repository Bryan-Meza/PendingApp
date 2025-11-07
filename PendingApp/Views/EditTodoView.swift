import SwiftUI
import Combine

struct EditTodoView: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var viewModel: TodoViewModel
    let todo: Todo
    
    @State private var nombre: String
    @State private var descripcion: String
    @State private var fecha: Date
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    init(todo: Todo, viewModel: TodoViewModel) {
        self.todo = todo
        self.viewModel = viewModel
        
        // Inicializar los estados con los valores del todo
        self._nombre = State(initialValue: todo.nombre)
        self._descripcion = State(initialValue: todo.descripcion)
        
        // Convertir la fecha string a Date
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        if let date = dateFormatter.date(from: todo.fecha) {
            self._fecha = State(initialValue: date)
        } else {
            self._fecha = State(initialValue: Date())
        }
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Información del Pendiente")) {
                    TextField("Nombre", text: $nombre)
                    TextField("Descripción", text: $descripcion, axis: .vertical)
                        .lineLimit(3...6)
                    DatePicker("Fecha", selection: $fecha, displayedComponents: .date)
                }
                
                if let errorMessage = errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Editar Pendiente")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") {
                        updateTodo()
                    }
                    .disabled(nombre.isEmpty || isLoading)
                }
            }
        }
    }
    
    private func updateTodo() {
        isLoading = true
        errorMessage = nil
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let fechaString = dateFormatter.string(from: fecha)
        
        viewModel.updateTodo(id: todo.id, nombre: nombre, descripcion: descripcion, fecha: fechaString)
            .sink(
                receiveCompletion: { completion in
                    isLoading = false
                    if case .failure(let error) = completion {
                        errorMessage = "Error al actualizar pendiente: \(error.localizedDescription)"
                    }
                },
                receiveValue: { success in
                    if success {
                        presentationMode.wrappedValue.dismiss()
                    } else {
                        errorMessage = "Error al actualizar el pendiente"
                    }
                }
            )
            .store(in: &Set<AnyCancellable>())
    }
}