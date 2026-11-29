//
//  File.swift
//  MockKit
//
//  Created by Artur Nozhenko on 28.10.2026.
//

import Foundation

/// Protocol that can create random entity of itself
public protocol Mockable {
    static func mock() -> Self
    
}

/// Returns array of itself entities with specific amount
public extension Mockable {
    static func mocks(_ count: Int) -> [Self] {
        return (0..<count).map { _ in
            mock()
        }
    }
}

/// Returns random vale with generic type
public func mockValue<T: Mockable>() -> T {
    T.mock()
}

/// Returns random Int value in from 0 to 999
extension Int: Mockable {
    public static func mock() -> Int {
        Int.random(in: 0..<1000)
    }
}

/// Returns random Double value in from 0 to 999
extension Double: Mockable {
    public static func mock() -> Double {
        Double.random(in: 0..<1000)
    }
}

/// Returns random Bool value
extension Bool: Mockable {
    public static func mock() -> Bool {
        Bool.random()
    }
}

/// Returns random capitalized String
extension String: Mockable {
    public static func mock() -> String {
        let letters = Array("abcdefghijklmnopqrstuvwxyz")
        let length = Int.random(in: 5...12)
        var result = ""
        for _ in 0..<length {
            result.append(letters[Int.random(in: 0..<letters.count)])
        }
        return result.capitalized
    }
}

/// Returns random Date from 1970 to 2033
extension Date: Mockable {
    public static func mock() -> Date {
        Date(timeIntervalSince1970: .random(in: 0...2_000_000_000))
    }
}

/// Returns random UUID
extension UUID: Mockable {
    public static func mock() -> UUID {
       UUID()
    }
}

/// Returns value or nil
extension Optional: Mockable where Wrapped: Mockable {
    public static func mock() -> Wrapped? {
        Bool.random() ? Wrapped.mock() : nil
    }
}

/// Returns array with elements count from 0 to 5
extension Array: Mockable where Element: Mockable {
    public static func mock() -> [Element] {
        (0..<Int.random(in: 0...5)).map { _ in
            Element.mock()
        }
    }
}

/// Returns google url
extension URL: Mockable {
    public static func mock() -> URL {
        URL(string: "https://www.google.com")!
    }
}

/// Returns set with elements count from 0 to 5
extension Set: Mockable where Element: Mockable {
    public static func mock() -> Set<Element> {
        Set([Element].mock())
    }
}

/// Returns dictionary with elements count from 1 to 5
extension Dictionary: Mockable where Key: Mockable, Value: Mockable {
    public static func mock() -> [Key: Value] {
        var dictionary: [Key: Value] = [:]
        let pairsCount = Int.random(in: 1...5)
        
        for _ in 0..<pairsCount {
            let key = Key.mock()
            let value = Value.mock()
            
            dictionary[key] = value
        }
        
        return dictionary
    }
}

/// Returns random Float value in from 0 to 999
extension Float: Mockable {
    public static func mock() -> Float {
        Float.random(in: 0..<1000)
    }
}

/// Returns random CGFloat value in from 0 to 999
extension CGFloat: Mockable {
    public static func mock() -> CGFloat {
        CGFloat.random(in: 0..<1000)
    }
}

/// Helpers for @Mockable. It's not necessary to call it by yourself.
public enum MockSource {
    
    /// Picks random element from given array
    public static func pick<T>(_ values: [T]) -> T {
        values.randomElement()!
    }
    
    /// Picks random Int from given range
    public static func pick(_ range: ClosedRange<Int>) -> Int {
        Int.random(in: range)
    }
    
    /// Picks random Double from given range
    public static func pick(_ range: ClosedRange<Double>) -> Double {
        Double.random(in: range)
    }
    
    /// Picks random Float from given range
    public static func pick(_ range: ClosedRange<Float>) -> Float {
        Float.random(in: range)
    }
    
    /// Returns random phone number for given country
    public static func phone(_ country: MockCountry) -> String {
        country.getRandomPhone()
    }
    
    /// Returns url to random image from resources
    public static func image() -> URL {
        let images = Bundle.module.urls(forResourcesWithExtension: "jpg", subdirectory: nil) ?? []
        return images.randomElement()!
    }
}
