import SwiftUI

struct CalendarView: View {
    @EnvironmentObject var tripData: TripData
    @State private var selectedDate = Date()

    var eventsForSelectedDate: [Event] {
        var matchedEvents: [Event] = []
        for trip in tripData.trips {
            for day in trip.dayPlans {
                if Calendar.current.isDate(day.date, inSameDayAs: selectedDate) {
                    matchedEvents.append(contentsOf: day.events)
                }
            }
        }
        return matchedEvents.sorted(by: { $0.time < $1.time })
    }

    var body: some View {
        NavigationStack {
            VStack {
                DatePicker(
                    "Selecione uma data",
                    selection: $selectedDate,
                    displayedComponents: [.date]
                )
                .datePickerStyle(.graphical)
                .padding()
                .accessibilityLabel(Text("Selecione uma data no calendário"))

                Divider()

                if eventsForSelectedDate.isEmpty {
                    Text("Nenhum evento para esta data.")
                        .italic()
                        .foregroundColor(.secondary)
                        .padding(.top)
                } else {
                    List(eventsForSelectedDate) { event in
                        VStack(alignment: .leading) {
                            Text(event.title)
                                .font(.headline)
                            Text(event.description)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text("Horário: \(event.time.formatted(date: .omitted, time: .shortened))")
                                .font(.caption)
                                .foregroundColor(.blue)
                        }
                        .padding(.vertical, 4)
                    }
                }

                Spacer()
            }
            .navigationTitle("Calendário")
        }
    }
}

#Preview {
    CalendarView()
        .environmentObject(TripData())
}
