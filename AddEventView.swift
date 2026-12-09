import SwiftUI

struct AddEventView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var tripData: TripData

    @Binding var dayPlan: DayPlan
    @State private var title = ""
    @State private var description = ""
    @State private var time = Date()

    var isFormValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty &&
        !description.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Novo Evento")) {
                    TextField("Título", text: $title)
                        .accessibilityLabel("Título do evento")
                    TextField("Descrição", text: $description)
                        .accessibilityLabel("Descrição do evento")
                    DatePicker("Horário", selection: $time, displayedComponents: .hourAndMinute)
                        .accessibilityLabel("Selecione o horário do evento")
                }
            }
            .navigationTitle("Adicionar Evento")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        let newEvent = Event(title: title, description: description, time: time)
                        dayPlan.events.append(newEvent)
                        dismiss()
                    }
                    .disabled(!isFormValid)
                }
            }
        }
    }
}

#Preview {
    AddEventView(dayPlan: .constant(DayPlan(date: Date())))
        .environmentObject(TripData())
}
