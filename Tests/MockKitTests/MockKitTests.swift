import Testing
import MockKit
import Foundation

@Mockable
enum Role {
    case admin, editor, viewer
}

@Mockable
struct Address {
    var city: String
}

@Mockable
struct User {
    let id: UUID
    var name: String
    var nickname: String?
    var role: Role
    var address: Address
    @MockValue(18...80) var age: Int
    @MockValue(0.0...5.0) var rating: Double
    @MockValue(["Kyiv", "Lviv"]) var city: String
    @MockValue(1...9) var level: Int?
    @MockCount(3...5) var tags: [String]
    @MockCount(2...2) @MockValue(["iOS", "Swift"]) var topics: [String]
    @MockCase(.uppercased) var code: String
    @MockCase(.lowercased) var login: String
    @MockCase(.capitalized) @MockValue(["kYIV", "lVIV"]) var region: String
    @MockPhone(.ukraine) var phone: String
    @MockPhone(.usa) var usPhone: String
    var labels: Set<String>
    var scores: [String: Int]
}

@Suite("MockKit tests")
struct MockKitTests {
    
    @Test func mocksCount() async throws {
        #expect(User.mocks(10).count == 10)
    }
    
    @Test func mocksZero() {
        #expect(User.mocks(0).isEmpty)
    }
    
    @Test func arraySize() {
        for _ in 0..<100 {
            let array: [String] = [String].mock()
            #expect(array.count >= 0 && array.count <= 5)
        }
    }
    
    @Test func setSize() {
        for _ in 0..<100 {
            let set: Set<String> = Set<String>.mock()
            #expect(set.count >= 0 && set.count <= 5)
        }
    }
    
    @Test func dictionarySize() {
        for _ in 0..<100 {
            let dictionary: [String: Int] = [String: Int].mock()
            #expect(dictionary.count >= 1 && dictionary.count <= 5)
        }
    }
    
    @Test func enumCases() {
        let roles = Set(User.mocks(1000).map { "\($0.role)" })
        #expect(roles == ["admin", "editor", "viewer"])
    }
    
    @Test func intRange() {
        for user in User.mocks(100) {
            #expect(user.age >= 18 && user.age <= 80)
        }
    }
    
    @Test func doubleRange() {
        for user in User.mocks(100) {
            #expect(user.rating >= 0 && user.rating <= 5)
        }
    }
    
    @Test func mockValueList() {
        for user in User.mocks(1000) {
            #expect(["Kyiv", "Lviv"].contains(user.city))
        }
    }
    
    @Test func mockCount() {
        for user in User.mocks(100) {
            #expect(user.tags.count >= 3 && user.tags.count <= 5)
        }
    }
    
    @Test func mockPhoneInModel() {
        for user in User.mocks(100) {
            #expect(user.phone.hasPrefix("+380"))
            #expect(user.phone.count == 13)
        }
    }
}
