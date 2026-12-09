import SwiftUI

struct DayPlanDetailView: View {
    @Binding var dayPlan: DayPlan
    @Binding var tripPlan: TripPlan
    @EnvironmentObject var tripData: TripData

    @State private var showingAddEvent = false

    var body: some View {
        List {
            Section(header: Text("Data")) {
                Text(dayPlan.date, style: .date)
            }

            Section(header:
                HStack {
                    Text("Eventos Planejados")
                        .font(.headline)
                    Spacer()
                    Button {
                        showingAddEvent = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .accessibilityLabel("Adicionar evento")
                    .accessibilityHint("Abre a tela para adicionar um novo evento ao plano do dia")
                }
                .padding(.vertical, 4)
            ) {
                if dayPlan.events.isEmpty {
                    Text("Nenhum evento planejado.")
                        .italic()
                        .foregroundColor(.secondary)
                        .padding(.vertical, 8)
                } else {
                    ForEach(dayPlan.events) { event in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(event.title)
                                .font(.headline)
                            Text(event.description)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text("Horário: \(event.time.formatted(date: .omitted, time: .shortened))")
                                .font(.caption)
                                .foregroundColor(.blue)
                        }
                        .padding(.vertical, 8)
                    }
                    .onDelete(perform: deleteEvent)
                }
            }
        }
        .navigationTitle("Plano do Dia")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingAddEvent) {
            AddEventView(dayPlan: $dayPlan)
                .environmentObject(tripData)
        }
    }

    private func deleteEvent(at offsets: IndexSet) {
        dayPlan.events.remove(atOffsets: offsets)
    }
}

#Preview {
    NavigationStack {
        DayPlanDetailView(
            dayPlan: .constant(DayPlan(date: Date())),
            tripPlan: .constant(TripPlan(title: "Exemplo", destination: "Roma", startDate: Date(), endDate: Date()))
        )
        .environmentObject(TripData())
    }
}
