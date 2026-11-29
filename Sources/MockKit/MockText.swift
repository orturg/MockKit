//
//  File.swift
//  MockKit
//
//  Created by Artur Nozhenko on 02.11.2026.
//

import Foundation

/// Options for @MockCase
public enum MockTextCase {
    case capitalized
    case lowercased
    case uppercased
    
    /// Returns String with applied specific text case
    public static func apply(_ textCase: MockTextCase, to text: String) -> String {
        switch textCase {
        case .capitalized: return text.prefix(1).uppercased() + text.dropFirst().lowercased()
        case .lowercased: return text.lowercased()
        case .uppercased: return text.uppercased()
        }
    }
}
