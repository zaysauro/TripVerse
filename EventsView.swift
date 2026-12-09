import SwiftUI

struct EventsView: View {
    @EnvironmentObject var tripData: TripData
    @State private var selectedTrip: TripPlan?
    @State private var selectedDate: Date = .now
    @State private var showingAddEvent = false
    @State private var editingEvent: Event?

    var body: some View {
        NavigationStack {
            VStack {
                if tripData.trips.isEmpty {
                    Text("Nenhuma viagem disponível.")
                        .foregroundStyle(.gray)
                } else {
                    Picker("Viagem", selection: $selectedTrip) {
                        ForEach(tripData.trips) { trip in
                            Text(trip.title).tag(Optional(trip))
                        }
                    }
                    .pickerStyle(.menu)
                    .padding()

                    DatePicker("Data", selection: $selectedDate, displayedComponents: .date)
                        .datePickerStyle(.compact)
                        .padding()

                    List {
                        if let selectedTrip,
                           let dayPlan = selectedTrip.dayPlans.first(where: { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }) {
                            Section {
                                ForEach(dayPlan.events) { event in
                                    VStack(alignment: .leading) {
                                        Text(event.title)
                                            .font(.headline)
                                        Text(event.description)
                                            .font(.subheadline)
                                        Text("⏰ \(event.time.formatted(date: .omitted, time: .shortened))")
                                            .font(.caption)
                                    }
                                    .onTapGesture {
                                        editingEvent = event
                                    }
                                }
                                .onDelete { indexSet in
                                    if var trip = selectedTrip,
                                       let dayIndex = trip.dayPlans.firstIndex(where: { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }) {
                                        trip.dayPlans[dayIndex].events.remove(atOffsets: indexSet)

                                        // Remove o DayPlan se não houver mais eventos
                                        if trip.dayPlans[dayIndex].events.isEmpty {
                                            trip.dayPlans.remove(at: dayIndex)
                                        }

                                        tripData.updateTrip(trip)
                                        selectedTrip = trip
                                    }
                                }
                            }
                        } else {
                            Text("Nenhum evento para esta data.")
                                .foregroundStyle(.gray)
                        }
                    }

                    Button {
                        showingAddEvent = true
                    } label: {
                        Label("Adicionar Evento", systemImage: "plus.circle.fill")
                            .font(.title3)
                            .padding()
                    }
                    .disabled(selectedTrip == nil)
                }
            }
            .navigationTitle("Eventos")
            .sheet(item: $editingEvent) { event in
                if let selectedTrip {
                    AddEditEventView(
                        selectedTrip: $selectedTrip,
                        selectedDate: selectedDate,
                        eventToEdit: event
                    )
                    .environmentObject(tripData)
                }
            }
            .sheet(isPresented: $showingAddEvent) {
                if let selectedTrip {
                    AddEditEventView(
                        selectedTrip: $selectedTrip,
                        selectedDate: selectedDate
                    )
                    .environmentObject(tripData)
                }
            }
        }
    }
}

struct AddEditEventView: View {
    @EnvironmentObject var tripData: TripData
    @Binding var selectedTrip: TripPlan?
    var selectedDate: Date
    var eventToEdit: Event? = nil

    @Environment(\.dismiss) var dismiss
    @State private var title = ""
    @State private var description = ""
    @State private var time = Date()

    var isFormValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Título", text: $title)
                TextField("Descrição", text: $description)
                DatePicker("Hora", selection: $time, displayedComponents: .hourAndMinute)
            }
            .navigationTitle(eventToEdit == nil ? "Novo Evento" : "Editar Evento")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        salvarEvento()
                    }
                    .disabled(!isFormValid)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                if let event = eventToEdit {
                    title = event.title
                    description = event.description
                    time = event.time
                }
            }
        }
    }

    func salvarEvento() {
        let novoEvento = Event(
            id: eventToEdit?.id ?? UUID(),
            title: title,
            description: description,
            time: time
        )
        guard var trip = selectedTrip else { return }
        if let dayIndex = trip.dayPlans.firstIndex(where: { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }) {
            if let editId = eventToEdit?.id,
               let eventIndex = trip.dayPlans[dayIndex].events.firstIndex(where: { $0.id == editId }) {
                trip.dayPlans[dayIndex].events[eventIndex] = novoEvento
            } else {
                trip.dayPlans[dayIndex].events.append(novoEvento)
            }
        } else {
            let novoDayPlan = DayPlan(date: selectedDate)
            trip.dayPlans.append(novoDayPlan)
            if let newIndex = trip.dayPlans.firstIndex(where: { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }) {
                trip.dayPlans[newIndex].events.append(novoEvento)
            }
        }
        tripData.updateTrip(trip)
        selectedTrip = trip
        dismiss()
    }
}

#Preview {
    EventsView()
        .environmentObject(TripData())
}
