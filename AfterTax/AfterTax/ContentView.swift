//
//  ContentView.swift
//  AfterTax
//
//  Created by Pavel Piletskiy on 25.01.2025.
//
import SwiftUI
import UIKit

struct AppTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<_Label>) -> some View {
        configuration
            .padding(10)
            .background(Color(UIColor.systemGray6))
            .cornerRadius(10)
    }
}

struct LabeledTextField<V: Equatable>: View {
    var label: String
    @Binding var value: V
    var placeholder: String = ""
    var onChange: ((V) -> Void)? = nil
    
    // Define a NumberFormatter that supports decimal values
    private let decimalFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2
        return formatter
    }()
    
    var body: some View {
        VStack {
            VStack(alignment: .leading) {
                Text(label)
                    .font(.headline)
                    .padding(.bottom, -6)
                    .padding(.leading, 5)
                switch $value {
                case is Binding<Double>:
                    TextField(placeholder, value: $value, formatter: decimalFormatter)
                        .keyboardType(.decimalPad)
                    //.keyboardType(.numberPad)
                        .textFieldStyle(AppTextFieldStyle())
                        .onChange(of: value) {
                            onChange?(value)
                        }
                default:
                    TextField(placeholder, text: $value as! Binding<String>)
                        .textFieldStyle(AppTextFieldStyle())
                        .onChange(of: value) {
                            onChange?(value)
                        }
                }
            }
            .padding(.horizontal, 15)
        }
        .padding(.bottom, 4)
    }
}

enum PaymentFrequency: String, CaseIterable, Identifiable {
    case hourly = "Hourly"
    case monthly = "Monthly"
    
    var id: String { rawValue }
}

struct ContentView: View {
    
    @State private var incomeAmount: Double? = 0.0
    @State private var taxPercent: Double = 0.0
    
    @State private var selectedCurrency = "USD"
    let currencies = ["UAH", "EUR", "USD", "PLN"]
    
    @State private var isHourly = true
    @State private var isMonthly = false
    
    @State private var isExtraSalary = false
    
    @State private var hoursSelection: String = "Hourly"
    let hoursOptions = ["Hourly", "Monthly"]
    
    @State private var date = Date()
    @State private var showDatePicker = false
    @State private var dateSelected = false
    
    // Stores the calculated number of workdays for the selected month
    @State private var workdaysInMonth = 0.0
    @State private var workHoursInMonth = 0.0
    //@State private var workHoursInDay = 8.0
    
    @StateObject private var expensesData = ExpensesData()
    
    //@Binding var GoToOutcomePage: Bool
    //@State var GoToPage2 = false
    
    @State private var selectedFrequency: PaymentFrequency = .hourly
    
    @StateObject private var exchangeService = ExchangeRateService()

    
    var body: some View {
        NavigationView {
            ScrollView {
                
                VStack {
                    HStack {
                        Image("give-money") // Use the image name from Assets
                                .resizable()
                                .scaledToFit()
                                .frame(width: 40, height: 40) // Adjust size as needed
                                .padding(.bottom, 10)
                        Text("AfterTax")
                            .font(.custom("Palatino", size: 50))
                            //.font(.system(size: 50))
                            .fontWeight(.black)
                    }
                    .padding(.top, 40)
                    .padding(.bottom, 10)
                    
                    // Spacer() // Pushes content down
                
                    VStack {
                        Text("Month")
                            .font(.headline)
                            .padding(15)
                            .padding(.leading, 5)
                            .padding(.bottom, -2)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        // Button that shows the date (month) or "Add Date" if not selected
                        
                        Button {
                            showDatePicker = true
                        } label: {
                            HStack {
                                Text(dateSelected ? formattedDate : "Select Month")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .foregroundColor(Color.primary)

                                Image(systemName: "calendar") // Calendar icon on the right
                                    .foregroundColor(Color.primary)
                                    .font(.system(size: 18))
                            }
                            .padding(.vertical, 10)
                            .padding(.horizontal, 10)
                            .padding(.top, 1)
                            .padding(.bottom, 1)
                            .background(Color(UIColor.systemGray6)) // Unified background for both elements
                            .foregroundColor(.black)
                            .cornerRadius(10) // Rounded corners for a single component look
                        }
                        // Present the DatePicker in a sheet
                        .sheet(isPresented: $showDatePicker) {
                            VStack {
                                
                                Text("Select Month")
                                    .font(.headline)
                                    .padding(.top, 200)
                                    .padding(.bottom, 40)
                                // DatePicker using wheel style for month/year
                                DatePicker(
                                    "Select Month",
                                    selection: $date,
                                    displayedComponents: [.date]
                                )
                                .datePickerStyle(.wheel)
                                .labelsHidden()
                                .frame(maxHeight: 200)
                                .padding(.bottom, 40)
                                
                                // Done button to close sheet
                                Button("Done") {
                                    dateSelected = true    // Mark that a date has been selected
                                    showDatePicker = false // Close the sheet
                                    
                                    // Calculate and store the number of workdays for the chosen month
                                    workdaysInMonth = numberOfWorkdays(in: date)
                                    workHoursInMonth = workdaysInMonth * 8
                                }
                                .font(.title3)
                                .padding()
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                            }
                            .padding()
                            
                            //.preferredColorScheme(.light)
                            
                        }
                        .padding(.horizontal, 15)
                        .padding(.top, -18)
                        
                    }
                    
                    
                    VStack {
                        LabeledTextField(label: "Workdays", value: $workdaysInMonth)
                        
                        LabeledTextField(label: "Workhours", value: $workHoursInMonth)
                        Text("Calculated as an 8 hour working day")
                            .font(.footnote)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .foregroundColor(.gray)
                            .padding(.leading, 20)
                            .padding(.top, -10)
                        
                        //LabeledTextField(label: "Workhours per day", value: $workHoursInDay)
                    }
                    .padding(.top, 3)
                    
                    // Horizontal row for Picker and TextField
                    VStack {
                        Text("Income")
                            .font(.headline)
                            .padding(.leading, 5)
                            .padding(.bottom, -5)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        
                        HStack {
                            TextField("Income", text: Binding(
                                get: { String(incomeAmount ?? 0.0).replacingOccurrences(of: ".", with: ",") },
                                set: { newValue in
                                    if let intValue = Double(newValue.replacingOccurrences(of: ",", with: ".")) {
                                        incomeAmount = intValue
                                    }
                                }
                            ))
                            .keyboardType(.decimalPad)
                            .textFieldStyle(AppTextFieldStyle())
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 2)
                            .foregroundColor(Color.primary)
                            
                            // Picker for currency selection
                            Picker("Select Currency", selection: $selectedCurrency) {
                                ForEach(currencies, id: \.self) { currency in
                                    Text(currency).tag(currency)
                                }
                            }
                            .pickerStyle(.menu) // Dropdown menu style
                            .foregroundColor(.black)
                            .frame(maxWidth: 80) // Adjust picker width if necessary
                        }
                        .background(Color(UIColor.systemGray6))
                        .foregroundColor(.black)
                        .cornerRadius(10) // Rounded corners for a single component look
                        
                    }
                    .padding(.horizontal, 15)
                    .padding(.top, -5)
                
                    
                    
                    VStack {
                        Text("Extra salary")
                            .font(.headline)
                            .padding(.leading, 20)
                            .padding(.bottom, -10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        VStack {
                            Toggle(isOn: $isExtraSalary) {
                                Text("Is 13th salary")
                            }
                            .padding(.vertical, 5)
                            .padding(.horizontal, 10)
                            .background(Color(.systemGray6))
                            .cornerRadius(10)
                        }
                        .padding(.vertical, 5)
                        .padding(.horizontal, 15)

                        Text("The 13th salary will affect to result as an extra 8.3%")
                            .font(.footnote)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .foregroundColor(.gray)
                            .padding(.leading, 20)
                            .padding(.top, -10)
                    }
                    .padding(.top, 2)
                    
                    
                    VStack() {
                        HStack {
                            
                            Picker("Income value type", selection: $hoursSelection) {
                                                ForEach(hoursOptions, id: \.self) {
                                                    Text($0)
                                                }
                                            }
                            .foregroundColor(Color.primary)
                            .pickerStyle(.navigationLink)
                            .padding(.leading, 10)
                            .padding(.trailing, 5)
                            .padding(.vertical, 12)
                            
                            Image(systemName: "chevron.right")
                                .foregroundColor(Color(red: 130/255, green: 130/255, blue: 130/255))
                                .padding(.trailing, 20)
                            
                        }
                        
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 20)
                    }
                    .padding(.top, -15)
                    
                    
                    HStack(spacing: 0) {
                        HStack {
                            NavigationLink(destination: ExpensesPage(data: expensesData)){
                                Text("Expenses")
                                    .padding(12)
                                    .background(Color(UIColor.systemGray6))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .cornerRadius(10)
                                    .foregroundColor(Color.primary)
                            }
                            
                            Spacer()
                        }
                        
                        Image(systemName: "chevron.right").foregroundColor(.gray).padding(.horizontal, 20)
                    }
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .padding(.horizontal)
                    .padding(.top, -10)
                    
                    HStack(spacing: 0) {
                        HStack {
                            NavigationLink(destination: CurrencyRatesPage(service: exchangeService)){
                                Text("Currency Rates")
                                    .padding(12)
                                    .background(Color(UIColor.systemGray6))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .cornerRadius(10)
                                    .foregroundColor(Color.primary)
                            }
                            
                            Spacer()
                        }
                        
                        Image(systemName: "chevron.right").foregroundColor(.gray).padding(.horizontal, 20)
                    }
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .padding(.horizontal)
                    .padding(.top, 17)
                    
                    VStack {
                        if expensesData.taxPercent > 0 || expensesData.entries.count > 0 {
                            Text("Expenses:")
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            let taxIncluded = expensesData.taxPercent != 0 ? 1 : 0
                            let expensesCount = taxIncluded + expensesData.entries.count

                            if expensesData.taxPercent != 0 {
                                Text("1. Tax: \(String(format: "%.2f", expensesData.taxPercent))% (\(taxValue) \(selectedCurrency))")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }

                            ForEach(expensesData.entries.indices, id: \.self) { index in
                                if(expensesData.entries[index].amount > 0) {
                                    Text("\(index + 1 + taxIncluded). \(expensesData.entries[index].title) - \(String(format: "%.2f", expensesData.entries[index].amount)) \(expensesData.entries[index].currency)")
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .font(.footnote)
                    .foregroundColor(.gray)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    
                    Spacer() // Bottom spacer
                    
                    HStack {
                        Spacer()
                        
                        VStack(alignment: .leading) {
                                    Text("\(formattedNumberToCost(afterTax)) USD")
                            
                                    Text("\(formattedNumberToCost(exchangeService.getEUR(value: afterTax, from: "USD") ?? 0)) EUR")

                                    Text("\(formattedNumberToCost(exchangeService.getPLN(value: afterTax, from: "USD") ?? 0)) PLN")

                                    Text("\(formattedNumberToCost(exchangeService.getUAH(value: afterTax, from: "USD") ?? 0)) UAH")
                                }
                                .font(.system(size: 30))
                                .padding()
                    }
                    .padding(.top, 20)
                    .padding(.trailing, 20)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()
            }
        }
        
    }
    
    /// Restrict input to digits and a single decimal point
    func onlyNumbers() {
        let amountStr = String(format: "%.2f", incomeAmount ?? 0.0).replacingOccurrences(of: ".", with: ",")
        let filtered = amountStr.filter { "0123456789,".contains($0) }
        // If more than one decimal point is typed, remove the last one
        if filtered.filter({ $0 == "," }).count > 1 {
            incomeAmount = Double(filtered.dropLast())
        } else {
            incomeAmount = Double(filtered)
        }
    }
    
    var taxValue: String {
        let isByHours = hoursSelection == "Hourly"
        var incomeWithExtraSalary: Double = 0
        
        if isByHours {
            incomeWithExtraSalary = (incomeAmount ?? 0.00) * Double(workHoursInMonth)
        } else {
            incomeWithExtraSalary = incomeAmount ?? 0.00
        }
        
        if isExtraSalary {
            incomeWithExtraSalary *= (13.0 / 12.0)  // Ensure floating-point division
        }
        
        if(expensesData.taxPercent > 0) {
            return String(format: "%.2f", incomeWithExtraSalary * Double(expensesData.taxPercent) / 100).replacingOccurrences(of: ".", with: ",")
        }
        
        return String()
    }
    
    var afterTax: Double {
        let isByHours = hoursSelection == "Hourly"
        var afterTax: Double = 0
        
        if isByHours {
            afterTax = (incomeAmount ?? 0.00) * Double(workHoursInMonth)
        } else {
            afterTax = incomeAmount ?? 0.00
        }
        
        if isExtraSalary {
            afterTax *= (13.0 / 12.0)  // Ensure floating-point division
        }
        
        if expensesData.taxPercent > 0 {
            afterTax -= (afterTax * Double(expensesData.taxPercent) / 100.0)
        }
        
        afterTax = exchangeService.getUSD(value: afterTax, from: selectedCurrency) ?? 0;
        
        for entry in expensesData.entries {
            if entry.amount > 0 {
                afterTax -= exchangeService.getUSD(value: entry.amount, from: entry.currency) ?? 0;
            }
        }
        
        return afterTax
    }
    
    /// Format the Date to show only "Month Year"
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy" // e.g. "January 2025"
        return formatter.string(from: date)
    }
    
    /// Calculate how many workdays (Mon–Fri) are in the month of a given Date.
    func numberOfWorkdays(in date: Date) -> Double {
        let calendar = Calendar.current
        
        // Extract the year and month from the selected date
        let year = calendar.component(.year, from: date)
        let month = calendar.component(.month, from: date)
        
        // Create a Date for the first day of that month
        var startComponents = DateComponents(year: year, month: month, day: 1)
        guard let startOfMonth = calendar.date(from: startComponents) else { return 0 }
        
        // Range of days in this month (e.g., 1..31)
        guard let rangeOfDays = calendar.range(of: .day, in: .month, for: startOfMonth) else { return 0 }
        
        var workdayCount = 0.0
        for day in rangeOfDays {
            startComponents.day = day
            if let currentDate = calendar.date(from: startComponents) {
                // Weekday: 1=Sunday, 2=Monday, ..., 7=Saturday
                let weekday = calendar.component(.weekday, from: currentDate)
                // Count Mon–Fri (2...6)
                if weekday >= 2 && weekday <= 6 {
                    workdayCount += 1
                }
            }
        }
        return workdayCount
    }
    
    func formattedNumberToCost(_ value: Double) -> String {
         let formatter = NumberFormatter()
         formatter.numberStyle = .decimal
         formatter.minimumFractionDigits = 2
         formatter.maximumFractionDigits = 2
         return formatter.string(from: NSNumber(value: value)) ?? "0,00"
     }
}

struct ExpenseEntry: Identifiable {
    let id = UUID()
    var title: String
    var amount: Double
    var currency: String = "USD"
}

/// Holds the tax percentage and a list of expense entries.
final class ExpensesData: ObservableObject {
    @Published var taxPercent: Double = 0
    @Published var entries: [ExpenseEntry] = []
}

let Currencies = ["UAH", "EUR", "USD", "PLN"]

struct ExpensesPage: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var data: ExpensesData
    
    // Closure to send data back
    //let onSave: (ExpensesData) -> Void
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 16) {
                    
                    // Tax field at the top
                    LabeledTextField(label: "Tax %", value: $data.taxPercent)
                        .padding(.top, 20)
                    
                    // Render each expense entry
                    ForEach(data.entries.indices, id: \.self) { index in
                        let entryBinding = $data.entries[index]
                    
                        
                            Divider()
                                .padding(.horizontal, 20)
                        
                        
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 10) {
                                TextField("Title", text: entryBinding.title)
                                    .textFieldStyle(AppTextFieldStyle())
                                
                                HStack {
                                    TextField("Amount", text: Binding(
                                           get: { entryBinding.amount.wrappedValue == 0 ? "" : "\(String(entryBinding.amount.wrappedValue).replacingOccurrences(of: ".", with: ","))" },
                                           set: { newValue in entryBinding.amount.wrappedValue = Double(newValue.replacingOccurrences(of: ",", with: ".")) ?? 0 }
                                       ))
                                       .keyboardType(.decimalPad)
                                       .textFieldStyle(AppTextFieldStyle())
                                    
                                    Picker("Select Currency", selection: entryBinding.currency) {
                                        ForEach(Currencies, id: \.self) { currency in
                                            Text(currency).tag(currency)
                                        }
                                    }
                                    .pickerStyle(.menu) // Dropdown menu style
                                    .foregroundColor(.black)
                                    .frame(maxWidth: 80) // Adjust picker width if necessary
                                    
                                }
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                               
                                
                                Button(action: {
                                    // Remove this entry from the array
                                    data.entries.remove(at: index)
                                }) {
                                    Spacer()
                                    Image(systemName: "trash")
                                        .foregroundColor(.red)
                                        .imageScale(.medium)
                                        .padding(.horizontal, 12)
                                }
                                .padding(.top, 8)
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Final divider before add button
                    Divider()
                        .padding(.horizontal, 20)
                    
                    Text("Extra expenses can be added dynamically")
                        .font(.footnote)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundColor(.gray)
                        .padding(.horizontal, 20)
                        .padding(.top, -5)
                    
                    // "Add Entry" button
                    HStack {
                        Button("Add Entry") {
                            data.entries.append(ExpenseEntry(title: "", amount: 0))
                        }
                        Image(systemName: "plus")
                            .imageScale(.large)
                            .foregroundColor(.blue)
                    }
                    .padding(.top, 10)
                    
                    // Invisible view to scroll to
                    Color.clear
                        .frame(height: 1)
                        .id("bottomAnchor")
                }
            }
            // When the count of entries changes, scroll to the bottom
            .onChange(of: data.entries.count) {
                withAnimation {
                    proxy.scrollTo("bottomAnchor", anchor: .bottom)
                }
            }
            .navigationTitle("Expenses")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        // Pass back data as desired. Using an empty string here for simplicity.
                        //onSave(data)
                        
                        // Dismiss the view and navigate back
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}

struct CurrencyRatesPage: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var service: ExchangeRateService
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 10) {
                    
                    HStack {
                        Text("USD")
                            .font(.system(size: 30))
                            .padding(.horizontal)
                        
                        Spacer()
                    }
                    Divider()
                        .padding(.horizontal, 18)
                        .padding(.top, -5)
                    
                    EditableRateRow(label: "EUR", fromCurrency: "USD", toCurrency: "EUR", service: service)
                    EditableRateRow(label: "PLN", fromCurrency: "USD", toCurrency: "PLN", service: service)
                    EditableRateRow(label: "UAH", fromCurrency: "USD", toCurrency: "UAH", service: service)
                    
                    HStack {
                        Text("EUR")
                            .font(.system(size: 30))
                            .padding(.horizontal)
                        
                        Spacer()
                    }
                    
                    Divider()
                        .padding(.horizontal, 20)
                        .padding(.top, -5)
                    
                    EditableRateRow(label: "USD", fromCurrency: "EUR", toCurrency: "USD", service: service)
                    EditableRateRow(label: "PLN", fromCurrency: "EUR", toCurrency: "PLN", service: service)
                    EditableRateRow(label: "UAH", fromCurrency: "EUR", toCurrency: "UAH", service: service)
                    
                    HStack {
                        Text("PLN")
                            .font(.system(size: 30))
                            .padding(.horizontal)
                        
                        Spacer()
                    }
                    
                    Divider()
                        .padding(.horizontal, 20)
                        .padding(.top, -5)
                    
                    EditableRateRow(label: "USD", fromCurrency: "PLN", toCurrency: "USD", service: service)
                    EditableRateRow(label: "EUR", fromCurrency: "PLN", toCurrency: "EUR", service: service)
                    EditableRateRow(label: "UAH", fromCurrency: "PLN", toCurrency: "UAH", service: service)
                    
                    HStack {
                        Text("UAH")
                            .font(.system(size: 30))
                            .padding(.horizontal)
                        
                        Spacer()
                    }
                    
                    Divider()
                        .padding(.horizontal, 20)
                        .padding(.top, -5)
                    
                    EditableRateRow(label: "USD", fromCurrency: "UAH", toCurrency: "USD", service: service)
                    EditableRateRow(label: "EUR", fromCurrency: "UAH", toCurrency: "EUR", service: service)
                    EditableRateRow(label: "PLN", fromCurrency: "UAH", toCurrency: "PLN", service: service)

                }
                //.onAppear {
                    //refreshRates()
                //}
                .padding(.top, 10)
            }
            .navigationTitle("Currency Rates")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        // Pass back data as desired. Using an empty string here for simplicity.
                        //onSave(data)
                        
                        // Dismiss the view and navigate back
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}

struct EditableRateRow: View {
    let label: String
    let fromCurrency: String
    let toCurrency: String
    @ObservedObject var service: ExchangeRateService


    var body: some View {
        VStack(alignment: .leading) {
            Text(label)
                .font(.headline)
                .padding(.leading, 20)
                .padding(.bottom, -5)
                .frame(maxWidth: .infinity, alignment: .leading)

            TextField(label, text: Binding(
                get: {
                    return service.getRateStr(from: fromCurrency, to: toCurrency)
                },
                set: { newStrValue in
                    if let doubleValue = Double(newStrValue.replacingOccurrences(of: ",", with: ".")) {
                        service.setRate(from: fromCurrency, to: toCurrency, value: doubleValue)
                    }
                }
            ))
            .keyboardType(.decimalPad)
            .textFieldStyle(AppTextFieldStyle())
            .padding(.horizontal, 15)
            .foregroundColor(Color.primary)
        }
    }
}

#Preview {
    ContentView()
}
