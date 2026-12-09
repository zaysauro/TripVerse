import SwiftUI

struct AddDayPlanView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var tripData: TripData

    @Binding var tripPlan: TripPlan
    @State private var selectedDate = Date()
    @State private var showDuplicateAlert = false

    var isDuplicateDate: Bool {
        tripPlan.dayPlans.contains(where: { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) })
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Novo Dia")) {
                    DatePicker("Data", selection: $selectedDate, displayedComponents: .date)
                }
            }
            .navigationTitle("Adicionar Dia")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        if isDuplicateDate {
                            showDuplicateAlert = true
                        } else {
                            let newDay = DayPlan(date: selectedDate)
                            tripPlan.dayPlans.append(newDay)
                            dismiss()
                        }
                    }
                    .disabled(isDuplicateDate)
                }
            }
            .alert("Data duplicada", isPresented: $showDuplicateAlert, actions: {
                Button("OK", role: .cancel) { }
            }, message: {
                Text("Já existe um dia planejado para essa data na viagem.")
            })
        }
    }
}

#Preview {
    AddDayPlanView(tripPlan: .constant(
        TripPlan(title: "Viagem Exemplo", destination: "Tóquio", startDate: Date(), endDate: Date())
    ))
    .environmentObject(TripData())
}
