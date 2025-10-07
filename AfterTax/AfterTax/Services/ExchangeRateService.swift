import Foundation

class ExchangeRateService: ObservableObject {
    
    @Published var exchangeRates: [String: Double] = [:]
    
    init() {
        loadExchangeRates()
    }
    
    /// Store predefined exchange rates
    private func loadExchangeRates() {
        let rates: [String: [String: Double]] = [
            "PLN": ["USD": 0.26, "EUR": 0.24, "UAH": 10.73],
            "USD": ["PLN": 3.86, "EUR": 0.92, "UAH": 41.48],
            "EUR": ["PLN": 4.18, "USD": 1.08, "UAH": 44.68],
            "UAH": ["PLN": 0.093, "USD": 0.024, "EUR": 0.022]
        ]
        
        self.exchangeRates = flattenRates(rates)
    }
    
    /// Flattens the nested exchange rate dictionary
    private func flattenRates(_ rates: [String: [String: Double]]) -> [String: Double] {
        var flatRates: [String: Double] = [:]
        for (base, conversions) in rates {
            for (target, rate) in conversions {
                flatRates["\(base)_to_\(target)"] = rate
            }
        }
        return flatRates
    }

    /// Convert a value from one currency to another
    func convert(value: Double, from sourceCurrency: String, to targetCurrency: String) -> Double? {
        if sourceCurrency == targetCurrency {
            return value;
        }
        
        guard let rate = exchangeRates["\(sourceCurrency)_to_\(targetCurrency)"] else {
            print("Exchange rate not available for \(sourceCurrency) to \(targetCurrency)")
            return nil
        }
        return value * rate;
    }
    
    /// Setter method to update an exchange rate
    func setRate(from sourceCurrency: String, to targetCurrency: String, value: Double) {
        exchangeRates["\(sourceCurrency)_to_\(targetCurrency)"] = value
    }
    
    /// Getter method to retrieve an exchange rate
    func getRate(from sourceCurrency: String, to targetCurrency: String) -> Double? {
        return exchangeRates["\(sourceCurrency)_to_\(targetCurrency)"]
    }
    
    func getRateStr(from sourceCurrency: String, to targetCurrency: String) -> String {
        guard let rate = exchangeRates["\(sourceCurrency)_to_\(targetCurrency)"] else {
            return "N/A"
        }
        // Convert the Double to string, then replace '.' with ','
        return String(rate).replacingOccurrences(of: ".", with: ",")
    }
    
    /// Convert value to UAH
    func getUAH(value: Double, from currency: String) -> Double? {
        return convert(value: value, from: currency, to: "UAH")
    }
    
    /// Convert value to USD
    func getUSD(value: Double, from currency: String) -> Double? {
        return convert(value: value, from: currency, to: "USD")
    }
    
    /// Convert value to PLN
    func getPLN(value: Double, from currency: String) -> Double? {
        return convert(value: value, from: currency, to: "PLN")
    }
    
    /// Convert value to EUR
    func getEUR(value: Double, from currency: String) -> Double? {
        return convert(value: value, from: currency, to: "EUR")
    }
}
