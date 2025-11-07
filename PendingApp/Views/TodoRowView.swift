import SwiftUI

struct TodoRowView: View {
    let todo: Todo
    let onEdit: () -> Void
    @StateObject private var viewModel = TodoViewModel()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(todo.nombre)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    if !todo.descripcion.isEmpty {
                        Text(todo.descripcion)
                            .font(.body)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    
                    HStack {
                        Image(systemName: "calendar")
                            .foregroundColor(.blue)
                            .font(.caption)
                        
                        Text(viewModel.formatDate(todo.fecha))
                            .font(.caption)
                            .foregroundColor(.blue)
                        
                        Spacer()
                        
                        Text("ID: \(todo.id)")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .foregroundColor(.blue)
                        .font(.system(size: 16))
                }
                .buttonStyle(BorderlessButtonStyle())
            }
        }
        .padding(.vertical, 2)
    }
}