import CourierDomain
import Foundation
import os

/// Every field of version 2 of the flow that the app reads.
enum FlowField: String, CodingKey {
    case version, revision, language, steps
    case id, type, required, title, text, picture, params, when
    case step, isOneOf
    case points, button, icon
    case label, options, minimumSelected, changeButton
    case format, field, placeholder, unit, minimum, maximum, decimals
    case estimate, note, completion
    case caption, one, other, base, factors, by
}

typealias FlowFields = KeyedDecodingContainer<FlowField>

/// Readers that keep the rules of the schema: a field that is there has to be right, and `null` is not a value.
extension KeyedDecodingContainer<FlowField> {
    private static var logger: Logger { Logger(subsystem: "io.routeready.mobile", category: "configuration") }

    func matching(_ pattern: Regex<Substring>, _ key: Key) throws -> String {
        let value = try decode(String.self, forKey: key)
        guard value.wholeMatch(of: pattern) != nil else { throw wrong(key) }
        return value
    }

    func identifier(_ key: Key) throws -> String {
        let value = try decode(String.self, forKey: key)
        guard value.isFlowIdentifier else { throw wrong(key) }
        return value
    }

    func text(_ key: Key) throws -> String {
        let value = try decode(String.self, forKey: key)
        guard value.contains(where: { !$0.isWhitespace }) else { throw wrong(key) }
        return value
    }

    func optionalText(_ key: Key) throws -> String? {
        contains(key) ? try text(key) : nil
    }

    func decimal(_ key: Key) throws -> Decimal {
        guard let value = try decode(String.self, forKey: key).flowDecimal else { throw wrong(key) }
        return value
    }

    func integer(_ key: Key, in range: some RangeExpression<Int>) throws -> Int {
        let value = try decode(Int.self, forKey: key)
        guard range.contains(value) else { throw wrong(key) }
        return value
    }

    func fields(_ key: Key) throws -> FlowFields {
        try nestedContainer(keyedBy: FlowField.self, forKey: key)
    }

    /// A list of objects with at least one item.
    func list<Item>(_ key: Key, _ read: (FlowFields) throws -> Item) throws -> [Item] {
        var items = try nestedUnkeyedContainer(forKey: key)
        var values: [Item] = []
        while !items.isAtEnd {
            values.append(try read(items.nestedContainer(keyedBy: FlowField.self)))
        }
        guard !values.isEmpty else { throw wrong(key) }
        return values
    }

    /// Decoration never stops a step, so anything but a known name counts as no icon.
    func icon(_ key: Key) -> StepIcon? {
        decoration(key, StepIcon.init(wireName:))
    }

    func picture(_ key: Key) -> StepPicture? {
        decoration(key, StepPicture.init(wireName:))
    }

    private func decoration<Value>(_ key: Key, _ named: (String) -> Value?) -> Value? {
        guard let name = try? decode(String.self, forKey: key) else { return nil }
        let value = named(name)
        if value == nil { Self.logger.warning("Unknown \(key.rawValue, privacy: .public) in the flow: \(name, privacy: .public)") }
        return value
    }

    func wrong(_ key: Key) -> DecodingError {
        .dataCorruptedError(forKey: key, in: self, debugDescription: "The value breaks the flow contract")
    }
}

extension String {
    var isFlowIdentifier: Bool {
        wholeMatch(of: /[a-z][a-z0-9_-]{0,63}/) != nil
    }

    /// A quantity is written as text in one way only, so no reader turns it into a binary fraction.
    var flowDecimal: Decimal? {
        guard wholeMatch(of: /(?:0|[1-9][0-9]*)(?:\.[0-9]+)?/) != nil else { return nil }
        return Decimal(string: self, locale: Locale(identifier: "en_US_POSIX"))
    }
}
