import SwiftUI

struct AddTripView: View {
    @EnvironmentObject var tripData: TripData
    @Environment(\.dismiss) var dismiss

    @State private var title = ""
    @State private var destination = ""
    @State private var startDate = Date()
    @State private var endDate = Date()

    var isFormValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty &&
        !destination.trimmingCharacters(in: .whitespaces).isEmpty &&
        startDate <= endDate
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Informações da Viagem")) {
                    // Título
                    TextField("Título", text: $title)
                        .autocapitalization(.words)
                        .disableAutocorrection(true)
                        .accessibilityLabel("Título da viagem")
                    // Destino
                    TextField("Destino", text: $destination)
                        .autocapitalization(.words)
                        .disableAutocorrection(true)
                        .accessibilityLabel("Destino da viagem")
                    // Datas
                    DatePicker("Data Início", selection: $startDate, displayedComponents: .date)
                        .accessibilityLabel("Data de início da viagem")
                    DatePicker("Data Fim", selection: $endDate, displayedComponents: .date)
                        .accessibilityLabel("Data de fim da viagem")
                }
            }
            .navigationTitle("Nova Viagem")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        let newTrip = TripPlan(title: title, destination: destination, startDate: startDate, endDate: endDate)
                        tripData.addTrip(newTrip)
                        dismiss()
                    }
                    .disabled(!isFormValid)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    AddTripView()
        .environmentObject(TripData())
}
