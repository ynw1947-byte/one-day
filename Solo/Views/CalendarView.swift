import SwiftUI
import SwiftData

// A dot marks each day with at least one journal entry.
struct CalendarView: View {
    let strings: Strings
    @Query(sort: \Post.createdAt) private var posts: [Post]
    @State private var monthOffset = 0
    @State private var selectedDay: Date? = nil

    private var calendar: Calendar { Calendar.current }

    private var visibleMonth: Date {
        calendar.date(byAdding: .month, value: monthOffset, to: Date()) ?? Date()
    }

    // Pad the start of the month with nil values to align dates with weekdays.
    private var daysInGrid: [Date?] {
        guard let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: visibleMonth)),
              let range = calendar.range(of: .day, in: .month, for: visibleMonth) else { return [] }
        let leading = (calendar.component(.weekday, from: monthStart) - calendar.firstWeekday + 7) % 7
        var days: [Date?] = Array(repeating: nil, count: leading)
        for day in range {
            days.append(calendar.date(byAdding: .day, value: day - 1, to: monthStart))
        }
        return days
    }

    private func hasPost(on day: Date) -> Bool {
        posts.contains { calendar.isDate($0.createdAt, inSameDayAs: day) }
    }

    private var postsOnSelectedDay: [Post] {
        guard let selectedDay else { return [] }
        return posts.filter { calendar.isDate($0.createdAt, inSameDayAs: selectedDay) }
    }

    var body: some View {
        Group {
            VStack(spacing: 0) {
                HStack {
                    Button { monthOffset -= 1 } label: {
                        Image(systemName: "chevron.left")
                    }
                    Spacer()
                    Text(visibleMonth, format: .dateTime.year().month())
                        .appFont(17, .semibold)
                        .foregroundStyle(AppTheme.green)
                    Spacer()
                    Button { monthOffset += 1 } label: {
                        Image(systemName: "chevron.right")
                    }
                }
                .padding(.horizontal)

                let columns = Array(repeating: GridItem(.flexible()), count: 7)
                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(strings.weekdaySymbols, id: \.self) { w in
                        Text(w).appFont(12, .medium).foregroundStyle(AppTheme.gray)
                    }
                    ForEach(Array(daysInGrid.enumerated()), id: \.offset) { _, day in
                        if let day {
                            let num = calendar.component(.day, from: day)
                            let isToday = calendar.isDateInToday(day)
                            Button {
                                selectedDay = day
                            } label: {
                                VStack(spacing: 3) {
                                    Text("\(num)")
                                        .appFont(17, .medium)
                                        .foregroundStyle(isToday ? .white : AppTheme.green)
                                        .frame(width: 36, height: 36)
                                        .background(isToday ? AppTheme.green : Color.clear)
                                        .clipShape(Circle())
                                    Circle()
                                        .fill(hasPost(on: day) ? AppTheme.green : Color.clear)
                                        .frame(width: 6, height: 6)
                                }
                            }
                            .buttonStyle(.plain)
                        } else {
                            Color.clear.frame(width: 36, height: 36)
                        }
                    }
                }
                .padding()

                if let selectedDay {
                    Text(selectedDay, format: .dateTime.year().month().day().weekday())
                        .appFont(17, .semibold)
                        .foregroundStyle(AppTheme.green)
                        .padding(.top, 4)
                    List {
                        ForEach(postsOnSelectedDay, id: \.id) { post in
                            NavigationLink {
                                PostDetailView(post: post, strings: strings)
                            } label: {
                                PostCard(post: post)
                            }
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .background(AppTheme.background)
                } else {
                    Spacer()
                    Text(strings.tapDayHint)
                        .foregroundStyle(AppTheme.gray)
                        .appFont(15, .medium)
                    Spacer()
                }
            }
            .background(AppTheme.background)
        }
    }
}
