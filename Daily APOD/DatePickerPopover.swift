//
//  DatePickerPopover.swift
//  Daily APOD
//
//  Created by Thomas Wolfis on 14/08/2026.
//

import SwiftUI

struct DatePickerPopover: View {
    @Binding var selectedDate: Date
    let onDateSelected: (Date) -> Void
    let onRandom: () -> Void
    let onToday: () -> Void
    
    private let firstApodDate = Calendar.current.date(from: DateComponents(year: 1995, month: 6, day: 16))!
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Select APOD Date")
                .font(.headline)
                .padding(.top)
            
            DatePicker(
                "Date",
                selection: $selectedDate,
                in: firstApodDate...Date(),
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .labelsHidden()
            
            HStack {
                Button("Today") {
                    onToday()
                }
                .buttonStyle(.bordered)
                
                Spacer()
                
                Button("Random") {
                    onRandom()
                }
                
                .buttonStyle(.bordered)
                
                Spacer()
                
                Button("Go to Date") {
                    onDateSelected(selectedDate)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
        .frame(minWidth: 300, minHeight: 350)
    }
}

#Preview {
    DatePickerPopover(
        selectedDate: .constant(Date()),
        onDateSelected: { _ in },
        onRandom: { },
        onToday: { }
    )
}
