//
//  File.swift
//  MockKit
//
//  Created by Artur Nozhenko on 02.11.2026.
//

import Foundation

/// Makes struct or enum able to create random entities of itself
@attached(extension, conformances: Mockable, names: named(mock))
public macro Mockable() = #externalMacro(module: "MockKitMacros", type: "MockableMacro")

/// Picks a value from given variants
@attached(peer)
public macro MockValue<T>(_ value: T) = #externalMacro(module: "MockKitMacros", type: "MockMarkerMacro")

/// Makes able to choose register for word
@attached(peer)
public macro MockCase(_ textCase: MockTextCase) = #externalMacro(module: "MockKitMacros", type: "MockMarkerMacro")

/// Makes phone example of specific country
@attached(peer)
public macro MockPhone(_ country: MockCountry) = #externalMacro(module: "MockKitMacros", type: "MockMarkerMacro")

/// Allow set specific amount  of array elements
@attached(peer)
public macro MockCount(_ range: ClosedRange<Int>) = #externalMacro(module: "MockKitMacros", type: "MockMarkerMacro")

/// Gives url to random images from resources
@attached(peer)
public macro MockImage() = #externalMacro(module: "MockKitMacros", type: "MockMarkerMacro")
