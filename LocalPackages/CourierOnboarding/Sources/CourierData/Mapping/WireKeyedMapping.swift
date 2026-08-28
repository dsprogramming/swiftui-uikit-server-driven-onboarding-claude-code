extension Dictionary where Key == String {
    /// Re-keys wire entries onto closed domain identities.
    ///
    /// Unrecognized identifiers are dropped, because completeness is checked afterwards by the domain value that consumes the result.
    /// Two identifiers that collapse onto the same domain key are rejected instead of trapping, so a malformed configuration still reaches the built-in fallback.
    /// Entries are visited in identifier order so that the reported ambiguity does not depend on dictionary ordering.
    func mappedToDomainKeys<DomainKey: Hashable, DomainValue>(
        key: (Key) -> DomainKey?,
        value: (Value) throws(DataValidationError) -> DomainValue
    ) throws(DataValidationError) -> [DomainKey: DomainValue] {
        var result: [DomainKey: DomainValue] = [:]
        for (identifier, wireValue) in sorted(by: { $0.key < $1.key }) {
            guard let domainKey = key(identifier) else { continue }
            guard try result.updateValue(value(wireValue), forKey: domainKey) == nil else {
                throw DataValidationError.ambiguousIdentifier(identifier)
            }
        }
        return result
    }
}
