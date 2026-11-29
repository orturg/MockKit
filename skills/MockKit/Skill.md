---
name: mockkit
description: Generates random test data for structs and enums with the @Mockable macro and attributes for ranges, lists, array sizes, letter case, phone numbers, links to the images. Use when you need testing data to test ui, fill tests or other cases when you need get sample data.
compatibility: Requires Swift 6.2+ and Xcode 26+. Targets iOS 13+ and macOS 12+.
metadata:
  version: "1.0"
---

# MockKit

## Installation

1. In Xcode: **File → Add Package Dependencies…**, paste the repository URL and add the **MockKit** library to the target.
   Or in `Package.swift`:
   ```swift
   dependencies: [
       .package(url: "https://github.com/orturg/MockKit.git", from: "1.0.0")
   ],
   targets: [
       .target(name: "MyApp", dependencies: ["MockKit"])
   ]
   ```

## How to use

1. Add `import MockKit` to the file with the model.
2. Write `@Mockable` on the top of struct or enum.
3. Add attributes only to fields that need specific values.
4. Call `Type.mock()` for one value or `Type.mocks(n)` for an array.

| Attribute | Use for | Example |
|---|---|---|
| `@MockValue(_:)` | value from closed range or a list | `@MockValue(18...80) var age: Int` |
| `@MockCount(_:)` | number of items in array | `@MockCount(10...20) var items: [Item]` |
| `@MockCase(_:)` | letter case of `String` | `@MockCase(.uppercased) var code: String` |
| `@MockPhone(_:)` | phone number of country | `@MockPhone(.ukraine) var phone: String` |
| `@MockImage` | link to a photo | `@MockImage var avatar: URL` |

- `MockTextCase`: `.capitalized` (`"Kyiv"`), `.lowercased` (`"kyiv"`), `.uppercased` (`"KYIV"`).
- `MockCountry`: `.ukraine` (+380), `.usa` (+1), `.romania` (+40), `.france` (+33). The result is the code with random digits, like `"+380482915736"`.

Supported types: `Int`, `Double`, `Float`, `CGFloat`, `Bool`, `String` (random capitalized word), `Date`, `UUID`, `URL` (always `https://www.google.com`), and `Optional` (value or `nil`), `Array` (0–5 items), `Set`, `Dictionary` of them. Nested `@Mockable` types work too.

## Rules

- Use `@Mockable` only on structs and enums. Never on classes, actors or protocols.
- Never write an `init` inside a `@Mockable` struct: it removes the memberwise init the macro calls. Put custom initializers in an extension.
- Make sure every field type is `Mockable`. Add `@Mockable` to nested models.
- Use only closed ranges in `@MockValue`: `0...99`, not `0..<100`.
- Use `@MockCase` and `@MockPhone` only on `String` or `String?`.
- Never combine `@MockPhone` with `@MockCase` or `@MockValue`.
- Use `@MockCount` only on arrays, not on `Set` or `Dictionary`.
- Use `@MockImage` only on `URL` or `URL?`, or on `[URL]` together with `@MockCount`. Never combine it with `@MockValue`, `@MockCase` or `@MockPhone`.
- `static`, computed and `let x = value` fields are skipped.
- Don't rely on specific values: every call returns new random data.
- Use mocks only in previews and tests, never as real app data.

## Examples

### Struct

Input:

```swift
@Mockable
struct User {
    let id: UUID
    var name: String
    @MockValue(18...80) var age: Int
    @MockPhone(.ukraine) var phone: String
    @MockImage var avatar: URL
    @MockCount(2...3) var tags: [String]
}
```

Generated code (right-click `@Mockable` → **Expand Macro**):

```swift
extension User: Mockable {
    static func mock() -> Self {
        Self(id: mockValue(), name: mockValue(), age: MockSource.pick(18...80), phone: MockSource.phone(.ukraine), avatar: MockSource.image(), tags: (0..<Int.random(in: 2...3)).map { _ in mockValue() })
    }
}
```

### Enum

Input:

```swift
@Mockable
enum Payment {
    case paid(amount: Double)
    case pending
}
```

Generated code:

```swift
extension Payment: Mockable {
    static func mock() -> Self {
        switch Int.random(in: 0 ..< 2) {
        case 0:
            return .paid(amount: mockValue())
        case 1:
            return .pending
        default:
            fatalError()
        }
    }
}
```
