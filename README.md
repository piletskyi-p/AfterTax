# AfterTax 💰

An iOS app built with SwiftUI that helps you calculate your after-tax income with multi-currency support and expense tracking.

## Features ✨

### 📊 Income Calculation
- **Flexible Payment Options**: Calculate income based on hourly or monthly rates
- **Date Selection**: Pick any month to calculate workdays automatically
- **Extra Salary Support**: Toggle 13th month salary calculation (13/12 ratio)
- **Real-time Calculations**: See results update instantly as you input data

### 💱 Multi-Currency Support
- **4 Currencies**: USD, EUR, PLN, UAH
- **Live Conversion**: Automatic conversion between all supported currencies
- **Editable Exchange Rates**: Customize exchange rates in the dedicated Currency Rates page
- **Multi-Currency Display**: See your after-tax income in all currencies simultaneously

### 💸 Expense Management
- **Tax Percentage**: Set custom tax percentage for accurate calculations
- **Custom Expenses**: Add unlimited expense entries with titles and amounts
- **Per-Expense Currency**: Each expense can be in a different currency
- **Smart Deduction**: All expenses are converted to USD and deducted from final calculation

### 🔧 Smart Features
- **Workday Calculator**: Automatically calculates workdays (Mon-Fri) in selected month
- **Input Validation**: Decimal number formatting with locale support (comma/dot)
- **Clean UI**: Modern SwiftUI interface with system colors and styles
- **Navigation**: Dedicated pages for expenses and currency rate management

## Technical Details 🛠️

### Architecture
- **SwiftUI**: Modern declarative UI framework
- **MVVM Pattern**: Clean separation with ObservableObject for data management
- **Navigation**: SwiftUI NavigationView with sheet presentations

### Key Components
- `ContentView`: Main calculation interface
- `ExchangeRateService`: Currency conversion logic with predefined rates
- `ExpensesData`: Observable data model for expense tracking
- `LabeledTextField`: Reusable input component with validation

### Supported Platforms
- **iOS 14.0+**
- **iPhone and iPad**

## Usage 📖

### Basic Income Calculation
1. **Select Month**: Tap "Select Month" to choose the calculation period
2. **Choose Payment Type**: Toggle between "Hourly" and "Monthly" rates
3. **Enter Income**: Input your gross income amount
4. **Select Currency**: Choose your income currency from the picker
5. **View Results**: See your after-tax income in all supported currencies

### Managing Expenses
1. **Navigate to Expenses**: Tap the "Expenses" button
2. **Set Tax Rate**: Enter your tax percentage
3. **Add Expenses**: Create expense entries with custom titles and amounts
4. **Choose Currency**: Set different currencies for each expense
5. **Save**: Return to main screen to see updated calculations

### Customizing Exchange Rates
1. **Access Currency Rates**: Tap "Currency Rates" from the main screen
2. **Edit Rates**: Modify exchange rates for any currency pair
3. **Save Changes**: Updated rates apply immediately to all calculations

## Currency Support 🌍

| Currency | Code | Default Rates (to USD) |
|----------|------|------------------------|
| US Dollar | USD | 1.00 (base) |
| Euro | EUR | 1.08 |
| Polish Złoty | PLN | 0.26 |
| Ukrainian Hryvnia | UAH | 0.024 |

*All exchange rates are customizable within the app*

## Project Structure 📁

```
AfterTax/
├── AfterTax/
│   ├── AfterTaxApp.swift          # Main app entry point
│   ├── ContentView.swift          # Main UI and calculation logic
│   ├── Services/
│   │   └── ExchangeRateService.swift  # Currency conversion service
│   └── Assets.xcassets/           # App icons and images
├── AfterTaxTests/                 # Unit tests
└── AfterTaxUITests/              # UI tests
```


## License 📄

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Author 👨‍💻

**Pavel Piletskiy**
- Created: January 25, 2025

---

*AfterTax - Calculate your real income with confidence* 💪