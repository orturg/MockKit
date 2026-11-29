//
//  File.swift
//  MockKit
//
//  Created by Artur Nozhenko on 02.11.2026.
//

import Foundation

/// Options for @MockPhone
public enum MockCountry {
    case ukraine, usa, romania, france
    
    /// Variable with country code of each country
    public var countryCode: String {
        switch self {
        case .ukraine: "+380"
        case .usa: "+1"
        case .romania: "+40"
        case .france: "+33"
        }
    }
    
    /// Variable with count of digits in number after country code
    public var digitsCount: Int {
        switch self {
        case .ukraine: 9
        case .usa: 10
        case .romania: 9
        case .france: 9
        }
    }
    
    /// Returns random phone number for given country
    public func getRandomPhone() -> String {
        var number = ""
        for _ in 0..<digitsCount {
            number.append(String(Int.random(in: 0...9)))
        }
        
        return "\(countryCode)\(number)"
    }
}
