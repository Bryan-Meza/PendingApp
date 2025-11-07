import SwiftUI
import Combine

struct AddTodoView: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var viewModel: TodoViewModel
    
    @State private var nombre = ""
    @State private var descripcion = ""
    @State private var fecha = Date()
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Información del Pendiente")) {
                    TextField("Nombre", text: $nombre)
                    TextField("Descripción (opcional)", text: $descripcion, axis: .vertical)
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
            .navigationTitle("Nuevo Pendiente")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") {
                        addTodo()
                    }
                    .disabled(nombre.isEmpty || isLoading)
                }
            }
        }
    }
    
    private func addTodo() {
        isLoading = true
        errorMessage = nil
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let fechaString = dateFormatter.string(from: fecha)
        
        viewModel.addTodo(nombre: nombre, descripcion: descripcion, fecha: fechaString)
            .sink(
                receiveCompletion: { completion in
                    isLoading = false
                    if case .failure(let error) = completion {
                        errorMessage = "Error al crear pendiente: \(error.localizedDescription)"
                    }
                },
                receiveValue: { success in
                    if success {
                        presentationMode.wrappedValue.dismiss()
                    } else {
                        errorMessage = "Error al crear el pendiente"
                    }
                }
            )
            .store(in: &Set<AnyCancellable>())
    }
}