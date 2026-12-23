import CourierDomain

extension WeeklyHours {
    var summary: String {
        "\(value.plainText) hours / week"
    }
}
