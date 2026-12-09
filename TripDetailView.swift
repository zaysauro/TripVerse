import SwiftUI

struct TripDetailView: View {
    @EnvironmentObject var tripData: TripData
    @State var tripPlan: TripPlan
    @State private var showingAddDay = false
    @State private var hasChanges = false

    var body: some View {
        VStack {
            List {
                Section(header: Text("Informações da Viagem")) {
                    Text("Título: \(tripPlan.title)")
                    Text("Destino: \(tripPlan.destination)")
                    Text("Início: \(tripPlan.startDate, format: .dateTime.day().month().year())")
                    Text("Fim: \(tripPlan.endDate, format: .dateTime.day().month().year())")
                }

                Section(header:
                    HStack {
                        Text("Planos Diários")
                        Spacer()
                        Button {
                            showingAddDay = true
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                        }
                    }
                ) {
                    if tripPlan.dayPlans.isEmpty {
                        Text("Nenhum plano diário adicionado.")
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(tripPlan.dayPlans.indices, id: \.self) { index in
                            NavigationLink {
                                DayPlanDetailView(
                                    dayPlan: $tripPlan.dayPlans[index],
                                    tripPlan: $tripPlan
                                )
                                .environmentObject(tripData)
                            } label: {
                                Text(tripPlan.dayPlans[index].date, style: .date)
                            }
                        }
                        .onDelete(perform: deleteDayPlan)
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
        .navigationTitle(tripPlan.title)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingAddDay) {
            AddDayPlanView(tripPlan: $tripPlan)
                .environmentObject(tripData)
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Salvar") {
                    tripData.updateTrip(tripPlan)
                    hasChanges = false
                }
                .disabled(tripPlan.title.trimmingCharacters(in: .whitespaces).isEmpty || tripPlan.destination.trimmingCharacters(in: .whitespaces).isEmpty || !hasChanges)
            }
        }
        .onChange(of: tripPlan) { _ in
            hasChanges = true
        }
    }

    private func deleteDayPlan(at offsets: IndexSet) {
        tripPlan.dayPlans.remove(atOffsets: offsets)
    }
}

#Preview {
    TripDetailView(tripPlan: TripPlan(title: "Viagem Exemplo", destination: "Rio de Janeiro", startDate: Date(), endDate: Date()))
        .environmentObject(TripData())
}
