//
//  File.swift
//  MockKit
//
//  Created by Artur Nozhenko on 02.11.2026.
//

import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import SwiftCompilerPlugin

/// Reads struct or enum and writes mock() function for it
public struct MockableMacro: ExtensionMacro {
    
    /// Returns extension with mock(). Called by compiler every time @Mockable appears
    public static func expansion(
        of node: SwiftSyntax.AttributeSyntax,
        attachedTo declaration: some SwiftSyntax.DeclGroupSyntax,
        providingExtensionsOf type: some SwiftSyntax.TypeSyntaxProtocol,
        conformingTo protocols: [SwiftSyntax.TypeSyntax],
        in context: some SwiftSyntaxMacros.MacroExpansionContext) throws -> [SwiftSyntax.ExtensionDeclSyntax] {
            let body: String
            if let structure = declaration.as(StructDeclSyntax.self) {
                body = try structBody(structure)
            } else if let enumeration = declaration.as(EnumDeclSyntax.self) {
                body = enumBody(enumeration)
            } else {
                throw MacroError(description: "@Mockable is appliable only for structs and enums")
            }
            
            let isPublic = declaration.modifiers.contains { $0.name.tokenKind == .keyword(.public) }
            let access = isPublic ? "public " : ""
            
            let conformance = protocols.isEmpty ? "" : ": Mockable"
            
            let ext: DeclSyntax = """
        extension \(type.trimmed)\(raw: conformance) {
            \(raw: access)static func mock() -> Self {
                \(raw: body)
            }
        }
        """
            return [ext.cast(ExtensionDeclSyntax.self)]
        }
    
    private static func structBody(_ declaration: StructDeclSyntax) throws -> String {
        var rows: [String] = []
        for member in declaration.memberBlock.members {
            guard let variable = member.decl.as(VariableDeclSyntax.self),
                  !variable.modifiers.contains(where: { $0.name.tokenKind == .keyword(.static) })
            else { continue }
            
            let isLet = variable.bindingSpecifier.tokenKind == .keyword(.let)
            
            for binding in variable.bindings {
                guard let name = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.text,
                      binding.accessorBlock == nil,
                      !(isLet && binding.initializer != nil)
                else { continue }
                
                let value = try valueExpression(type: binding.typeAnnotation?.type, attributes: variable.attributes)
                rows.append("\(name): \(value)")
            }
        }
        return "Self(\(rows.joined(separator: ", ")))"
    }
    
    private static func valueExpression(type: TypeSyntax?, attributes: AttributeListSyntax) throws -> String {
        let custom = attributeArgument("MockValue", in: attributes)
        let textCase = attributeArgument("MockCase", in: attributes)
        let country = attributeArgument("MockPhone", in: attributes)
        let count = attributeArgument("MockCount", in: attributes)
        let hasImage = hasAttribute("MockImage", in: attributes)
        let hasStringAttribute = textCase != nil || country != nil

        if let count {
            return try countExpression(count: count,
                                       type: type,
                                       custom: custom,
                                       hasImage: hasImage,
                                       hasStringAttribute: hasStringAttribute)
        }
        if hasImage {
            return try imageExpression(type: type, hasOtherAttribute: custom != nil || hasStringAttribute)
        }
        if hasStringAttribute {
            return try stringExpression(type: type, custom: custom, textCase: textCase, country: country)
        }
        return custom.map { "MockSource.pick(\($0))" } ?? "mockValue()"
    }

    private static func countExpression(
        count: String,
        type: TypeSyntax?,
        custom: String?,
        hasImage: Bool,
        hasStringAttribute: Bool
    ) throws -> String {
        guard let type, isArray(type) else {
            throw MacroError(description: "@MockCount works only with arrays")
        }
        if hasStringAttribute {
            throw MacroError(description: "@MockCount cannot be combined with @MockCase or @MockPhone")
        }

        let element: String
        if let custom {
            element = "MockSource.pick(\(custom))"
        } else if hasImage {
            element = "MockSource.image()"
        } else {
            element = "mockValue()"
        }
        return "(0..<Int.random(in: \(count))).map { _ in \(element) }"
    }

    private static func imageExpression(type: TypeSyntax?, hasOtherAttribute: Bool) throws -> String {
        guard let type, let isOptional = urlOptionality(type) else {
            throw MacroError(description: "@MockImage works only with URL properties")
        }
        if hasOtherAttribute {
            throw MacroError(description: "@MockImage cannot be combined with @MockValue, @MockCase or @MockPhone")
        }
        return isOptional ? "(Bool.random() ? MockSource.image() : nil)" : "MockSource.image()"
    }

    private static func stringExpression(
        type: TypeSyntax?,
        custom: String?,
        textCase: String?,
        country: String?
    ) throws -> String {
        guard let type, let isOptional = stringOptionality(type) else {
            throw MacroError(description: "@MockCase and @MockPhone work only with string properties")
        }
        if country != nil, textCase != nil || custom != nil {
            throw MacroError(description: "@MockPhone cannot be combined with @MockCase or @MockValue")
        }

        var value: String
        if let country {
            value = "MockSource.phone(\(country))"
        } else if let custom {
            value = "MockSource.pick(\(custom))"
        } else {
            value = "String.mock()"
        }

        if let textCase {
            value = "MockTextCase.apply(\(textCase), to: \(value))"
        }
        if isOptional && custom == nil {
            value = "(Bool.random() ? \(value) : nil)"
        }
        return value
    }
    
    private static func attributeArgument(_ name: String, in attributes: AttributeListSyntax) -> String? {
        attributes
            .compactMap { $0.as(AttributeSyntax.self) }
            .first { $0.attributeName.trimmedDescription == name }?
            .arguments?.as(LabeledExprListSyntax.self)?
            .first?.expression.trimmedDescription
    }
    
    private static func stringOptionality(_ type: TypeSyntax) -> Bool? {
        switch type.trimmedDescription.filter({ !$0.isWhitespace }) {
        case "String", "Swift.String":
            return false
        case "String?", "String!", "Swift.String?", "Optional<String>":
            return true
        default:
            return nil
        }
    }
    
    private static func hasAttribute(_ name: String, in attributes: AttributeListSyntax) -> Bool {
        attributes
            .compactMap { $0.as(AttributeSyntax.self) }
            .contains { $0.attributeName.trimmedDescription == name }
    }

    private static func urlOptionality(_ type: TypeSyntax) -> Bool? {
        switch type.trimmedDescription.filter({ !$0.isWhitespace }) {
        case "URL", "Foundation.URL":
            return false
        case "URL?", "URL!", "Foundation.URL?", "Optional<URL>":
            return true
        default:
            return nil
        }
    }
    
    private static func isArray(_ type: TypeSyntax) -> Bool {
        let unwrapped = type.as(OptionalTypeSyntax.self)?.wrappedType ?? type
        return unwrapped.is(ArrayTypeSyntax.self) || unwrapped.as(IdentifierTypeSyntax.self)?.name.text == "Array"
    }
    
    private static func enumBody(_ declaration: EnumDeclSyntax) -> String {
        var cases: [String] = []
        for member in declaration.memberBlock.members {
            guard let caseDeclaration = member.decl.as(EnumCaseDeclSyntax.self) else { continue }
            for element in caseDeclaration.elements {
                if let parameters = element.parameterClause?.parameters {
                    let args = parameters.map { parameter in
                        let label = parameter.firstName.map { "\($0.text): " } ?? ""
                        return "\(label)mockValue()"
                    }
                    cases.append(".\(element.name.text)(\(args.joined(separator: ", ")))")
                } else {
                    cases.append(".\(element.name.text)")
                }
            }
        }
        let switchCases = cases.enumerated()
            .map { "case \($0.offset): return \($0.element)" }
            .joined(separator: "\n")
        return """
            switch Int.random(in: 0..<\(cases.count)) {
            \(switchCases)
            default: fatalError()
            }
            """
    }
}

/// Allows write macros for properties
public struct MockMarkerMacro: PeerMacro {
    public static func expansion(
        of node: SwiftSyntax.AttributeSyntax,
        providingPeersOf declaration: some SwiftSyntax.DeclSyntaxProtocol,
        in context: some SwiftSyntaxMacros.MacroExpansionContext) throws -> [SwiftSyntax.DeclSyntax] {
            []
        }
}

/// Error for macros
struct MacroError: Error, CustomStringConvertible {
    let description: String
}

/// Entry point for macros
@main
struct MockKitPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [MockableMacro.self, MockMarkerMacro.self]
}
