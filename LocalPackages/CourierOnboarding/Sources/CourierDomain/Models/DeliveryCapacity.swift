public struct DeliveryCapacity: Hashable, Sendable {
    public let estimatedStops: Int

    public init(estimatedStops: Int) {
        self.estimatedStops = max(0, estimatedStops)
    }
}
